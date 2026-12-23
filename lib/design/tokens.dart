import 'package:flutter/material.dart';

/// Design tokens: the website's colours on a white page (owner approved 2026-12-22).
class AP {
  AP._();

  /// Follows the phone's light or dark setting (set in main.dart before the screens are built).
  static bool dark = false;
  static Color _c(int light, int night) => Color(dark ? night : light);
  /// Blue for words and icons; lighter on the dark page. `mid` stays the button blue.
  static Color get link => _c(0xFF2563EB, 0xFF7EB0FF);
  static Color get link2 => _c(0xFF1D4ED8, 0xFF93BEFF);
  /// A card or bar that is white by day.
  static Color get card => _c(0xFFFFFFFF, 0xFF17213A);
  static const mid = Color(0xFF2563EB);
  static const mid2 = Color(0xFF1D4ED8);
  static const mid3 = Color(0xFF1E3A8A);
  static const midSoft = Color(0xFF3B82F6);
  static const focus = Color(0xFF2563EB);
  static Color get ink => _c(0xFF0F172A, 0xFF1A2644);
  static const ink2 = Color(0xFF0F172A);
  static const inkLine = Color(0xFF1F2A44);
  static const onInk2 = Color(0xFF94A3B8);
  static Color get glass => _c(0xFFF8F8F6, 0xFF151E33);
  static const rim = Color(0xFFFFFFFF);
  static const amber = Color(0xFFF59E0B);
  static const amberHi = Color(0xFFFCD34D);
  static Color get amberSoft => _c(0xFFFEF3C7, 0xFF3D2E0A);
  static Color get amberInk => _c(0xFF92400E, 0xFFFCD34D);
  static const onAmber = Color(0xFF171717);
  static Color get t1 => _c(0xFF0F172A, 0xFFF1F5F9);
  static Color get t2 => _c(0xFF475569, 0xFFCBD5E1);
  static Color get t3 => _c(0xFF5B677A, 0xFFA3B0C4);
  static Color get t4 => _c(0xFF94A3B8, 0xFF64748B);
  static const onBlue = Color(0xFFFFFFFF);
  static const onBlue2 = Color(0xFFDDE6FB);
  static const onBlue3 = Color(0xFFBFDBFE);
  static Color get canvas => _c(0xFFFFFFFF, 0xFF0B1120);
  /// Behind the white cards of a form: very light blue, so they stand out (owner, 2026-12-23).
  static Color get formGround => _c(0xFFEFF4FF, 0xFF0B1120);

  /// Small tappable chips: the outline button's look, one size down (owner, 2026-12-23).
  static const chipRadius = 10.0;
  static BoxDecoration chipBox({bool selected = false}) => BoxDecoration(
    color: selected ? mid : surf2,
    borderRadius: BorderRadius.circular(chipRadius),
    border: Border.all(color: selected ? mid : t1),
  );
  static Color get canvasApp => _c(0xFFFFFFFF, 0xFF0B1120);
  static Color get surf => _c(0xFFF8F8F6, 0xFF121A2C);
  static Color get surf2 => _c(0xFFFFFFFF, 0xFF17213A);
  static Color get surf3 => _c(0xFFEEEEEA, 0xFF222D47);
  static Color get line => _c(0xFFEAEAE6, 0xFF273250);
  static Color get line2 => _c(0xFFF0F0EC, 0xFF1F2941);
  static Color get line3 => _c(0xFFE2E5EA, 0xFF33405F);
  static Color get tint => _c(0xFFEFF4FF, 0xFF17264A);
  static Color get tint2 => _c(0xFFDBE6FE, 0xFF22386B);
  static Color get pos => _c(0xFF166534, 0xFF6EE7A0);
  static Color get posBg => _c(0xFFE3F3E7, 0xFF10331F);
  static Color get neg => _c(0xFFA3321F, 0xFFFCA5A5);
  static Color get negBg => _c(0xFFF8DCD8, 0xFF45191A);
  static Color get warn => _c(0xFF92400E, 0xFFFCD34D);
  static Color get warnBg => _c(0xFFFEF3C7, 0xFF3D2E0A);
  static Color get info => _c(0xFF1D4ED8, 0xFF93C5FD);
  static Color get infoBg => _c(0xFFEFF4FF, 0xFF17264A);

  static const gradPrimary = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [midSoft, mid, mid2],
  );
  static const gradAmber = LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [amberHi, amber]);
  static const gradHero = LinearGradient(begin: Alignment(-0.6, -1), end: Alignment(0.6, 1), colors: [mid, mid2, mid3]);

  // spacing
  static const s1 = 4.0, s2 = 8.0, s3 = 12.0, s4 = 16.0, s5 = 20.0, s6 = 24.0, s8 = 32.0;
  // radii
  static const rXs = 999.0, rSm = 12.0, rMd = 16.0, r = 22.0, rLg = 18.0, rXl = 24.0;
  static const rMoment = 22.0, rMomentXl = 36.0;
  // motion
  static const fast = Duration(milliseconds: 140);
  static const med = Duration(milliseconds: 240);
  static const ease = Cubic(.2, .7, .2, 1);
  // touch sizes
  static const control = 48.0;
  static const row = 66.0;
  static const tabBarHeight = 84.0;
}
