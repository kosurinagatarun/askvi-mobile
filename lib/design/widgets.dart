import 'package:flutter/material.dart';
import 'adaptive/sheet.dart' show SheetScope;
import 'adaptive/breakpoints.dart';
import 'icons.dart';
import 'tokens.dart';

enum BtnKind { primary, amber, secondary, ghost, ghostOnBlue, soft, danger, glassLight, glassDark }

/// 48px button. One primary per screen; amber only for Vi or the key action.
class ApButton extends StatelessWidget {
  const ApButton(this.label, {super.key, this.onPressed, this.kind = BtnKind.primary, this.block = true, this.loading = false, this.icon, this.leading});
  final Widget? leading;
  final String label;
  final VoidCallback? onPressed;
  final BtnKind kind;
  final bool block;
  final bool loading;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final enabled = onPressed != null && !loading;
    // On a phone a button is only its words, with a plus after them when it creates something (owner, 2026-12-22).
    final phone = ScreenSize.of(context) == ScreenSize.phone;
    final icon = phone ? null : this.icon;
    final plus = phone && this.icon == TI.plus;
    final (Color bg, Color fg, Color? border, Color? glow) = switch (kind) {
      BtnKind.primary => (AP.mid, AP.onBlue, null, const Color(0x402563EB)),
      BtnKind.amber => (AP.amber, AP.onAmber, null, const Color(0x59F59E0B)),
      BtnKind.secondary => (AP.surf2, AP.t1, AP.t1, null),
      BtnKind.ghost => (Colors.transparent, AP.link, null, null),
      BtnKind.ghostOnBlue => (Colors.transparent, AP.onBlue, null, null),
      BtnKind.soft => (AP.tint, AP.link2, AP.tint2, null),
      BtnKind.danger => (AP.neg, AP.onBlue, null, null),
      // On the navy welcome screen: a white pill and a dark glass pill.
      BtnKind.glassLight => (Colors.white, const Color(0xFF0B1B4D), null, null),
      BtnKind.glassDark => (const Color(0x66000000), Colors.white, const Color(0x44FFFFFF), null),
    };
    final child = Opacity(
      opacity: enabled || loading ? 1 : .45,
      child: Container(
        height: AP.control,
        padding: EdgeInsets.symmetric(horizontal: block ? 14 : 18),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(14),
          border: border == null ? null : Border.all(color: border),
          boxShadow: glow == null ? null : [BoxShadow(color: glow, blurRadius: 20, offset: const Offset(0, 8))],
        ),
        // A button that is not full width is only as wide as its words.
        child: Center(widthFactor: block ? null : 1, child: loading
            ? SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2, color: fg))
            : Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (leading != null) ...[leading!, const SizedBox(width: 10)],
                  if (icon case final icon?) ...[Icon(icon, size: 19, color: fg), const SizedBox(width: AP.s2)],
                  Flexible(
                    child: Text(
                      label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(color: fg, fontWeight: FontWeight.w600, fontSize: 15),
                    ),
                  ),
                  if (plus) ...[const SizedBox(width: 10), Icon(TI.plus, size: 18, color: fg)],
                ],
              )),
      ),
    );
    return Semantics(
      button: true,
      enabled: enabled,
      label: label,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: enabled ? onPressed : null,
        child: block ? SizedBox(width: double.infinity, child: child) : child,
      ),
    );
  }
}

enum BadgeKind { neutral, pos, neg, warn, info }

class ApBadge extends StatelessWidget {
  const ApBadge(this.text, {super.key, this.kind = BadgeKind.neutral});
  final String text;
  final BadgeKind kind;
  @override
  Widget build(BuildContext context) {
    final (bg, fg) = switch (kind) {
      BadgeKind.neutral => (AP.surf3, AP.t2),
      BadgeKind.pos => (AP.posBg, AP.pos),
      BadgeKind.neg => (AP.negBg, AP.neg),
      BadgeKind.warn => (AP.warnBg, AP.warn),
      BadgeKind.info => (AP.infoBg, AP.info),
    };
    return Container(
      height: 24,
      padding: const EdgeInsets.symmetric(horizontal: 10),
      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(999)),
      // Only as wide as its words, wherever it is placed.
      child: Center(
        widthFactor: 1,
        child: Text(text, style: TextStyle(color: fg, fontSize: 11.5, fontWeight: FontWeight.w600)),
      ),
    );
  }
}

