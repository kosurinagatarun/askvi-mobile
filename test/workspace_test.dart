import 'dart:typed_data';

import 'package:askvi_app/core/api_client.dart';
import 'package:askvi_app/design/widgets.dart';
import 'package:askvi_app/features/company/intake.dart';
import 'package:askvi_app/features/workspace/demo_workspace.dart';
import 'package:askvi_app/features/shell/section_add.dart';
import 'package:askvi_app/features/workspace/workspace.dart';
import 'package:askvi_app/l10n/app_localizations.dart';
import 'package:askvi_app/main.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import 'app_helpers.dart';

class Fake extends DemoWorkspace {
  final posts = <(String, Json)>[];
  final gets = <String>[];
  final deleted = <String>[];
  ApiException? failWrites;
  Json? home;

  /// The firm on AskVi that looks after the company; null: the customer uses their own provider.
  String? firm = 'Bright Harbour Services';

  @override
  Future<Json> get(String path) async {
    gets.add(path);
    if (path.startsWith('/providers')) return {...await super.get(path), 'firm': firm};
    if ((path == '/home' || path.startsWith('/home?')) && home != null) return home!;
    if (path.contains('/documents/')) return {'url': 'https://console.askvi.ae/api/files/token'};
    return super.get(path);
  }

  @override
  Future<Json> post(String path, Json body, {Duration? wait}) async {
    if (failWrites case final e?) throw e;
    posts.add((path, body));
    return super.post(path, body);
  }

  @override
  Future<void> delete(String path) async {
    deleted.add(path);
    await super.delete(path);
  }
}

class Picker implements LicencePicker {
  @override
  Future<PickedDocument?> gallery() async => null;
  @override
  bool get hasCamera => false;
  @override
  Future<PickedDocument?> camera() async => null;
  @override
  Future<PickedDocument?> file() async => PickedDocument('new-lease.pdf', Uint8List(10));
}

final l = lookupAppLocalizations(const Locale('en'));
final opened = <Uri>[];

Future<Fake> start(WidgetTester t, String path, {Fake? fake, List<Override> overrides = const []}) async {
  t.view.physicalSize = const Size(390, 900);
  t.view.devicePixelRatio = 1;
  addTearDown(t.view.reset);
  opened.clear();
  final workspace = fake ?? Fake();
  await t.pumpWidget(
    ProviderScope(
      overrides: [
        workspaceProvider.overrideWithValue(workspace),
        licencePickerProvider.overrideWithValue(Picker()),
        ...overrides,
        linkOpenerProvider.overrideWithValue((uri) async {
          opened.add(uri);
          return true;
        }),
      ],
      child: const AskViApp(),
    ),
  );
  await t.pumpAndSettle();
  await signInDemo(t);
  GoRouter.of(t.element(find.byType(Scaffold).first)).go(path);
  await t.pumpAndSettle();
  return workspace;
}

Future<void> tap(WidgetTester t, Finder finder) async {
  await t.ensureVisible(finder);
  await t.pumpAndSettle();
  await t.tap(finder);
  await t.pumpAndSettle();
}

