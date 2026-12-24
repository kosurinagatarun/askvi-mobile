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
import 'sale_steps.dart';
import 'workspace_test.dart' as ws show Fake;

const _freightItem = '5a6b7c8d-9e0f-4a1b-8c2d-3e4f5a6b7c8d';
const _freightCustomer = '9a8b7c6d-5e4f-4a3b-8c2d-1e0f9a8b7c6d';

AppLocalizations _l(String code) => lookupAppLocalizations(Locale(code));

/// Records what the app sends, and can answer with a company that has no invoice fields.
class Details extends ws.Fake {
  Details({this.fields, this.suggested, this.hasTrn});
  final bool? hasTrn;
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
        'hasVatTrn': ?hasTrn,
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

const _cif = [
  {'k': 'incoterm', 'l': 'Delivery terms (Incoterm)', 'v': 'CIF'},
];

/// An estimate saved on the website with delivery terms.
class Quoted extends Details {
  @override
  Future<Json> get(String path) async {
    final answer = await super.get(path);
    if (!path.contains('estimates')) return answer;
    return {...answer, 'estimates': [for (final e in answer['estimates'] as List) {...e as Map<String, dynamic>, 'fields': _cif}]};
  }
}

/// Answers a new customer and a new product with their ids, as the server does.
class Creates extends Details {
  @override
  Future<Json> post(String path, Json body, {Duration? wait}) async {
    final answer = await super.post(path, body, wait: wait);
    if (path.endsWith('/contacts')) return {'contact': {'id': 'contact-9'}};
    if (path.endsWith('/items')) return {'item': {'id': 'item-9'}};
    return answer;
  }
}

/// 200 products in the first answer; the one looked for is only found by asking for it.
class Many extends Details {
  @override
  Future<Json> get(String path) async {
    if (path.contains('/items?')) {
      return {
        'items': path.contains('q=zebra')
            ? [{'id': 'z', 'name': 'Zebra crossing paint', 'sku': 'Z', 'description': '', 'sellingPrice': '10.00', 'status': 'active'}]
            : [for (var i = 0; i < 200; i++) {'id': 'p$i', 'name': 'Part $i', 'sku': 'P$i', 'description': '', 'sellingPrice': '1.00', 'status': 'active'}],
      };
    }
    return super.get(path);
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

    // The customer comes first, from a full page: its email, TRN, phone and address show under the name.
    await tap(t, find.text(l.addCustomer));
    await tap(t, find.text('Gulf Freight Services LLC'));
    expect(find.byType(CustomerSummary), findsOneWidget);
    for (final text in ['ops@gulffreight.example', '100234567890123', 'Jebel Ali Free Zone, Dubai']) {
      expect(find.textContaining(text, findRichText: true), findsWidgets, reason: text);
    }

    // Product or service: saved items, active only; picking fills description, price and VAT.
    await tap(t, find.text(l.addProduct));
    expect(find.text('Old storage rate'), findsNothing);
    await t.enterText(find.widgetWithText(TextField, l.invProductSearch), 'freight');
    await t.pumpAndSettle();
    expect(find.text('Consulting day'), findsNothing);
    await tap(t, find.text('Ocean freight, 20ft container'));
    expect(find.text('Ocean freight, 20ft container'), findsOneWidget); // the linked item
    expect(find.text('Ocean freight Jebel Ali, 20ft container'), findsOneWidget); // the description it filled
    expect(find.text('2500.00'), findsOneWidget);
    expect(find.text('AED 2,500.00'), findsWidgets); // zero-rated: no VAT on top
    expect(find.text(l.vatZero), findsOneWidget);
    await tap(t, find.text(l.invLineDetails));
    await tap(t, find.text(l.invFieldNone));
    await tap(t, find.text('Freight').last);
    await tap(t, find.widgetWithText(ApButton, l.saleAdd));
    expect(find.text(l.saleItemsCount(1)), findsOneWidget);
    await tap(t, find.widgetWithText(AddChip, l.invReference));
    await t.enterText(field(l.invReference), 'PO-778');

    // The company's logistics fields: shipment details on the invoice, the charge type on the line.
    await tap(t, find.text(l.invDetails));
    expect(find.text('Vessel / flight'), findsNothing); // switched off in the setup
    await t.enterText(field('B/L or AWB no.'), 'MSCU778899');
    await t.enterText(field('Container no.'), 'MSCU1234567');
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
    await typeCustomer(t, l, 'Brand New Shipping Co');
    await addOneTime(t, l, 'Handling', price: '300');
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
    await tap(t, find.text('Ocean freight, 20ft container'));
    expect(find.text('Freight'), findsOneWidget); // line field, already open
    await tap(t, find.byTooltip('Close'));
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
    await typeCustomer(t, l, 'Harrington Shipping');
    expect(find.text(l.invDetails), findsNothing);
    expect(find.text(l.invLineDetails), findsNothing);
    expect(find.text(l.invPackHint('Shipping and logistics')), findsOneWidget);
    expect(find.text(l.invBillTo), findsOneWidget); // the customer's details are always there
    noProblems(t, 'no fields');
  });

