import 'package:flutter/material.dart';
import '../l10n/l10n.dart';
import 'adaptive/breakpoints.dart';
import 'adaptive/page.dart';
import 'adaptive/sheet.dart';
import 'icons.dart';
import 'tokens.dart';
import 'widgets.dart';

/// A form that fills the screen: the fields scroll, and the total and the save buttons stay in
/// reach at the bottom. With little height (keyboard open, a phone on its side, very large text)
/// they go to the end of the fields instead, so there is always room to type.
class FormFrame extends StatelessWidget {
  const FormFrame({super.key, required this.children, required this.foot, this.maxWidth = 640});
  final List<Widget> children;
  final Widget foot;
  final double maxWidth;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final pinned = box.maxHeight >= 470 * MediaQuery.textScalerOf(context).scale(10) / 10;
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            child: ColoredBox(
              color: AP.formGround,
              child: MediaQuery.removePadding(
                context: context,
                removeBottom: pinned,
                child: ApScroll(maxWidth: maxWidth, children: [...children, if (!pinned) Padding(padding: const EdgeInsets.only(top: AP.s4), child: foot)]),
              ),
            ),
          ),
          if (pinned)
            DecoratedBox(
              decoration: BoxDecoration(color: AP.canvasApp, border: Border(top: BorderSide(color: AP.line))),
              child: SafeArea(
                top: false,
                minimum: const EdgeInsets.only(bottom: 12),
                child: Padding(
                  padding: EdgeInsets.fromLTRB(pageGutter(context), 12, pageGutter(context), 0),
                  child: Center(heightFactor: 1, child: ConstrainedBox(constraints: BoxConstraints(maxWidth: maxWidth), child: foot)),
                ),
              ),
            ),
        ],
      );
    },
  );
}

/// The end of every form, as on an invoice: what is wrong, the total, then two buttons side by side,
/// the quieter one first. Without [second] it is Cancel, which leaves the form.
class FormFoot extends StatelessWidget {
  const FormFoot({super.key, required this.main, this.second, this.onCancel, this.error, this.total});
  final Widget main;
  final Widget? second;
  final VoidCallback? onCancel;
  final String? error;
  final Widget? total;

  @override
  Widget build(BuildContext context) {
    final left = second ?? ApButton(context.l10n.cancel, kind: BtnKind.secondary, onPressed: onCancel ?? () => Navigator.of(context).pop());
    // Very large text: one above the other, so the words are not cut.
    final stacked = MediaQuery.textScalerOf(context).scale(10) >= 15;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (error case final e?)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Semantics(liveRegion: true, child: Text(e, style: TextStyle(color: AP.neg, fontSize: 13))),
          ),
        ?total,
        if (stacked) ...[main, const SizedBox(height: 10), left] else Row(children: [Expanded(child: left), const SizedBox(width: 10), Expanded(child: main)]),
      ],
    );
  }
}

/// Tells a form that it has a whole page, so its buttons stay at the bottom of it.
class FormPageScope extends InheritedWidget {
  const FormPageScope({super.key, required super.child});
  static bool of(BuildContext context) => context.dependOnInheritedWidgetOfExactType<FormPageScope>() != null;
  @override
  bool updateShouldNotify(FormPageScope old) => false;
}

/// Opens a form. Phone: a full page over the menu, like a new invoice. Tablet and desktop: a drawer from the side.
Future<T?> showApForm<T>(BuildContext context, {required String title, required WidgetBuilder builder}) {
  Widget page(BuildContext context) => Scaffold(
    backgroundColor: AP.canvasApp,
    body: SafeArea(
      bottom: false,
      child: Column(
        children: [
          ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 56),
            child: Padding(
              padding: const EdgeInsetsDirectional.fromSTEB(6, 4, 16, 4),
              child: Row(
                children: [
                  RoundBtn(plain: true, icon: TI.close, tooltip: MaterialLocalizations.of(context).closeButtonLabel, onPressed: () => Navigator.of(context).pop()),
                  const SizedBox(width: 2),
                  Expanded(
                    child: Text(
                      title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(fontSize: 17, fontWeight: FontWeight.w600, height: 1.15, letterSpacing: context.tight(-.2)),
                    ),
                  ),
                ],
              ),
            ),
          ),
          Expanded(child: FormPageScope(child: SheetScope(child: Builder(builder: builder)))),
        ],
      ),
    ),
  );
  if (ScreenSize.of(context) == ScreenSize.phone) {
    return Navigator.of(context, rootNavigator: true).push<T>(MaterialPageRoute<T>(fullscreenDialog: true, builder: page));
  }
  return showApDrawer<T>(context, label: title, builder: page);
}

/// The total line above the save buttons.
class FootTotal extends StatelessWidget {
  const FootTotal(this.label, this.value, {super.key});
  final String label;
  final Widget value;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 10),
    child: Row(
      children: [
        Expanded(child: Text(label, style: TextStyle(fontSize: 13, color: AP.t2))),
        const SizedBox(width: AP.s2),
        Expanded(child: FittedBox(fit: BoxFit.scaleDown, alignment: AlignmentDirectional.centerEnd, child: DefaultTextStyle.merge(style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w600, letterSpacing: -.3), child: value))),
      ],
    ),
  );
}

/// "Notes +": shows a part of the form that most people leave out.
class AddChip extends StatelessWidget {
  const AddChip(this.label, {super.key, required this.onTap});
  final String label;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    label: label,
    excludeSemantics: true,
    onTap: onTap,
    child: GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      // A finger-sized target around a small chip.
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 48, minWidth: 48),
        child: Align(
          widthFactor: 1,
          heightFactor: 1,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: AP.chipBox(),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Flexible(child: Text(label, style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: AP.t1))),
                const SizedBox(width: 6),
                Icon(TI.plus, size: 15, color: AP.t1),
              ],
            ),
          ),
        ),
      ),
    ),
  );
}

/// A small chip that is on or off, in a finger-sized target.
class PickChip extends StatelessWidget {
  const PickChip(this.label, {super.key, required this.selected, required this.onTap});
  final String label;
  final bool selected;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    selected: selected,
    label: label,
    excludeSemantics: true,
    onTap: onTap,
    child: GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 48, minWidth: 48),
        child: Align(
          widthFactor: 1,
          heightFactor: 1,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
            decoration: AP.chipBox(selected: selected),
            child: Text(label, style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: selected ? AP.onBlue : AP.t1)),
          ),
        ),
      ),
    ),
  );
}