/// Very light panel on the white page.
class ApCard extends StatelessWidget {
  const ApCard({super.key, required this.child, this.padding, this.onTap});
  final Widget child;
  final EdgeInsetsGeometry? padding;
  final VoidCallback? onTap;
  @override
  Widget build(BuildContext context) {
    final box = DecoratedBox(
      decoration: BoxDecoration(color: AP.surf, borderRadius: BorderRadius.circular(SheetScope.of(context) ? 24 : AP.rMoment)),
      child: Material(
        type: MaterialType.transparency,
        borderRadius: BorderRadius.circular(AP.rMoment),
        child: padding == null ? child : Padding(padding: padding!, child: child),
      ),
    );
    return onTap == null ? box : InkWell(borderRadius: BorderRadius.circular(AP.rMoment), onTap: onTap, child: box);
  }
}

/// A white card with a fine edge, for the main figures of a section.
class OutlineCard extends StatelessWidget {
  const OutlineCard({super.key, required this.child, this.padding = EdgeInsets.zero});
  final Widget child;
  final EdgeInsetsGeometry padding;
  @override
  Widget build(BuildContext context) => Container(
    clipBehavior: Clip.antiAlias,
    decoration: BoxDecoration(color: AP.surf2, borderRadius: BorderRadius.circular(20), border: Border.all(color: AP.line)),
    child: Material(type: MaterialType.transparency, child: Padding(padding: padding, child: child)),
  );
}

/// 64px list row: tile icon, title, subtitle, trailing.
class ApRow extends StatelessWidget {
  const ApRow({super.key, required this.title, this.subtitle, this.icon, this.trailing, this.onTap, this.amber = false, this.danger = false});
  final String title;
  final String? subtitle;
  final IconData? icon;
  final Widget? trailing;
  final VoidCallback? onTap;
  final bool amber;

  /// An action that removes something: red icon and words.
  final bool danger;
  @override
  Widget build(BuildContext context) {
    // With large text there is no room beside the title, so what trails it goes underneath.
    // A row that opens something gets a small arrow, as on the board; pop-up menus and red rows do not.
    final trailing = this.trailing ?? (onTap != null && !danger && !SheetScope.of(context) ? Icon(TI.chevronForward, size: 18, color: AP.t3) : null);
    final stacked = trailing != null && trailing is! Icon && (MediaQuery.textScalerOf(context).scale(10) >= 13 || MediaQuery.sizeOf(context).width < 360);
    return InkWell(
      onTap: onTap,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: AP.row),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: AP.s4, vertical: AP.s2),
          child: Row(
            children: [
              if (icon case final icon?) ...[
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(color: danger ? AP.negBg : (amber ? AP.amberSoft : AP.tint), shape: BoxShape.circle),
                  child: Icon(icon, size: 19, color: danger ? AP.neg : (amber ? AP.amberInk : AP.link)),
                ),
                const SizedBox(width: AP.s3),
              ],
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(title, style: TextStyle(color: danger ? AP.neg : null, fontSize: 15, fontWeight: FontWeight.w500)),
                    if (subtitle case final subtitle?) Text(subtitle, style: TextStyle(fontSize: 12.5, color: AP.t3)),
                    if (stacked) trailing,
                  ],
                ),
              ),
              if (!stacked) ?trailing,
            ],
          ),
        ),
      ),
    );
  }
}

class ApSectionTitle extends StatelessWidget {
  const ApSectionTitle(this.title, {super.key, this.action, this.onAction});
  final String title;
  final String? action;
  final VoidCallback? onAction;
  @override
  Widget build(BuildContext context) => Padding(
    // With a link, the row is tall enough to tap and the space around it shrinks to match.
    padding: action == null ? const EdgeInsets.fromLTRB(AP.s1, AP.s5, AP.s1, AP.s2) : const EdgeInsets.fromLTRB(AP.s1, AP.s2, 0, 0),
    child: Row(
      children: [
        Expanded(
          child: Text(
            title,
            style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w600, color: AP.t3, letterSpacing: .2),
          ),
        ),
        if (action != null)
          TextButton(
            onPressed: onAction,
            style: TextButton.styleFrom(
              minimumSize: const Size(48, 48),
              padding: const EdgeInsets.symmetric(horizontal: AP.s2),
              foregroundColor: AP.link2,
              textStyle: const TextStyle(fontFamily: 'Sora', fontFamilyFallback: ['IBMPlexSansArabic'], fontSize: 13, fontWeight: FontWeight.w600),
            ),
            child: Text(action!),
          ),
      ],
    ),
  );
}