  testWidgets('no pack suggestion, no fields: nothing extra at all', (t) async {
    final l = _l('en');
    await boot(t, '/books/invoices/new', fake: Details(fields: []));
    await typeCustomer(t, l, 'Harrington Shipping');
    expect(find.text(l.invDetails), findsNothing);
    expect(find.textContaining(l.invPackHint('x').split('x').first), findsNothing);
  });

  testWidgets('a sales receipt adds saved products the same way; an item can be opened, changed, left alone and removed', (t) async {
    final l = _l('en');
    final fake = await boot(t, '/books/receipts/new');
    await typeCustomer(t, l, 'Marina Cafe');
    await tap(t, find.text(l.addProduct));
    await tap(t, find.text('Consulting day'));
    expect(find.text('Consulting, per day'), findsOneWidget);
    expect(find.text('1000.00'), findsOneWidget);
    // Nothing is on the receipt until Add.
    await tap(t, find.widgetWithText(ApButton, l.cancel));
    expect(find.text(l.addProduct), findsOneWidget);
    await tap(t, find.text(l.addProduct));
    await tap(t, find.text('Consulting day'));
    await t.enterText(field(l.lineQuantity), '1.5');
    await tap(t, find.widgetWithText(ApButton, l.saleAdd));
    expect(find.text(l.salesWholeQuantity), findsOneWidget);
    await t.enterText(field(l.lineQuantity), '3');
    await tap(t, find.widgetWithText(ApButton, l.saleAdd));
    expect(find.text('AED 3,000.00'), findsWidgets);
    expect(find.text('AED 3,150.00'), findsOneWidget);
    await addOneTime(t, l, 'Delivery', price: '100');
    expect(find.text(l.saleItemsCount(2)), findsOneWidget);
    expect(find.text('AED 3,255.00'), findsOneWidget);
    // Opened and closed without Save: as it was.
    await tap(t, find.text('Delivery'));
    await t.enterText(field('${l.linePrice} (AED)'), '900');
    await tap(t, find.byTooltip('Close'));
    expect(find.text('AED 3,255.00'), findsOneWidget);
    await tap(t, find.text('Delivery'));
    await t.enterText(field('${l.linePrice} (AED)'), '200');
    await tap(t, find.widgetWithText(ApButton, l.lightSave));
    expect(find.text('AED 3,360.00'), findsOneWidget);
    await tap(t, find.text('Delivery'));
    await tap(t, find.widgetWithText(ApButton, l.removeLabel));
    expect(find.text('AED 3,150.00'), findsOneWidget);
    noProblems(t, 'receipt');
    expect(fake.posts, isEmpty);
  });

  testWidgets('the dates and terms change only on Save, and the invoice carries them', (t) async {
    final l = _l('en');
    final fake = await boot(t, '/books/invoices/new');
    await typeCustomer(t, l, 'Harrington Shipping');
    await addOneTime(t, l, 'Handling', price: '300');
    for (final (days, save) in [(7, false), (14, true)]) {
      await tap(t, find.text(l.saleInvoiceDetails));
      await tap(t, find.byType(DropdownButton<int>));
      await tap(t, find.text(l.dueInDays(days)).last);
      await tap(t, save ? find.widgetWithText(ApButton, l.lightSave) : find.widgetWithText(ApButton, l.cancel));
    }
    await tap(t, find.widgetWithText(ApButton, l.saveDraft));
    expect(fake.posts.first.$2['termsDays'], 14);
    noProblems(t, 'terms');
  });

  for (final lang in ['en', 'ar']) {
    testWidgets('a company with no TRN starts with Invoice; Tax invoice warns and still saves: $lang', (t) async {
      final l = _l(lang);
      final fake = await boot(t, '/books/invoices/new', fake: Details(fields: const [], hasTrn: false), locale: lang);
      await typeCustomer(t, l, 'Harrington Shipping');
      await addOneTime(t, l, 'Handling', price: '300');
      expect(find.text(l.invTitleNoTrn), findsNothing);
      await tap(t, find.text(l.invTitleTax));
      expect(find.text(l.invTitleNoTrn), findsOneWidget);
      await tap(t, find.widgetWithText(ApButton, l.saveDraft));
      expect(fake.posts.first.$2['title'], 'Tax Invoice');
      noProblems(t, 'title $lang');
    });
  }

