import 'package:askvi_app/features/vi/vi_cards.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('a figure line becomes tiles, other lines stay as text', () {
    final split = splitFigures('Your profit this year.\nIncome: AED 1,290.00 · Expenses: AED 0.00 · Net profit: AED 1,290.00\nPeriod: 1–12 Dec 2026');
    expect(split.figures.map((f) => f.label), ['Income', 'Expenses', 'Net profit']);
    expect(split.figures.last.value, 'AED 1,290.00');
    expect(split.rest, 'Your profit this year.\nPeriod: 1–12 Dec 2026');
  });

  test('a single figure or a sentence with a middle dot is left alone', () {
    expect(splitFigures('VAT payable: AED 3,018.77').figures, isEmpty);
    expect(splitFigures('Paid · on time').figures, isEmpty);
  });

  test('bold labels and negative amounts are read', () {
    final split = splitFigures('**Revenue**: AED 1,912,891.02 · **Discounts given**: -AED 11,366.71');
    expect(split.figures.length, 2);
    expect(split.figures.last.value, '-AED 11,366.71');
  });
}
