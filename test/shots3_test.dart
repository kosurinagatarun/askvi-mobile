import 'dart:io';
import 'package:askvi_app/main.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'app_helpers.dart';
import 'shots_test.dart' show loadFonts, shot, dir, on, shotKey;

typedef F = Finder;
void main() {
  testWidgets('every pop-up', (t) async {
    Directory(dir).createSync(recursive: true);
    await loadFonts();
    final size = Platform.environment['TABLET'] == '1' ? const Size(834, 1194) : const Size(390, 844);
    final tag = Platform.environment['TABLET'] == '1' ? 'T' : 'P';
    t.view.physicalSize = size * 2; t.view.devicePixelRatio = 2; addTearDown(t.view.reset);
    await t.pumpWidget(RepaintBoundary(key: shotKey, child: const ProviderScope(child: AskViApp())));
    await t.pumpAndSettle(); await signInDemo(t);
    final log = StringBuffer();
    Future<void> closeAll() async {
      for (var i = 0; i < 4; i++) {
        final nav = Navigator.of(t.element(find.byType(Scaffold).last), rootNavigator: true);
        if (nav.canPop()) { nav.pop(); await t.pumpAndSettle(); }
      }
    }
    F txt(String s) => find.text(s).last;
    F inTxt(String s) => find.textContaining(s).last;
    F tip(String s) => find.byTooltip(s).first;
    Future<void> step(String name, String route, List<F Function()> taps) async {
      try {
        await closeAll();
        GoRouter.of(t.element(find.byType(Scaffold).first)).go(route); await t.pumpAndSettle();
        for (final f in taps) { final fin = f(); await t.ensureVisible(fin); await t.tap(fin, warnIfMissed: false); await t.pumpAndSettle(); }
        await shot(t, '$tag-pop-$name'); log.writeln('ok $name');
      } catch (e) { log.writeln('FAIL $name: ${e.toString().split('\n').first}'); }
    }
    await step('upload', '/company/documents', [() => txt('Upload a document')]);
    await step('docmenu', '/company/documents', [() => txt('Trade licence')]);
    await step('c-deldoc', '/company/documents', [() => txt('Trade licence'), () => inTxt('Delete')]);
    await step('person', '/company/people', [() => txt('Add person')]);
    await step('newrequest', '/company/requests', [() => txt('New request')]);
    await step('answer', '/company/requests/req-1', [() => txt('Office address')]);
    await step('invite', '/more/team', [() => txt('Invite someone')]);
    await step('c-cancel-invite', '/more/team', [() => tip('Cancel invitation')]);
    await step('c-remove-access', '/more/team', [() => tip('Remove access')]);
    await step('delete', '/more/settings', [() => txt('Delete account')]);
    await step('payment', '/books/invoices/inv-1', [() => txt('Record payment')]);
    await step('email', '/books/invoices/inv-1', [() => txt('Email')]);
    await step('credit', '/books/invoices/inv-1', [() => txt('Credit note')]);
    await step('customer', '/books/customers', [() => txt('Add customer')]);
    await step('c-remove', '/books/customers', [() => txt('Gulf Star Supplies LLC'), () => txt('Remove')]);
    await step('product', '/books/products', [() => txt('Add product or service')]);
    await step('journal', '/books/journals', [() => txt('New journal')]);
    await step('estimate', '/books/estimates', [() => txt('New estimate')]);
    await step('estimateact', '/books/estimates', [() => txt('Gulf Star Supplies LLC')]);
    await step('spendact', '/books/bills', [() => txt('Marina Print House')]);
    await step('c-record', '/books/bills/b-2', [() => inTxt('Record')]);
    await step('receipt', '/books/bills/new', [() => txt('Photograph receipt')]);
    await step('date', '/books/bills/new', [() => txt('9 Dec 2026')]);
    await step('month', '/books/payroll', [() => txt('Start payroll')]);
    await step('runinput', '/books/payroll/runs/run-1', [() => txt('Priya Menon')]);
    await step('c-approve', '/books/payroll/runs/run-1', [() => txt('Approve payroll')]);
    await step('empview', '/books/payroll/employees', [() => txt('Priya Menon')]);
    await step('payslip', '/books/payroll/runs/run-1/payslips', [() => txt('Priya Menon')]);
    await step('salary', '/books/payroll/runs/run-1/payments', [() => inTxt('Paid outside')]);
    await step('reject', '/books/payroll/runs/run-1/payments', [() => txt('Reject')]);
    await step('gratcalc', '/books/gratuity', [() => txt('Calculate for one person')]);
    await step('attach', '/vi', [() => tip('Attach a file')]);
    await step('history', '/vi', [() => tip('Past chats')]);
    await step('scope', '/vi', [() => txt('Al Noor Trading LLC')]);
    await step('c-record2', '/books/bills', [() => txt('Marina Print House'), () => txt('Record in books')]);
    await step('c-credit2', '/books/invoices/inv-1', [() => txt('Credit note'), () => txt('Issue credit note')]);
    await step('c-verify2', '/books/payroll/runs/run-1/payments', [() => txt('Mark as checked')]);
    await step('choosedoc', '/company/requests/req-1', [() => txt('Office address'), () => inTxt('Choose one of your')]);
    await step('vipanel-tablet', '/books/invoices', [() => txt('Ask Vi')]);
    await step('switch', '/home', [() => txt('Al Noor Trading LLC')]);
    File('$dir/pop-log-$tag.txt').writeAsStringSync(log.toString());
  }, skip: !on);
}
