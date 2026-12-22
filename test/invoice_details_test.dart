import 'package:askvi_app/design/form_frame.dart';
import 'package:askvi_app/design/widgets.dart';
import 'package:askvi_app/features/books/invoice_details.dart';
import 'package:askvi_app/features/workspace/workspace.dart';
import 'package:askvi_app/l10n/app_localizations.dart';
import 'package:askvi_app/main.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import 'app_helpers.dart';
import 'workspace_test.dart' as ws show Fake;

const _freightItem = '5a6b7c8d-9e0f-4a1b-8c2d-3e4f5a6b7c8d';
const _freightCustomer = '9a8b7c6d-5e4f-4a3b-8c2d-1e0f9a8b7c6d';

AppLocalizations _l(String code) => lookupAppLocalizations(Locale(code));

/// Records what the app sends, and can answer with a company that has no invoice fields.
class Details extends ws.Fake {
  Details({this.fields, this.suggested});
  final List<Map<String, dynamic>>? fields;
  final String? suggested;
  final puts = <(String, Json)>[];

  @override
  Future<Json> get(String path) async {
    if (fields != null && path.endsWith('/invoice-fields')) {
      return {
        'canEdit': true,
        'setup': {'version': 1, 'pack': null, 'fields': fields},
        'suggestedPack': suggested == null ? null : {'id': 'logistics', 'name': suggested},
      };
    }
    return super.get(path);
  }

  @override
  Future<Json> put(String path, Json body) {
    puts.add((path, body));
    return super.put(path, body);
  }
}

Future<Details> boot(WidgetTester t, String path, {Details? fake, String locale = 'en'}) async {
  t.view.physicalSize = const Size(390, 844);
  t.view.devicePixelRatio = 1;
  t.platformDispatcher.localesTestValue = [Locale(locale)];
  addTearDown(t.view.reset);
  addTearDown(t.platformDispatcher.clearLocalesTestValue);
  final workspace = fake ?? Details();
  await t.pumpWidget(ProviderScope(overrides: [workspaceProvider.overrideWithValue(workspace)], child: const AskViApp()));
  await t.pumpAndSettle();
  await signInDemo(t);
  GoRouter.of(t.element(find.byType(Scaffold).first)).go(path);
  await t.pumpAndSettle();
  return workspace;
}

Future<void> tap(WidgetTester t, Finder finder) async {
  // A long form is laid out lazily: scroll again until the target is on the screen.
  for (var i = 0; i < 6; i++) {
    await t.ensureVisible(finder.first);
    await t.pumpAndSettle();
    if (t.getCenter(finder.first).dy < 800) break;
  }
  await t.tap(finder.first);
  await t.pumpAndSettle();
}

Finder field(String label) => find.descendant(of: find.ancestor(of: find.text(label), matching: find.byType(Column)).first, matching: find.byType(TextField)).first;

void noProblems(WidgetTester t, String where) => expect(t.takeException(), isNull, reason: where);

