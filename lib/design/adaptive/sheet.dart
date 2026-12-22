import 'package:flutter/material.dart';
import '../icons.dart';
import '../tokens.dart';
import 'breakpoints.dart';

/// Tells cards below that they sit on a pop-up, where they are white.
class SheetScope extends InheritedWidget {
  const SheetScope({super.key, required super.child});
  static bool of(BuildContext context) => context.dependOnInheritedWidgetOfExactType<SheetScope>() != null;
  @override
  bool updateShouldNotify(SheetScope old) => false;
}

Color get _sheetGround => AP.canvasApp;

/// Phone: a drawer from the bottom. Tablet and desktop: a drawer from the side,
/// or, for a short choice ([window]), a window in the middle.
Future<T?> showApSheet<T>(BuildContext context, {required String title, required WidgetBuilder builder, bool window = false, bool compact = false}) {
  final phone = ScreenSize.of(context) == ScreenSize.phone;
  // On a phone the pop-up runs to the edge of the screen: its end stays clear of the phone's own bar.
  Widget body(BuildContext c) => SingleChildScrollView(
    padding: EdgeInsets.fromLTRB(AP.s4, 0, AP.s4, AP.s4 + (phone ? MediaQuery.paddingOf(c).bottom : 0)),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: EdgeInsets.only(bottom: compact ? AP.s1 : AP.s3),
          child: Row(
            children: [
              Expanded(child: Text(title, style: TextStyle(fontSize: compact ? 18 : 26, fontWeight: FontWeight.w600, letterSpacing: compact ? -.2 : -.5, height: 1.1))),
              const SizedBox(width: AP.s3),
              _CloseDot(onPressed: () => Navigator.of(c).pop()),
            ],
          ),
        ),
        SheetScope(child: builder(c)),
      ],
    ),
  );
  if (phone) {
    return showModalBottomSheet<T>(
      context: context,
      useRootNavigator: true,
      barrierColor: const Color(0x61151515),
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      backgroundColor: _sheetGround,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(AP.rMomentXl))),
      builder: body,
    );
  }
  if (window) {
    return showDialog<T>(
      context: context,
      builder: (c) => Dialog(
        backgroundColor: _sheetGround,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 480),
          child: Padding(padding: const EdgeInsets.only(top: AP.s2), child: body(c)),
        ),
      ),
    );
  }
  return showApDrawer<T>(
    context,
    label: title,
    builder: (c) => SafeArea(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const SizedBox(height: AP.s4),
          Expanded(child: Align(alignment: Alignment.topCenter, child: body(c))),
        ],
      ),
    ),
  );
}

/// A full-height panel that slides in from the end of the screen.
Future<T?> showApDrawer<T>(BuildContext context, {required String label, required WidgetBuilder builder, double width = 440}) {
  final still = MediaQuery.disableAnimationsOf(context);
  return showGeneralDialog<T>(
    context: context,
    barrierDismissible: true,
    barrierLabel: label,
    barrierColor: const Color(0x61151515),
    transitionDuration: still ? Duration.zero : AP.med,
    pageBuilder: (c, _, _) => Align(
      alignment: AlignmentDirectional.centerEnd,
      child: ClipRRect(
        borderRadius: const BorderRadiusDirectional.horizontal(start: Radius.circular(AP.rMomentXl)),
        child: Material(
          color: _sheetGround,
          child: SizedBox(width: width, height: double.infinity, child: builder(c)),
        ),
      ),
    ),
    transitionBuilder: (c, animation, _, child) => SlideTransition(
      position: Tween(begin: Offset(Directionality.of(c) == TextDirection.rtl ? -.3 : .3, 0), end: Offset.zero)
          .animate(CurvedAnimation(parent: animation, curve: AP.ease)),
      child: FadeTransition(opacity: animation, child: child),
    ),
  );
}

/// The round close button in the corner of a pop-up.
class _CloseDot extends StatelessWidget {
  const _CloseDot({required this.onPressed});
  final VoidCallback onPressed;
  @override
  Widget build(BuildContext context) => IconButton(
    tooltip: MaterialLocalizations.of(context).closeButtonLabel,
    onPressed: onPressed,
    style: IconButton.styleFrom(foregroundColor: AP.t1, fixedSize: const Size(40, 40)),
    icon: const Icon(TI.close, size: 18),
  );
}
