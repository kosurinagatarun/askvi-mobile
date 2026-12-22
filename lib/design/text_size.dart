import 'package:flutter/widgets.dart';

/// Sora draws wider and taller than the font the app had before, so at the same numbers the app looked
/// zoomed in (owner, 2026-12-22). Text is drawn at nine tenths, on top of the size chosen on the phone.
/// Arabic keeps its size: its font did not change.
class SoraSize extends TextScaler {
  const SoraSize(this.phone);
  static const factor = .9;

  /// The size the person chose on their phone.
  final TextScaler phone;

  @override
  double scale(double fontSize) => phone.scale(fontSize) * factor;

  @override
  // ignore: deprecated_member_use
  double get textScaleFactor => phone.textScaleFactor * factor;

  @override
  bool operator ==(Object other) => other is SoraSize && other.phone == phone;

  @override
  int get hashCode => Object.hash(SoraSize, phone);
}