/// Labelled text field (visible label above, never placeholder-only).
class ApField extends StatelessWidget {
  const ApField({
    super.key,
    required this.label,
    required this.controller,
    this.hint,
    this.keyboard,
    this.error,
    this.onSubmitted,
    this.autofocus = false,
    this.obscure = false,
  });
  final String label;
  final TextEditingController controller;
  final String? hint;
  final TextInputType? keyboard;
  final String? error;
  final ValueChanged<String>? onSubmitted;
  final bool autofocus;
  /// Hides what is typed (passwords). Never suggested or remembered by the keyboard.
  final bool obscure;
  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(
        label,
        style: TextStyle(fontSize: 12.5, color: AP.t2),
      ),
      const SizedBox(height: 6),
      TextField(
        controller: controller,
        keyboardType: keyboard,
        autofocus: autofocus,
        onSubmitted: onSubmitted,
        obscureText: obscure,
        enableSuggestions: !obscure,
        autocorrect: !obscure,
        decoration: InputDecoration(hintText: hint, errorText: error),
      ),
    ],
  );
}

/// A record as the board draws it: a title, then label and value rows, on one card.
class ApRecord extends StatelessWidget {
  const ApRecord({super.key, required this.title, required this.fields, this.onTap, this.badge});
  final String title;
  final List<(String, Widget)> fields;
  final Widget? badge;
  final VoidCallback? onTap;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 12),
    child: ApCard(
      onTap: onTap,
      padding: const EdgeInsets.fromLTRB(18, 16, 18, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(children: [Expanded(child: Text(title, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w500))), ?badge]),
          const SizedBox(height: 8),
          for (final (label, value) in fields)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 5),
              child: Row(
                children: [
                  Expanded(flex: 2, child: Text(label, style: TextStyle(fontSize: 14, color: AP.t3))),
                  const SizedBox(width: 12),
                  Expanded(flex: 3, child: Align(alignment: AlignmentDirectional.centerEnd, child: DefaultTextStyle.merge(textAlign: TextAlign.end, style: const TextStyle(fontSize: 14.5, fontWeight: FontWeight.w400), child: value))),
                ],
              ),
            ),
        ],
      ),
    ),
  );
}

/// Two figures per row, each on its own soft card.
class ApStats extends StatelessWidget {
  const ApStats(this.items, {super.key});
  final List<(String, Widget)> items;
  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final w = items.length == 1 ? box.maxWidth : (box.maxWidth - 12) / 2;
      return Wrap(
        spacing: 12,
        runSpacing: 12,
        children: [
          for (final (label, value) in items)
            Container(
              width: w,
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
              decoration: BoxDecoration(color: AP.surf, borderRadius: BorderRadius.circular(20)),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(label, style: TextStyle(fontSize: 13.5, color: AP.t3)),
                  const SizedBox(height: 14),
                  FittedBox(fit: BoxFit.scaleDown, alignment: AlignmentDirectional.centerStart, child: DefaultTextStyle.merge(style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w600, letterSpacing: -.5), child: value)),
                ],
              ),
            ),
        ],
      );
    },
  );
}


/// The board puts a field's label above the box, not inside it. This takes the
/// label off an [InputDecoration] and draws it above [build]'s result.
Widget labelAbove(InputDecoration d, Widget Function(InputDecoration) build) {
  final label = d.labelText;
  if (label == null) return build(d);
  final plain = InputDecoration(
    hintText: d.hintText,
    helperText: d.helperText,
    helperMaxLines: d.helperMaxLines,
    errorText: d.errorText,
    errorMaxLines: d.errorMaxLines,
    counterText: d.counterText,
    prefixIcon: d.prefixIcon,
    suffixIcon: d.suffixIcon,
    contentPadding: d.contentPadding,
    isDense: d.isDense,
    prefixText: d.prefixText,
    suffixText: d.suffixText,
  );
  return Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    mainAxisSize: MainAxisSize.min,
    children: [
      Padding(
        padding: const EdgeInsets.only(left: 4, bottom: 6),
        child: ExcludeSemantics(child: Text(label, style: TextStyle(fontSize: 12.5, color: AP.t2))),
      ),
      Semantics(label: label, child: build(plain)),
    ],
  );
}

