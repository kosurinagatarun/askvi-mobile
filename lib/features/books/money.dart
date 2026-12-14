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