  testWidgets('the title follows the TRN until it is chosen', (t) async {
    final l = _l('en');
    for (final (has, chosen, sent) in [(false, null, 'Invoice'), (true, null, 'Tax Invoice'), (true, 'Invoice', 'Invoice'), (null, null, null)]) {
      final fake = await boot(t, '/books/invoices/new', fake: Details(fields: const [], hasTrn: has));
      await typeCustomer(t, l, 'Harrington Shipping');
      await addOneTime(t, l, 'Handling', price: '300');
      if (chosen != null) await tap(t, find.text(l.invTitlePlain));
      expect(find.text(l.invTitleNoTrn), findsNothing);
      await tap(t, find.widgetWithText(ApButton, l.saveDraft));
      expect(fake.posts.first.$2['title'], sent);
      await t.pumpWidget(const SizedBox());
    }
    noProblems(t, 'default title');
  });

  testWidgets('a new customer and a new product made on the way go straight on the invoice', (t) async {
    final l = _l('en');
    final fake = await boot(t, '/books/invoices/new', fake: Creates());
    await tap(t, find.text(l.addCustomer));
    await tap(t, find.widgetWithText(ApButton, l.saleNewCustomer));
    await t.enterText(field(l.customerName), 'Ashford Interiors');
    await t.enterText(field(l.addressLabel), 'Business Bay, Dubai');
    await tap(t, find.widgetWithText(ApButton, l.save));
    expect(find.text('Ashford Interiors'), findsOneWidget);
    await tap(t, find.text(l.addProduct));
    await tap(t, find.widgetWithText(ApButton, l.saleNewProduct));
    await t.enterText(field(l.productName), 'Site visit');
    await t.enterText(find.byType(TextField).at(1), '450');
    await tap(t, find.widgetWithText(ApButton, l.save));
    await tap(t, find.widgetWithText(ApButton, l.saleAdd));
    expect(find.text('Site visit'), findsOneWidget);
    await tap(t, find.widgetWithText(ApButton, l.saveDraft));
    final body = fake.posts.last.$2;
    expect(body['customerId'], 'contact-9');
    expect(body['customer'], 'Ashford Interiors');
    final line = (body['lines'] as List).single as Map;
    expect((line['productId'], line['description'], line['price']), ('item-9', 'Site visit', '450'));
    noProblems(t, 'created');
  });

  testWidgets('an estimate takes a saved customer, a product and half a day', (t) async {
    final l = _l('en');
    final fake = await boot(t, '/books/estimates');
    await tap(t, find.widgetWithText(ApButton, l.newEstimate));
    await tap(t, find.text(l.addCustomer));
    await tap(t, find.text('Gulf Freight Services LLC').last);
    await tap(t, find.text(l.addProduct));
    await tap(t, find.text('Consulting day'));
    await t.enterText(field(l.lineQuantity), '1.5');
    await tap(t, find.widgetWithText(ApButton, l.saleAdd));
    expect(find.text('AED 1,575.00'), findsOneWidget);
    await tap(t, find.widgetWithText(ApButton, l.lightSave));
    final (path, body) = fake.puts.single;
    expect(path, endsWith('/estimates'));
    expect(body['customerId'], _freightCustomer);
    final line = (body['lines'] as List).single as Map;
    expect((line['quantity'], line['unitPrice'], line['description']), ('1.5', '1000.00', 'Consulting, per day'));
    noProblems(t, 'estimate');
  });

  const terms = [
    {'scope': 'invoice', 'key': 'incoterm', 'label': 'Delivery terms (Incoterm)', 'type': 'list', 'options': ['EXW', 'CIF'], 'enabled': true},
    {'scope': 'invoice', 'key': 'incoterm_place', 'label': 'Named place', 'type': 'text', 'enabled': true},
    {'scope': 'invoice', 'key': 'project', 'label': 'Project', 'type': 'text', 'enabled': true},
  ];

