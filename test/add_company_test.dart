import 'dart:typed_data';

import 'package:askvi_app/core/api_client.dart';
import 'package:askvi_app/design/widgets.dart';
import 'package:askvi_app/features/company/companies.dart';
import 'package:askvi_app/features/company/intake.dart';
import 'package:askvi_app/l10n/app_localizations.dart';
import 'package:askvi_app/main.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import 'package:askvi_app/features/workspace/workspace.dart';

import 'app_helpers.dart';
import 'legal_test.dart' show Pending;

class FakePicker implements LicencePicker {
  PickedDocument? next = PickedDocument('licence.pdf', Uint8List(10));
  @override
  Future<PickedDocument?> gallery() async => null;
  @override
  bool get hasCamera => true;
  @override
  Future<PickedDocument?> camera() async => next;
  @override
  Future<PickedDocument?> file() async => next;
}

class FakeIntake extends DemoCompanyIntake {
  ApiException? scanError;
  int created = 0, failConfirms = 0;
  List<String>? rejected;
  Map<String, String>? confirmed;
  /// The server asks for the agreement first; [failResend] loses the second send.
  bool agreement = false, failResend = false;
  final sent = <String?>[];

  @override
  Future<CompanyDraft> scan(PickedDocument document, {String? companyId}) async {
    if (scanError case final e?) throw e;
    sent.add(companyId);
    if (agreement && companyId == null) {
      return const CompanyDraft(
          companyId: 'demo-new', values: {'legalName': 'Sample Scanned LLC'}, stored: false, agreementRequired: true);
    }
    if (failResend) throw const ApiException(ApiError.offline);
    return super.scan(document);
  }

  @override
  Future<String> create(Map<String, String> values) async {
    created++;
    return super.create(values);
  }

  @override
  Future<void> confirm(String companyId, Map<String, String> values, List<String> rejectedActivities) async {
    if (failConfirms-- > 0) throw const ApiException(ApiError.offline);
    confirmed = values;
    rejected = rejectedActivities;
    await super.confirm(companyId, values, rejectedActivities);
  }
}

final l = lookupAppLocalizations(const Locale('en'));

Future<(FakeIntake, FakePicker)> open(WidgetTester t, [Size size = const Size(390, 844), Pending? agreements]) async {
  t.view.physicalSize = size;
  t.view.devicePixelRatio = 1;
  addTearDown(t.view.reset);
  demoAdded.clear();
  final intake = FakeIntake();
  final picker = FakePicker();
  await t.pumpWidget(ProviderScope(
    overrides: [
      companyIntakeProvider.overrideWithValue(intake),
      licencePickerProvider.overrideWithValue(picker),
      if (agreements != null) workspaceProvider.overrideWithValue(agreements),
    ],
    child: const AskViApp(),
  ));
  await t.pumpAndSettle();
  await signInDemo(t);
  GoRouter.of(t.element(find.byType(Scaffold).first)).go('/company/add');
  await t.pumpAndSettle();
  return (intake, picker);
}

Future<void> press(WidgetTester t, Finder f) async {
  await t.ensureVisible(f);
  await t.pumpAndSettle();
  await t.tap(f);
  await t.pumpAndSettle();
}

void main() {
  testWidgets('scan, correct, leave an activity out, confirm', (t) async {
    final (intake, _) = await open(t);
    await press(t, find.text(l.scanCamera));
    expect(find.text('Sample Scanned LLC'), findsOneWidget);
    await t.enterText(find.descendant(of: find.byKey(const ValueKey('legalName')), matching: find.byType(TextField)), 'Corrected LLC');
    await press(t, find.text('General trading'));
    await press(t, find.widgetWithText(ApButton, l.confirmAdd));
    expect(intake.confirmed!['legalName'], 'Corrected LLC');
    expect(intake.confirmed!['licenceExpiry'], '2027-11-30');
    expect(intake.rejected, ['a1']);
    expect(intake.created, 0, reason: 'the scan already made the draft');
    expect(find.text('Corrected LLC'), findsWidgets, reason: 'the new company is the chosen one');
    expect(t.takeException(), isNull);
  });

  testWidgets('typed by hand: a failed confirm is retried without a second draft', (t) async {
    final (intake, _) = await open(t, const Size(1440, 900));
    await press(t, find.text(l.typeItIn));
    await press(t, find.widgetWithText(ApButton, l.confirmAdd));
    expect(find.text(l.errCompanyName), findsOneWidget);
    await t.enterText(find.descendant(of: find.byKey(const ValueKey('legalName')), matching: find.byType(TextField)), 'Typed LLC');
    intake.failConfirms = 1;
    await press(t, find.widgetWithText(ApButton, l.confirmAdd));
    expect(find.text(l.offlineBody), findsOneWidget);
    await press(t, find.widgetWithText(ApButton, l.confirmAdd));
    expect(intake.created, 1);
    expect(find.text('Typed LLC'), findsWidgets);
  });

  testWidgets('a new company: agreement first, then the file is sent again for the same draft', (t) async {
    final (intake, _) = await open(t);
    intake.agreement = true;
    await press(t, find.text(l.scanFile));
    // The demo has nothing pending, so the agreements screen closes itself.
    expect(intake.sent, [null, 'demo-new']);
    expect(find.text(l.scanNotStored), findsNothing);
    expect(find.text('Sample Scanned LLC'), findsOneWidget);
  });

  testWidgets('the file is not sent again until the owner accepts', (t) async {
    final agreements = Pending()..accepted = true;
    final (intake, _) = await open(t, const Size(390, 844), agreements);
    agreements.accepted = false;
    intake.agreement = true;
    await t.ensureVisible(find.text(l.scanFile));
    await t.tap(find.text(l.scanFile));
    // The screen behind keeps its spinner turning, so settling would never end.
    for (var i = 0; i < 10; i++) {
      await t.pump(const Duration(milliseconds: 100));
    }
    expect(find.text('Synthetic agreement wording'), findsOneWidget);
    expect(intake.sent, [null], reason: 'nothing more is sent before acceptance');
    for (final target in [find.byType(Checkbox), find.text(l.continueLabel)]) {
      await t.ensureVisible(target);
      await t.tap(target);
      await t.pump(const Duration(milliseconds: 300));
    }
    await t.pumpAndSettle();
    expect(agreements.accepted, isTrue);
    expect(intake.sent, [null, 'demo-new']);
    expect(find.text('Sample Scanned LLC'), findsOneWidget);
    expect(find.text(l.scanNotStored), findsNothing);
  });

  testWidgets('if sending again fails, what was read is kept', (t) async {
    final (intake, _) = await open(t);
    intake
      ..agreement = true
      ..failResend = true;
    await press(t, find.text(l.scanFile));
    expect(find.text('Sample Scanned LLC'), findsOneWidget);
    expect(find.text(l.scanNotStored), findsOneWidget);
    await press(t, find.widgetWithText(ApButton, l.confirmAdd));
    expect(intake.created, 0, reason: 'the draft already exists');
  });

  testWidgets('a bad scan says what to do and keeps the choices', (t) async {
    final (intake, picker) = await open(t);
    intake.scanError = const ApiException(ApiError.rejected, code: 'not_a_licence');
    await press(t, find.text(l.scanFile));
    expect(find.text(l.scanNotLicence), findsOneWidget);
    expect(find.text(l.typeItIn), findsOneWidget);

    picker.next = PickedDocument('big.pdf', Uint8List(scanMaxBytes + 1));
    await press(t, find.text(l.scanFile));
    expect(find.text(l.scanTooLarge), findsOneWidget);
  });
}
