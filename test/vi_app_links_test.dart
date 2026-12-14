import 'package:flutter_test/flutter_test.dart';
import 'package:askvi_app/features/vi/vi_links.dart';

String? route(String href) {
  final link = parseViLink(href);
  return link is ViAppLink ? link.route : null;
}

void main() {
  test('website links in answers open the matching app screen, never the browser', () {
    expect(route('/app/accounting/sales/customers'), '/books/customers');
    expect(route('/app/accounting/invoices/native'), '/books/invoices');
    expect(route('/app/accounting/sales/invoices?invoice=0247ba0d-4dc8-4c70-80fe-925c22fac051'), '/books/invoices/0247ba0d-4dc8-4c70-80fe-925c22fac051');
    expect(route('https://console.askvi.ae/app/payroll/employees?companyId=x'), '/books/payroll/employees');
    expect(route('/app/accounting/chart-of-accounts'), '/books');
    expect(route('/app/companies/0247ba0d-4dc8-4c70-80fe-925c22fac051/documents'), '/company/documents');
    expect(route('/app/tickets/abc'), '/more/support');
    expect(route('/app/something-new'), '/home');
  });

  test('requests, confirm links and outside sites keep their own handling', () {
    expect(parseViLink('/app/requests/0247ba0d-4dc8-4c70-80fe-925c22fac051'), isA<ViRequestLink>());
    expect(parseViLink('https://google.com'), isA<ViWebLink>());
    expect(parseViLink('https://askvi.ae/pricing'), isA<ViWebLink>());
  });
}