  testWidgets('delivery terms on an estimate: only when switched on, the place after a term, and saved', (t) async {
    final l = _l('en');
    final fake = await boot(t, '/books/estimates', fake: Details(fields: terms));
    await tap(t, find.widgetWithText(ApButton, l.newEstimate));
    await tap(t, find.text(l.addCustomer));
    await tap(t, find.text('Gulf Freight Services LLC').last);
    await tap(t, find.text(l.addProduct));
    await tap(t, find.text('Consulting day'));
    await tap(t, find.widgetWithText(ApButton, l.saleAdd));
    await tap(t, find.text(l.saleEstimateDetails));
    expect(find.text('Delivery terms (Incoterm)'), findsWidgets);
    expect(find.text('Named place'), findsNothing);
    expect(find.text('Project'), findsNothing, reason: 'other fields are for invoices');
    await tap(t, find.text(l.invFieldNone).last);
    await tap(t, find.text('CIF').last);
    await t.enterText(field('Named place'), 'Hamburg port');
    noProblems(t, 'details');
    await tap(t, find.widgetWithText(ApButton, l.lightSave).last);
    await tap(t, find.widgetWithText(ApButton, l.lightSave));
    expect(fake.puts.single.$2['fields'], [
      {'k': 'incoterm', 'l': 'Delivery terms (Incoterm)', 'v': 'CIF'},
      {'k': 'incoterm_place', 'l': 'Named place', 'v': 'Hamburg port'},
    ]);
  });

  testWidgets('an estimate made into an invoice keeps its delivery terms', (t) async {
    final l = _l('en');
    final fake = await boot(t, '/books/estimates', fake: Quoted());
    await tap(t, find.text('EST-1001'));
    await tap(t, find.text(l.makeInvoice));
    final body = fake.posts.firstWhere((p) => p.$1.endsWith('/invoices')).$2;
    expect(body['fields'], _cif);
  });

  testWidgets('delivery terms show on the new invoice form when the company uses them', (t) async {
    final l = _l('en');
    await boot(t, '/books/invoices/new', fake: Details(fields: terms));
    await typeCustomer(t, l, 'Harrington Shipping');
    await tap(t, find.byType(InvFold).first);
    expect(find.text('Delivery terms (Incoterm)'), findsWidgets);
  });

  testWidgets('a company with more products than one answer holds is searched on the server', (t) async {
    final l = _l('en');
    final fake = Many();
    await boot(t, '/books/invoices/new', fake: fake);
    await typeCustomer(t, l, 'Harrington Shipping');
    await tap(t, find.text(l.addProduct));
    await t.enterText(find.widgetWithText(TextField, l.invProductSearch), 'zebra');
    await t.pumpAndSettle(const Duration(milliseconds: 400));
    expect(find.text('Zebra crossing paint'), findsOneWidget);
    noProblems(t, 'many');
  });

  testWidgets('Arabic, right to left: the new invoice form with its details fits the phone', (t) async {
    final l = _l('ar');
    await boot(t, '/books/invoices/new', locale: 'ar');
    noProblems(t, 'arabic');
    await typeCustomer(t, l, 'هارينغتون');
    noProblems(t, 'arabic customer');
    expect(find.text(l.addProduct), findsOneWidget);
    expect(find.text(l.invBillTo), findsOneWidget);
    expect(find.text(l.invDetails), findsOneWidget);
    expect(Directionality.of(t.element(find.text(l.invBillTo))), TextDirection.rtl);
    await tap(t, find.text(l.invBillTo));
    await tap(t, find.text(l.invDetails));
    await addOneTime(t, l, 'نقل', price: '300');
    await tap(t, find.text('نقل'));
    await tap(t, find.text(l.invLineDetails));
    noProblems(t, 'arabic open');
    expect(find.byType(ApButton), findsWidgets);
  });

  for (final code in ['en', 'ar']) {
    testWidgets('$code: every step fits a small phone with text twice the size', (t) async {
      final l = _l(code);
      await boot(t, '/books/invoices/new', locale: code);
      t.view.physicalSize = const Size(320, 640);
      t.platformDispatcher.textScaleFactorTestValue = 2;
      addTearDown(t.platformDispatcher.clearTextScaleFactorTestValue);
      await t.pumpAndSettle();
      Future<void> go(Finder f, String where) async {
        await t.scrollUntilVisible(f.first, 120, scrollable: find.byType(Scrollable).last);
        await t.ensureVisible(f.first);
        await t.pumpAndSettle();
        await t.tap(f.first);
        await t.pumpAndSettle();
        noProblems(t, '$code $where');
      }

      await go(find.text(l.addCustomer), 'customers');
      await go(find.text('Gulf Freight Services LLC'), 'customer on');
      await go(find.text(l.addProduct), 'products');
      await go(find.text('Ocean freight, 20ft container'), 'item');
      await go(find.widgetWithText(ApButton, l.saleAdd), 'item on');
      await go(find.text(l.saleInvoiceDetails), 'dates');
    });
  }
}
