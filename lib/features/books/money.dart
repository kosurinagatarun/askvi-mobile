import 'package:flutter/material.dart';
import '../../core/env.dart';
import '../../design/tokens.dart';

/// Dirham amounts arrive as whole fils, so nothing is rounded here.
String money(Object? fils, [String currency = 'AED']) {
  final n = fils is num ? fils.round() : 0;
  final abs = n.abs();
  final whole = (abs ~/ 100).toString().replaceAllMapped(RegExp(r'\B(?=(\d{3})+(?!\d))'), (_) => ',');
  return '${n < 0 ? '-' : ''}$currency $whole.${(abs % 100).toString().padLeft(2, '0')}';
}

/// What a person typed, as a plain price ("1,500.5" and Arabic digits are fine), or null.
String? cleanPrice(String typed) {
  const arabic = '٠١٢٣٤٥٦٧٨٩';
  final text = typed
      .trim()
      .split('')
      .map((c) => arabic.contains(c) ? '${arabic.indexOf(c)}' : (c == '٫' ? '.' : c))
      .join()
      .replaceAll(RegExp('[,٬]'), '');
  return RegExp(r'^(0|[1-9]\d{0,8})(\.\d{1,2})?$').hasMatch(text) ? text : null;
}

int filsOf(String price) {
  final parts = price.split('.');
  return int.parse(parts[0]) * 100 + (parts.length > 1 ? int.parse(parts[1].padRight(2, '0')) : 0);
}

/// VAT on one line, rounded the way the server rounds it.
int vatOf(int netFils, String treatment) => treatment == 'standard' ? (netFils * 500 + 5000) ~/ 10000 : 0;

class Money extends StatelessWidget {
  const Money(this.fils, {super.key, this.size = 14, this.bold = false, this.color, this.weight});
  final FontWeight? weight;
  final Object? fils;
  final double size;
  final bool bold;
  final Color? color;
  @override
  Widget build(BuildContext context) => Text(
    money(fils),
    textDirection: TextDirection.ltr,
    style: TextStyle(
      fontSize: size,
      fontWeight: weight ?? (bold ? FontWeight.w700 : FontWeight.w500),
      color: color ?? (fils is num && (fils! as num) < 0 ? AP.neg : null),
      fontFeatures: const [FontFeature.tabularFigures()],
    ),
  );
}

/// The accounting routes the website and the app share (outside the app's own `/api/mobile`).
String sharedBooks(String companyId, String rest) => '${Env.apiBase}/api/accounting/native/v1/companies/$companyId/$rest';

/// The currencies an invoice or a bank account can be in, as the website offers them. The books stay in AED.
const bookCurrencies = ['AED', 'USD', 'EUR', 'GBP', 'INR', 'SAR', 'CHF', 'JPY', 'BHD'];

/// An account's balance as the website Chart and Banking show it: a EUR or USD account in its own currency
/// first ("EUR 2,860.98"), with the AED the books carry beside it ("AED 18,388.69 · partly" when older entries
/// have no EUR amount yet). An AED account shows its AED balance only.
class AccountMoney extends StatelessWidget {
  const AccountMoney(this.account, {super.key, this.balanceKey = 'balance', this.size = 14, this.partlyLabel});
  final Map account;
  final String balanceKey;
  final double size;
  /// The word for "partly" in the person's language.
  final String? partlyLabel;

  @override
  Widget build(BuildContext context) {
    final foreign = account['foreign'];
    if (foreign is! Map) return Money(account[balanceKey], bold: true, size: size);
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Text('${foreign['text']}', textDirection: TextDirection.ltr, style: TextStyle(fontSize: size, fontWeight: FontWeight.w700, fontFeatures: const [FontFeature.tabularFigures()])),
        Text(
          [money(account[balanceKey]), if (foreign['partly'] == true && partlyLabel != null) partlyLabel].join(' · '),
          textDirection: TextDirection.ltr,
          style: const TextStyle(fontSize: 12, color: AP.t3),
        ),
      ],
    );
  }
}

/// ISO 4217 decimals: JPY none, BHD three, the rest two.
int currencyDecimals(String currency) => currency == 'JPY' ? 0 : currency == 'BHD' ? 3 : 2;

/// An amount typed in a currency with [decimals] places ("1,250.5", Arabic digits fine) as minor units, or null.
int? minorOf(String typed, int decimals) {
  const arabic = '٠١٢٣٤٥٦٧٨٩';
  final text = typed.trim().split('').map((c) => arabic.contains(c) ? '${arabic.indexOf(c)}' : (c == '٫' ? '.' : c)).join().replaceAll(RegExp('[,٬]'), '');
  final m = RegExp(r'^(\d{1,12})(?:\.(\d*))?$').firstMatch(text);
  if (m == null || (m.group(2)?.length ?? 0) > decimals) return null;
  final frac = (m.group(2) ?? '').padRight(decimals, '0');
  return int.parse(m.group(1)!) * _pow10(decimals) + (decimals == 0 ? 0 : int.parse(frac));
}

int _pow10(int n) => [1, 10, 100, 1000][n];

/// Minor units as plain text in that currency's decimals ("2860.98", "1500", "12.500").
String plainIn(int minor, int decimals) {
  if (decimals == 0) return '$minor';
  final unit = _pow10(decimals);
  return '${minor ~/ unit}.${(minor % unit).toString().padLeft(decimals, '0')}';
}
