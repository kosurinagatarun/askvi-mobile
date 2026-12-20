import 'package:askvi_app/features/vi/vi_agents.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('questions go to the right teammate', () {
    expect(pickViAgent('When does my trade licence expire?'), ViAgent.sarah);
    expect(pickViAgent('Is my VAT return due?'), ViAgent.sarah);
    expect(pickViAgent('Show unpaid invoices for November'), ViAgent.akash);
    expect(pickViAgent('What is the gratuity for Ravi?'), ViAgent.raya);
    expect(pickViAgent('Run payroll for December'), ViAgent.raya);
    expect(pickViAgent('Hello'), isNull);
  });
}