void main() {
  testWidgets('the company page counts the people and documents it has', (t) async {
    await start(t, '/company');
    String tile(String label) =>
        (t.widgetList<Text>(find.descendant(of: find.ancestor(of: find.descendant(of: find.byType(ApStats), matching: find.text(label)), matching: find.byType(Column)).first, matching: find.byType(Text))).last).data!;
    expect(tile(l.navPeople), '2');
    // The demo company keeps more than a page of papers (two recent ones and older receipts).
    expect(tile(l.navDocuments), '50+');
  });

  testWidgets('documents: upload, open, and delete only after confirming', (t) async {
    final workspace = await start(t, '/company/documents');
    await tap(t, find.widgetWithText(ApButton, l.uploadDocument));
    await tap(t, find.text(l.scanFile));
    await tap(t, find.widgetWithText(ApButton, l.upload));
    expect(find.textContaining('new-lease.pdf'), findsOneWidget);

    await tap(t, find.textContaining('memorandum.pdf'));
    await tap(t, find.text(l.viewLabel));
    expect(opened.single.host, 'console.askvi.ae');

    await tap(t, find.textContaining('memorandum.pdf'));
    await tap(t, find.text(l.delete));
    await tap(t, find.text(l.cancel));
    expect(workspace.deleted, isEmpty);

    await tap(t, find.textContaining('memorandum.pdf'));
    await tap(t, find.text(l.delete));
    await tap(t, find.widgetWithText(ApButton, l.delete));
    expect(workspace.deleted.single, endsWith('/documents/doc-2'));
    expect(find.textContaining('memorandum.pdf'), findsNothing);
  });

  testWidgets('requests: send a new one, then answer what is asked', (t) async {
    final workspace = await start(t, '/company/requests');
    await tap(t, find.widgetWithText(ApButton, l.newRequest));
    await t.enterText(find.byType(TextField).last, 'Add a trading activity');
    await tap(t, find.widgetWithText(ApButton, l.sendRequest));
    expect(workspace.posts.single.$2, {'companyId': 'demo-1', 'type': 'licence_renewal', 'words': 'Add a trading activity'});

    await tap(t, find.text('Office address'));
    await t.enterText(find.byType(TextField).last, 'Office 12, Dubai');
    await tap(t, find.widgetWithText(ApButton, l.sendAnswer));
    expect(workspace.posts.last.$1, endsWith('/items/item-1'));
    expect(workspace.posts.last.$2, {'text': 'Office 12, Dubai'});
  });

  testWidgets('a request that cannot be sent stays on screen and says so', (t) async {
    final fake = Fake()..failWrites = const ApiException(ApiError.offline);
    await start(t, '/company/requests', fake: fake);
    await tap(t, find.widgetWithText(ApButton, l.newRequest));
    await t.enterText(find.byType(TextField).last, 'Keep these words');
    await tap(t, find.widgetWithText(ApButton, l.sendRequest));
    expect(find.text('Keep these words'), findsOneWidget);
    expect(find.text(l.offlineTitle), findsOneWidget);
  });

  testWidgets('no provider yet: a request asks for one first, then goes to them', (t) async {
    final workspace = await start(t, '/company/requests', fake: Fake()..firm = null);
    await tap(t, find.widgetWithText(ApButton, l.newRequest));
    expect(find.text(l.provFirstTitle), findsOneWidget);
    await tap(t, find.widgetWithText(ApButton, l.provAdd));
    await tap(t, find.widgetWithText(ApButton, l.provSave));
    expect(find.text(l.provNeedName), findsOneWidget);
    expect(find.text(l.provNeedEmail), findsOneWidget);
    expect(workspace.posts, isEmpty);
    await t.enterText(find.byType(TextField).at(0), 'Harrington Business Setup');
    await t.enterText(find.byType(TextField).at(1), 'claire@harrington.example');
    await t.enterText(find.byType(TextField).at(2), '+971 50 000 0000');
    await tap(t, find.widgetWithText(ApButton, l.provSave));
    expect(workspace.posts.single.$2, {
      'companyId': 'demo-1', 'do': 'save', 'name': 'Harrington Business Setup', 'email': 'claire@harrington.example',
      'mobile': '+971 50 000 0000', 'contact': '', 'areas': ['renewals'],
    });
    expect(find.text(l.provAskBody('Harrington Business Setup')), findsOneWidget);
    await tap(t, find.widgetWithText(ApButton, l.provAsk));
    expect(workspace.posts.last.$2, {'companyId': 'demo-1', 'do': 'ask', 'about': 'date-1'});
    expect(find.text(l.provQuotes), findsOneWidget);
    expect(find.text(l.provWaiting), findsOneWidget);
  });

  testWidgets('compliance: the plus adds a provider, and Requests asks for one first', (t) async {
    final workspace = await start(t, '/company/compliance', fake: Fake()..firm = null);
    await tap(t, find.byType(SectionAdd));
    await tap(t, find.widgetWithText(ActionButton, l.navRequests));
    expect(find.text(l.provFirstTitle), findsOneWidget);
    await t.tapAt(const Offset(20, 20));
    await t.pumpAndSettle();
    await tap(t, find.byType(SectionAdd));
    await tap(t, find.widgetWithText(ActionButton, l.provAdd));
    await t.enterText(find.byType(TextField).at(0), 'Harrington Business Setup');
    await t.enterText(find.byType(TextField).at(1), 'claire@harrington.example');
    await tap(t, find.widgetWithText(ApButton, l.provSave));
    expect(workspace.posts.single.$2['do'], 'save');
    await t.scrollUntilVisible(find.text('Harrington Business Setup'), 200, scrollable: find.byType(Scrollable).first);
    expect(find.text('Harrington Business Setup'), findsOneWidget);
  });

  testWidgets('a company looked after by its firm is not asked for a provider', (t) async {
    await start(t, '/company/compliance');
    expect(find.text(l.provTitle), findsNothing);
  });

  testWidgets('notifications: opening one marks it read and goes to the request', (t) async {
    final workspace = await start(t, '/home/notifications');
    expect(find.text(l.unread), findsOneWidget);
    await tap(t, find.text('Your advisor needs something'));
    expect(workspace.posts.single.$2, {'id': 'n-1'});
    expect(find.text(l.youAsked), findsOneWidget);
  });

  testWidgets('an incomplete deadline check is never shown as all clear', (t) async {
    final fake = Fake()..home = {'partial': true, 'attention': []};
    await start(t, '/home', fake: fake);
    expect(find.text(l.partialData), findsOneWidget);
    expect(find.text(l.allClear), findsNothing);
  });

  testWidgets('company details are saved with the logo left as it was', (t) async {
    final workspace = await start(t, '/more/settings');
    await t.enterText(find.widgetWithText(TextField, '+971501234567'), '+971509999999');
    await tap(t, find.widgetWithText(ApButton, l.save));
    expect(workspace.posts.single.$2['profile'], {'mobile': '+971509999999', 'address': 'Dubai', 'logo': null});
  });
}
