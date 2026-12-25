import 'package:askvi_app/features/company/companies.dart';
import 'package:askvi_app/features/company/firm_access.dart';
import 'package:askvi_app/features/shell/nav.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  FirmAccess firm(List<String>? books, {bool payroll = true}) => FirmAccess(name: 'Ashford Advisory', books: books, payroll: payroll);
  final all = [for (final a in navAreas) ...[a.path, ...routedPages(a).map((p) => p.path)]];
  List<String> open(FirmAccess? f) => [for (final p in all) if ((p.startsWith('/books') || p == '/more/books-settings') && pathOpen(f, p)) p];

  test('no firm, or a server that sends nothing: everything is open', () {
    expect(all.every((p) => pathOpen(null, p)), isTrue);
    expect(all.every((p) => pathOpen(firm(null), p)), isTrue);
    expect(Company.fromJson({'id': 'a', 'name': 'A'}).firm, isNull);
  });

  test('the server list is read', () {
    final f = Company.fromJson({'id': 'a', 'name': 'A', 'firm': {'name': 'Ashford', 'books': ['bills'], 'payroll': false}}).firm!;
    expect(f.name, 'Ashford');
    expect(f.books, ['bills']);
    expect(f.payroll, isFalse);
    expect(Company.fromJson({'id': 'a', 'name': 'A', 'firm': {'name': 'Ashford', 'books': null, 'payroll': true}}).firm!.books, isNull);
  });

  test('accounting off and payroll off leave nothing of either', () {
    expect(open(firm(const [], payroll: false)), isEmpty);
    expect(pathOpen(firm(const [], payroll: false), '/books/payroll/runs/1/payslips'), isFalse);
    expect(open(firm(const [])), ['/books/payroll', '/books/gratuity']);
    // Company, documents, Vi and settings stay.
    expect(all.where((p) => !p.startsWith('/books') && p != '/more/books-settings').every((p) => pathOpen(firm(const [], payroll: false), p)), isTrue);
  });

  test('only the ticked parts open', () {
    expect(open(firm(const ['estimates', 'invoices', 'expenses'], payroll: false)), ['/books', '/books/invoices', '/books/estimates', '/books/expenses', '/books/customers', '/books/suppliers', '/books/products']);
    expect(open(firm(const ['payments'], payroll: false)), ['/books', '/books/invoices', '/books/bills', '/books/payments-received', '/books/payments-made']);
    expect(pathOpen(firm(const ['payments']), '/books/invoices/new'), isFalse);
    expect(pathOpen(firm(const ['payments']), '/books/invoices/abc'), isTrue);
    expect(pathOpen(firm(const ['expenses']), '/books/expenses/new?scan=1'), isTrue);
    expect(pathOpen(firm(const ['invoices']), '/books/receipts'), isFalse);
    expect(pathOpen(firm(const ['invoices', 'payments']), '/books/receipts/new'), isTrue);
  });

  test('looking only: every page, nothing to add', () {
    final f = firm(const ['reports']);
    expect(open(f).contains('/books/ledger') && open(f).contains('/books/receipts'), isTrue);
    expect(open(f).contains('/more/books-settings'), isFalse);
    expect(['invoices', 'bills', 'expenses', 'receipts'].any((w) => pathOpen(f, '/books/$w/new') || canMake(f, w)), isFalse);
    expect(seesTotals(f), isTrue);
    expect(seesTotals(firm(const ['invoices'])), isFalse);
  });

  test('the row of tabs leaves out what is closed', () {
    expect(subTabsFor('/books/invoices', firm(const ['invoices']))!.map((t) => t.path), ['/books', '/books/invoices', '/books/customers', '/books/products']);
    expect(subTabsFor('/books/invoices')!.length, 10);
  });
}