void main() {
  testWidgets('a product fills the line, the customer shows its details, logistics fields are sent', (t) async {
    final l = _l('en');
    final fake = await boot(t, '/books/invoices/new');
    noProblems(t, 'new invoice');

    // Product or service: saved items, active only; picking fills description, price and VAT.
    await tap(t, find.text(l.invProductHint));
    expect(find.text('Old storage rate'), findsNothing);
    await t.enterText(field(l.invProductSearch), 'freight');
    await t.pumpAndSettle();
    expect(find.text('Consulting day'), findsNothing);
    await tap(t, find.text('Ocean freight, 20ft container'));
    expect(find.text('Ocean freight, 20ft container'), findsOneWidget); // the linked item, shown on the line
    expect(find.text('Ocean freight Jebel Ali, 20ft container'), findsOneWidget); // the description it filled
    expect(find.text('2500.00'), findsOneWidget);
    expect(find.text('AED 2,500.00'), findsWidgets); // zero-rated: no VAT on top
    expect(find.text(l.vatZero), findsOneWidget);

    // A saved customer: its email, TRN, phone and address under the name, and the details for this invoice filled.
    await tap(t, find.byTooltip(l.invCustomerPick));
    await tap(t, find.text('Gulf Freight Services LLC').last); // the row in the sheet (a quick chip sits behind it)
    expect(find.byType(CustomerSummary), findsOneWidget);
    for (final text in ['ops@gulffreight.example', '100234567890123', 'Jebel Ali Free Zone, Dubai']) {
      expect(find.textContaining(text, findRichText: true), findsWidgets, reason: text);
    }
    await tap(t, find.widgetWithText(AddChip, l.invReference));
    await t.enterText(field(l.invReference), 'PO-778');

    // The company's logistics fields: shipment details on the invoice, the charge type on the line.
    await tap(t, find.text(l.invDetails));
    expect(find.text('Vessel / flight'), findsNothing); // switched off in the setup
    await t.enterText(field('B/L or AWB no.'), 'MSCU778899');
    await t.enterText(field('Container no.'), 'MSCU1234567');
    await tap(t, find.text(l.invLineDetails));
    await tap(t, find.text(l.invFieldNone));
    await tap(t, find.text('Freight').last);
    noProblems(t, 'filled in');

    await tap(t, find.widgetWithText(ApButton, l.issueInvoice));
    final (path, body) = fake.posts.single;
    expect(path, endsWith('/invoices'));
    expect(body['customerId'], _freightCustomer);
    expect(body['billTo'], {'email': 'ops@gulffreight.example', 'phone': '+97145550100', 'trn': '100234567890123', 'address': 'Jebel Ali Free Zone, Dubai', 'reference': 'PO-778'});
    expect(body['fields'], [
      {'k': 'bl_awb', 'l': 'B/L or AWB no.', 'v': 'MSCU778899'},
      {'k': 'container', 'l': 'Container no.', 'v': 'MSCU1234567'},
    ]);
    expect(body['lines'], [
      {
        'description': 'Ocean freight Jebel Ali, 20ft container',
        'quantity': 1,
        'price': '2500.00',
        'vat': 'zero_rated',
        'productId': _freightItem,
        'fields': [
          {'k': 'charge_type', 'l': 'Charge type', 'v': 'Freight'},
        ],
      },
    ]);
  });

  testWidgets('a typed customer with details is sent by name; free typing without a product still works', (t) async {
    final l = _l('en');
    final fake = await boot(t, '/books/invoices/new');
    await t.enterText(field(l.customerName), 'Brand New Shipping Co');
    await t.enterText(field(l.lineDescription), 'Handling');
    await t.enterText(field('${l.linePrice} (AED)'), '300');
    await tap(t, find.text(l.invBillTo));
    await t.enterText(field(l.invTrn), '123');
    await tap(t, find.widgetWithText(ApButton, l.issueInvoice));
    expect(find.text(l.invTrnBad), findsOneWidget);
    expect(fake.posts, isEmpty);
    await t.enterText(field(l.invTrn), '100 2345 6789 0123');
    await t.enterText(field(l.invEmail), 'accounts@newship.example');
    await tap(t, find.widgetWithText(ApButton, l.issueInvoice));
    final (_, body) = fake.posts.single;
    expect(body.containsKey('customerId'), isFalse);
    expect(body['customer'], 'Brand New Shipping Co');
    expect(body['billTo'], {'email': 'accounts@newship.example', 'trn': '100234567890123'});
    expect(body.containsKey('fields'), isFalse); // nothing typed in the details
    expect((body['lines'] as List).single, {'description': 'Handling', 'quantity': 1, 'price': '300', 'vat': 'standard'});
  });

  testWidgets('a saved invoice keeps and shows its details, and sends them again when changed', (t) async {
    final l = _l('en');
    final fake = await boot(t, '/books/invoices/inv-log/edit');
    noProblems(t, 'edit');
    expect(find.text('Gulf Freight Services LLC'), findsWidgets);
    expect(find.text('Ocean freight, 20ft container'), findsOneWidget); // the linked product, by name
    expect(find.text('MSCU778899'), findsOneWidget); // invoice field, already open
    expect(find.text('MSCU1234567'), findsWidgets); // (the box's example hint is the same text)
    expect(find.text('PO-778'), findsOneWidget);
    expect(find.text('Freight'), findsOneWidget); // line field, already open
    await t.enterText(field('Container no.'), 'MSCU7654321');
    await tap(t, find.widgetWithText(ApButton, l.issueInvoice));
    final (path, body) = fake.puts.single;
    expect(path, endsWith('/invoices/inv-log'));
    expect(body['revision'], 3);
    expect(body['customerId'], _freightCustomer);
    expect((body['billTo'] as Map)['reference'], 'PO-778');
    expect(body['fields'], [
      {'k': 'bl_awb', 'l': 'B/L or AWB no.', 'v': 'MSCU778899'},
      {'k': 'container', 'l': 'Container no.', 'v': 'MSCU7654321'},
    ]);
    final line = (body['lines'] as List).single as Map;
    expect(line['productId'], _freightItem);
    expect(line['fields'], [
      {'k': 'charge_type', 'l': 'Charge type', 'v': 'Freight'},
    ]);
  });

  testWidgets('a company with no invoice fields has no details section; a clear business gets a one-line hint', (t) async {
    final l = _l('en');
    await boot(t, '/books/invoices/new', fake: Details(fields: [], suggested: 'Shipping and logistics'));
    expect(find.text(l.invDetails), findsNothing);
    expect(find.text(l.invLineDetails), findsNothing);
    expect(find.text(l.invPackHint('Shipping and logistics')), findsOneWidget);
    expect(find.text(l.invBillTo), findsOneWidget); // the customer's details are always there
    noProblems(t, 'no fields');
  });

  testWidgets('no pack suggestion, no fields: nothing extra at all', (t) async {
    final l = _l('en');
    await boot(t, '/books/invoices/new', fake: Details(fields: []));
    expect(find.text(l.invDetails), findsNothing);
    expect(find.textContaining(l.invPackHint('x').split('x').first), findsNothing);
  });

  testWidgets('the product picker is on quotes and sales receipts too', (t) async {
    final l = _l('en');
    final fake = await boot(t, '/books/receipts/new');
    await tap(t, find.text(l.invProductHint));
    await tap(t, find.text('Consulting day'));
    expect(find.text('Consulting, per day'), findsOneWidget);
    expect(find.text('1000.00'), findsOneWidget);
    noProblems(t, 'receipt');
    expect(fake.posts, isEmpty);
  });

  testWidgets('Arabic, right to left: the new invoice form with its details fits the phone', (t) async {
    final l = _l('ar');
    await boot(t, '/books/invoices/new', locale: 'ar');
    noProblems(t, 'arabic');
    expect(find.text(l.invProductHint), findsOneWidget);
    expect(find.text(l.invBillTo), findsOneWidget);
    expect(find.text(l.invDetails), findsOneWidget);
    expect(Directionality.of(t.element(find.text(l.invBillTo))), TextDirection.rtl);
    await tap(t, find.text(l.invBillTo));
    await tap(t, find.text(l.invDetails));
    await tap(t, find.text(l.invLineDetails));
    noProblems(t, 'arabic open');
    expect(find.byType(ApButton), findsWidgets);
  });
}
