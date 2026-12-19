import 'package:flutter_test/flutter_test.dart';
import 'package:askvi_app/features/vi/vi_links.dart';

String? route(String href) {
  final link = parseViLink(href);
  return link is ViAppLink ? link.route : null;
}

String? web(String href) {
  final link = parseViLink(href);
  return link is ViWebPageLink ? link.path : null;
}

void main() {
  test('website links in answers open the matching app screen, never the browser', () {
    expect(route('/app/accounting/sales/customers'), '/books/customers');
    expect(route('/app/accounting/invoices/native'), '/books/invoices');
    expect(route('/app/accounting/sales/invoices?invoice=0247ba0d-4dc8-4c70-80fe-925c22fac051'), '/books/invoices/0247ba0d-4dc8-4c70-80fe-925c22fac051');
    expect(route('https://console.askvi.ae/app/payroll/employees?companyId=x'), '/books/payroll/employees');
    expect(route('/app/accounting/budgets'), '/books');
    expect(route('/app/accounting/sales/receipts'), '/books/receipts');
    expect(route('/app/help/how-to-add-an-employee'), '/more/help/how-to-add-an-employee');
    expect(route('/app/help'), '/more/help');
    expect(route('/app/companies/0247ba0d-4dc8-4c70-80fe-925c22fac051/documents'), '/company/documents');
    expect(route('/app/tickets/abc'), '/more/support');
    expect(route('/app/something-new'), '/home');
  });

  test('Books, payroll and settings pages in the light app open their own screens', () {
    expect(route('/app/accounting/purchases/vendors?companyId=x'), '/books/suppliers');
    expect(route('/app/accounting/reports/profit-and-loss?from=2026-01-01'), '/books/reports/profit-and-loss');
    expect(route('/app/accounting/reports'), '/books/reports');
    expect(route('/app/payroll/employees'), '/books/payroll/employees');
    expect(route('/app/reminders'), '/more/reminders');
    expect(route('/app/settings/profile'), '/more/settings');
  });

  test('pages only the website has open the signed web link, not a dead end', () {
    for (final kind in ['balance-sheet', 'trial-balance', 'cash-flow', 'receivables', 'payables', 'vat', 'unknown']) {
      expect(web('/app/accounting/reports/$kind?from=2026-01-01'), '/app/accounting/reports/$kind?from=2026-01-01', reason: kind);
      expect(route('/app/accounting/reports/$kind'), isNull, reason: kind);
    }
    expect(web('https://console.askvi.ae/app/accounting/reports/balance-sheet?companyId=abc&asOf=2026-12-31'), '/app/accounting/reports/balance-sheet?companyId=abc&asOf=2026-12-31');
    for (final page in [
      '/app/accounting/ledger',
      '/app/accounting/chart-of-accounts',
      '/app/accounting/chart/native',
      '/app/accounting/banking',
      '/app/accounting/banking/reconcile?account=1010',
      '/app/accounting/vat',
      '/app/accounting/journals',
      '/app/accounting/settings/invoice-design',
      '/app/accounting/settings/import',
      '/app/accounting/sales/credit-notes',
      '/app/accounting/sales/payments',
      '/app/accounting/purchases/payments',
      '/app/accounting/purchases/vendor-credits',
      '/app/payroll/reports',
      '/app/payroll/history',
      '/app/payroll/settings',
      '/app/settings/api-keys',
      '/app/upgrade',
    ]) {
      expect(web(page), page, reason: page);
    }
    // Pages the light app has stay in the app.
    expect(web('/app/accounting/reports/profit-and-loss'), isNull);
    expect(web('/app/accounting/sales/invoices'), isNull);
    expect(web('/app/payroll/employees'), isNull);
    expect(web('/app/billing'), isNull);
    expect(web('/api/mobile/v1/help'), isNull);
  });

  test('requests, confirm links and outside sites keep their own handling', () {
    expect(parseViLink('/app/requests/0247ba0d-4dc8-4c70-80fe-925c22fac051'), isA<ViRequestLink>());
    expect(parseViLink('https://google.com'), isA<ViWebLink>());
    expect(parseViLink('https://evil.example/app/accounting'), isA<ViWebLink>());
  });

  test('every console page has an app screen or the signed web link (src/app/app/** on 2026-12-15)', () {
    const id = '0247ba0d-4dc8-4c70-80fe-925c22fac051';
    const pages = <String, String>{
      '/app': '/home',
      '/app/accounting': '/books',
      '/app/accounting/bills': '/books/bills',
      '/app/accounting/contacts/native': '/books/customers',
      '/app/accounting/expenses': '/books/expenses',
      '/app/accounting/expenses/bulk': '/books/expenses',
      '/app/accounting/expenses/choose': '/books/expenses',
      '/app/accounting/expenses/native': '/books/expenses',
      '/app/accounting/expenses/new': '/books/expenses/new',
      '/app/accounting/invoices/edit': '/books/invoices',
      '/app/accounting/invoices/new': '/books/invoices/new',
      '/app/accounting/native-preview': '/books',
      '/app/accounting/products/native': '/books/products',
      '/app/accounting/purchases/bills': '/books/bills',
      '/app/accounting/purchases/expenses': '/books/expenses',
      '/app/accounting/reports/native': '/books/reports',
      '/app/accounting/sales/receipts': '/books/receipts',
      '/app/billing/thank-you': '/more/billing',
      '/app/billing/cancelled': '/more/billing',
      '/app/chat': '/vi',
      '/app/coming-next': '/home',
      '/app/companies': '/company',
      '/app/companies/$id': '/company',
      '/app/companies/$id/ask': '/vi',
      '/app/companies/$id/people/$id': '/company/people',
      '/app/companies/$id/review': '/company',
      '/app/companies/new/upload': '/company/add',
      '/app/compliance': '/company/compliance',
      '/app/documents': '/company/documents',
      '/app/inbox': '/home/inbox',
      '/app/payroll': '/books/payroll',
      '/app/payroll/employees/$id': '/books/payroll/employees/$id',
      '/app/payroll/employees/new': '/books/payroll/employees/new',
      '/app/payroll/payslips/$id': '/books/payroll/runs/$id/payslips',
      '/app/payroll/run': '/books/payroll/payments',
      '/app/payroll/run/$id': '/books/payroll/runs/$id',
      '/app/payroll/wps': '/books/payroll/payments',
      '/app/people': '/company/people',
      '/app/team-invitations/accept': '/home',
      '/app/tickets/new': '/more/support/new',
      '/app/tickets/$id': '/more/support/$id',
      '/app/vi/$id': '/vi',
    };
    pages.forEach((page, screen) => expect(route(page), screen, reason: page));
  });

  test('website pages open in the app: a matching screen, or the page inside the app', () {
    expect(route('https://askvi.ae/pricing'), '/more/billing');
    expect(route('https://askvi.ae/contact'), '/more/support');
    expect(route('https://www.askvi.ae/gratuity-calculator'), '/books/gratuity');
    expect(parseViLink('https://askvi.ae/privacy'), isA<ViReadingLink>());
    expect(parseViLink('https://askvi.ae/features'), isA<ViReadingLink>());
  });
}