/// A text box with its label above it, as the board draws forms.
class ApTextField extends StatelessWidget {
  const ApTextField({
    super.key,
    this.controller,
    this.decoration = const InputDecoration(),
    this.onChanged,
    this.keyboardType,
    this.textCapitalization = TextCapitalization.none,
    this.minLines,
    this.maxLines = 1,
    this.maxLength,
    this.enabled,
    this.autofocus = false,
    this.onSubmitted,
    this.textInputAction,
    this.textDirection,
  });
  final TextDirection? textDirection;
  final TextEditingController? controller;
  final InputDecoration decoration;
  final ValueChanged<String>? onChanged;
  final TextInputType? keyboardType;
  final TextCapitalization textCapitalization;
  final int? minLines;
  final int? maxLines;
  final int? maxLength;
  final bool? enabled;
  final bool autofocus;
  final ValueChanged<String>? onSubmitted;
  final TextInputAction? textInputAction;
  @override
  Widget build(BuildContext context) => labelAbove(
    decoration,
    (d) => TextField(
      controller: controller,
      decoration: d,
      onChanged: onChanged,
      keyboardType: keyboardType,
      textCapitalization: textCapitalization,
      minLines: minLines,
      maxLines: maxLines,
      maxLength: maxLength,
      enabled: enabled,
      autofocus: autofocus,
      onSubmitted: onSubmitted,
      textInputAction: textInputAction,
      textDirection: textDirection,
    ),
  );
}

/// A drop-down with its label above it.
class ApDropdown<T> extends StatelessWidget {
  const ApDropdown({super.key, this.initialValue, required this.items, required this.onChanged, this.decoration = const InputDecoration(), this.isExpanded = true, this.icon});
  final T? initialValue;
  final List<DropdownMenuItem<T>> items;
  final ValueChanged<T?>? onChanged;
  final InputDecoration decoration;
  final bool isExpanded;
  final Widget? icon;
  @override
  Widget build(BuildContext context) => labelAbove(
    decoration,
    (d) => DropdownButtonFormField<T>(initialValue: initialValue, isExpanded: isExpanded, icon: icon, decoration: d, items: items, onChanged: onChanged),
  );
}

/// The choices in a pop-up: rows on one white card.
class SheetMenu extends StatelessWidget {
  const SheetMenu(this.rows, {super.key});
  final List<Widget> rows;
  @override
  Widget build(BuildContext context) => Material(
    color: AP.surf,
    borderRadius: BorderRadius.circular(22),
    clipBehavior: Clip.antiAlias,
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [for (final (i, row) in rows.indexed) ...[if (i > 0) const Divider(height: 1, indent: 18, endIndent: 18), row]],
    ),
  );
}

/// The website's navy block for the one figure that matters on a screen.
class ApNavyTotal extends StatelessWidget {
  const ApNavyTotal(this.label, this.value, {super.key});
  final String label;
  final String value;
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
    decoration: BoxDecoration(color: AP.ink, borderRadius: BorderRadius.circular(AP.rMoment)),
    child: SizedBox(
      width: double.infinity,
      child: Wrap(
        alignment: WrapAlignment.spaceBetween,
        crossAxisAlignment: WrapCrossAlignment.center,
        spacing: AP.s3,
        children: [
          Text(label, style: const TextStyle(color: Color(0xFFCBD5E1), fontSize: 13)),
          Text(value, textDirection: TextDirection.ltr, style: const TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.w600, letterSpacing: -.5)),
        ],
      ),
    ),
  );
}

/// The blue headline figure, as on the website.
class ApBlueTotal extends StatelessWidget {
  const ApBlueTotal(this.label, this.value, {super.key});
  final String label;
  final String value;
  @override
  Widget build(BuildContext context) => Container(
    width: double.infinity,
    padding: const EdgeInsets.all(20),
    decoration: BoxDecoration(gradient: const LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [AP.mid, AP.mid2, AP.mid3], stops: [0, .6, 1]), borderRadius: BorderRadius.circular(AP.rMoment)),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(color: Colors.white, fontSize: 13)),
        const SizedBox(height: 4),
        FittedBox(fit: BoxFit.scaleDown, alignment: AlignmentDirectional.centerStart, child: Text(value, textDirection: TextDirection.ltr, style: const TextStyle(color: Colors.white, fontSize: 30, fontWeight: FontWeight.w600, letterSpacing: -1))),
      ],
    ),
  );
}
