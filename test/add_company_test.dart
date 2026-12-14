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

import 'app_helpers.dart';

class FakePicker implements LicencePicker {
  PickedDocument? next = PickedDocument('licence.pdf', Uint8List(10));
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
  @override
  Future<CompanyDraft> scan(PickedDocument document) async {
    if (scanError case final e?) throw e;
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

Future<(FakeIntake, FakePicker)> open(WidgetTester t, [Size size = const Size(390, 844)]) async {
  t.view.physicalSize = size;
  t.view.devicePixelRatio = 1;
  addTearDown(t.view.reset);
  demoAdded.clear();
  final intake = FakeIntake();
  final picker = FakePicker();
  await t.pumpWidget(ProviderScope(
    overrides: [companyIntakeProvider.overrideWithValue(intake), licencePickerProvider.overrideWithValue(picker)],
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
