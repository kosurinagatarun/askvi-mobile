import 'package:flutter/material.dart';
import 'adaptive/page.dart';
import 'icons.dart';
import 'tokens.dart';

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
            child: MediaQuery.removePadding(
              context: context,
              removeBottom: pinned,
              child: ApScroll(maxWidth: maxWidth, children: [...children, if (!pinned) Padding(padding: const EdgeInsets.only(top: AP.s4), child: foot)]),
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
      // A finger-sized target around a small pill.
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 48, minWidth: 48),
        child: Align(
          widthFactor: 1,
          heightFactor: 1,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(color: AP.surf2, borderRadius: BorderRadius.circular(999), border: Border.all(color: AP.line3)),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Flexible(child: Text(label, style: TextStyle(fontSize: 13, fontWeight: FontWeight.w500, color: AP.t2))),
                const SizedBox(width: 6),
                Icon(TI.plus, size: 15, color: AP.link),
              ],
            ),
          ),
        ),
      ),
    ),
  );
}
