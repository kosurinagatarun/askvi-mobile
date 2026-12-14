import 'package:flutter/material.dart';

/// Design tokens of the v2 look: dark header, light sheet, soft blue and amber.
class AP {
  AP._();
  static const mid = Color(0xFF2B5BE0);
  static const mid2 = Color(0xFF1E46B8);
  static const mid3 = Color(0xFF17338C);
  static const midSoft = Color(0xFF4B78F0);
  static const focus = Color(0xFF2B5BE0);
  static const ink = Color(0xFF171717);
  static const ink2 = Color(0xFF171717);
  static const inkLine = Color(0xFF2B2B2B);
  static const onInk2 = Color(0xFFA3A39F);
  static const glass = Color(0xFFF7F7F5);
  static const rim = Color(0xFFFFFFFF);
  static const amber = Color(0xFFF5A30F);
  static const amberHi = Color(0xFFF9C45A);
  static const amberSoft = Color(0xFFFCE6BE);
  static const amberInk = Color(0xFF8A5300);
  static const onAmber = Color(0xFF171717);
  static const t1 = Color(0xFF151515);
  static const t2 = Color(0xFF5A5A56);
  static const t3 = Color(0xFF666662);
  static const t4 = Color(0xFF8A8A86);
  static const onBlue = Color(0xFFFFFFFF);
  static const onBlue2 = Color(0xFFDDE6FB);
  static const onBlue3 = Color(0xFFBFDBFE);
  static const canvas = Color(0xFFFFFFFF);
  static const canvasApp = Color(0xFFECECE9);
  static const surf = Color(0xFFF7F7F5);
  static const surf2 = Color(0xFFFFFFFF);
  static const surf3 = Color(0xFFE9E9E5);
  static const line = Color(0xFFE7E7E3);
  static const line2 = Color(0xFFEFEFEB);
  static const line3 = Color(0xFFE3E3DF);
  static const tint = Color(0xFFE6ECFB);
  static const tint2 = Color(0xFFD3DEF8);
  static const pos = Color(0xFF2D6B36);
  static const posBg = Color(0xFFDDF0DF);
  static const neg = Color(0xFFA3321F);
  static const negBg = Color(0xFFF8DCD8);
  static const warn = Color(0xFF8A5300);
  static const warnBg = Color(0xFFFCE6BE);
  static const info = Color(0xFF2B5BE0);
  static const infoBg = Color(0xFFE6ECFB);

  static const gradPrimary = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [Color(0xFF4B78F0), mid, mid2],
  );
  static const gradAmber = LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [amberHi, amber]);
  static const gradHero = LinearGradient(begin: Alignment(-0.6, -1), end: Alignment(0.6, 1), colors: [mid, mid2, mid3]);

  // spacing
  static const s1 = 4.0, s2 = 8.0, s3 = 12.0, s4 = 16.0, s5 = 20.0, s6 = 24.0, s8 = 32.0;
  // radii
  static const rXs = 999.0, rSm = 12.0, rMd = 16.0, r = 28.0, rLg = 18.0, rXl = 24.0;
  static const rMoment = 28.0, rMomentXl = 36.0;
  // motion
  static const fast = Duration(milliseconds: 140);
  static const med = Duration(milliseconds: 240);
  static const ease = Cubic(.2, .7, .2, 1);
  // touch sizes
  static const control = 56.0;
  static const row = 66.0;
  static const tabBarHeight = 84.0;
}
