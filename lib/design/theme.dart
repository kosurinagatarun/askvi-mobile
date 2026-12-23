import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'icons.dart';
import 'tokens.dart';
import 'chrome.dart' show AppBackdrop;

/// iPhone slide with swipe-back, but the new screen carries its own ground. Screens are transparent over
/// the shared backdrop, so without this the old screen shows through the slide (screens overlapping).
class _OpaqueCupertino extends PageTransitionsBuilder {
  const _OpaqueCupertino();
  @override
  Widget buildTransitions<T>(PageRoute<T> route, BuildContext context, Animation<double> animation, Animation<double> secondary, Widget child) =>
      const CupertinoPageTransitionsBuilder().buildTransitions<T>(route, context, animation, secondary, AppBackdrop(child: child));
}

ThemeData buildTheme() {
  final base = ThemeData(
    brightness: AP.dark ? Brightness.dark : Brightness.light,
    useMaterial3: true,
    // Both bundled with the app; Sora has no Arabic letters, so Arabic falls back to Plex.
    fontFamily: 'Sora',
    fontFamilyFallback: const ['IBMPlexSansArabic'],
    colorScheme: ColorScheme.fromSeed(seedColor: AP.mid, brightness: AP.dark ? Brightness.dark : Brightness.light).copyWith(
      primary: AP.mid,
      onPrimary: AP.onBlue,
      secondary: AP.amber,
      onSecondary: AP.onAmber,
      surface: AP.surf,
      onSurface: AP.t1,
      error: AP.neg,
      outline: AP.line,
    ),
    chipTheme: ChipThemeData(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AP.chipRadius)),
      side: BorderSide(color: AP.t1),
    ),
    scaffoldBackgroundColor: AP.canvasApp,
    pageTransitionsTheme: const PageTransitionsTheme(builders: {
      TargetPlatform.iOS: _OpaqueCupertino(),
      TargetPlatform.macOS: _OpaqueCupertino(),
      // Android had the fading zoom, which shows the old screen through the new one ("double screen",
      // owner 2026-12-19). iPhone's opaque slide is fine, so every platform now uses it.
      TargetPlatform.android: _OpaqueCupertino(),
      TargetPlatform.fuchsia: _OpaqueCupertino(),
      TargetPlatform.linux: _OpaqueCupertino(),
      TargetPlatform.windows: _OpaqueCupertino(),
    }),
    splashColor: const Color(0x142B5BE0),
    highlightColor: const Color(0x0F2B5BE0),
    dividerColor: AP.line,
    splashFactory: InkRipple.splashFactory,
  );
  final text = base.textTheme.apply(
    bodyColor: AP.t1,
    displayColor: AP.t1,
  );
  return base.copyWith(
    textTheme: text,
    // Plain word buttons ("Mark all read", "Attach a file") use the blue that reads on either page.
    textButtonTheme: TextButtonThemeData(style: TextButton.styleFrom(foregroundColor: AP.link)),
    // The back and close buttons Flutter adds by itself.
    actionIconTheme: ActionIconThemeData(
      backButtonIconBuilder: (_) => const Icon(TI.chevronBack),
      closeButtonIconBuilder: (_) => const Icon(TI.close),
    ),
    appBarTheme: AppBarTheme(
      backgroundColor: Colors.transparent,
      foregroundColor: AP.t1,
      elevation: 0,
      scrolledUnderElevation: 0,
      systemOverlayStyle: AP.dark ? SystemUiOverlayStyle.light : SystemUiOverlayStyle.dark,
    ),
    bottomSheetTheme: const BottomSheetThemeData(dragHandleColor: Color(0xFFCFCFCB), dragHandleSize: Size(40, 5)),
    dialogTheme: DialogThemeData(
      backgroundColor: AP.surf2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AP.rMomentXl)),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: AP.surf2,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 15),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AP.rLg),
        borderSide: BorderSide(color: AP.line3),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AP.rLg),
        borderSide: BorderSide(color: AP.line3),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AP.rLg),
        borderSide: const BorderSide(color: AP.mid, width: 1.5),
      ),
    ),
  );
}
