import 'package:flutter/material.dart';
import '../../design/form_frame.dart';
import '../../design/tokens.dart';
import '../../l10n/app_localizations.dart';

/// The invoice templates of the website, in the same order and groups (invoice-sheet.ts there).
const invoiceTemplates = <({String id, String group})>[
  (id: 'boxed', group: 'boxes'),
  (id: 'grid', group: 'boxes'),
  (id: 'project', group: 'boxes'),
  (id: 'statement', group: 'statement'),
  (id: 'corporate', group: 'statement'),
  (id: 'lines', group: 'statement'),
  (id: 'minimal', group: 'simple'),
  (id: 'letter', group: 'simple'),
  (id: 'compact', group: 'simple'),
  (id: 'classic', group: 'colour'),
  (id: 'editorial', group: 'colour'),
  (id: 'sidebar', group: 'colour'),
  (id: 'bold', group: 'colour'),
  (id: 'modern', group: 'colour'),
  (id: 'luxe', group: 'colour'),
  (id: 'services', group: 'trade'),
  (id: 'retail', group: 'trade'),
  (id: 'freight', group: 'trade'),
];

String _groupName(AppLocalizations l, String group) => switch (group) {
  'boxes' => l.tplGroupBoxes,
  'statement' => l.tplGroupStatement,
  'simple' => l.tplGroupSimple,
  'colour' => l.tplGroupColour,
  'trade' => l.tplGroupTrade,
  _ => l.tplGroupAll,
};

String templateName(AppLocalizations l, String id) => switch (id) {
  'boxed' => l.tplBoxed,
  'grid' => l.tplGrid,
  'project' => l.tplProject,
  'statement' => l.tplStatement,
  'corporate' => l.tplCorporate,
  'lines' => l.tplLines,
  'minimal' => l.tplMinimal,
  'letter' => l.tplLetter,
  'compact' => l.tplCompact,
  'classic' => l.tplClassic,
  'editorial' => l.tplEditorial,
  'sidebar' => l.tplSidebar,
  'bold' => l.tplBold,
  'modern' => l.tplModern,
  'luxe' => l.tplLuxe,
  'services' => l.tplServices,
  'retail' => l.tplRetail,
  'freight' => l.tplFreight,
  _ => id,
};

/// A sample invoice on an A4 page in one template and colour. The page is two pictures: the page itself, and its
/// coloured parts as a see-through layer that takes any colour (made by tool/invoice_pages).
class InvoicePage extends StatelessWidget {
  const InvoicePage(this.template, {super.key, required this.colour, this.width});
  final String template;
  final Color colour;

  /// The width it is drawn at when small, so a row of small pages does not hold full-size pictures in memory.
  final double? width;

  @override
  Widget build(BuildContext context) {
    final cache = width == null ? null : (width! * MediaQuery.devicePixelRatioOf(context)).round();
    Widget layer(String name, [Color? tint]) => Image.asset(
      'assets/invoices/$name.webp',
      fit: BoxFit.fill,
      cacheWidth: cache,
      filterQuality: FilterQuality.medium,
      color: tint,
      colorBlendMode: tint == null ? null : BlendMode.srcIn,
      excludeFromSemantics: true,
      gaplessPlayback: true,
    );
    return AspectRatio(
      aspectRatio: 210 / 297,
      child: DecoratedBox(
        decoration: BoxDecoration(color: Colors.white, border: Border.all(color: AP.line3)),
        child: Stack(fit: StackFit.expand, children: [layer(template), layer('$template-colour', colour)]),
      ),
    );
  }
}

/// Groups, a row of small pages, and the chosen one as a real A4 page.
class TemplatePicker extends StatefulWidget {
  const TemplatePicker({super.key, required this.template, required this.colour, this.onPick});
  final String template;
  final Color colour;
  final ValueChanged<String>? onPick;
  @override
  State<TemplatePicker> createState() => _TemplatePickerState();
}

class _TemplatePickerState extends State<TemplatePicker> {
  static const _w = 104.0;
  String _group = 'all';
  // Opens with the chosen template in view.
  late final _row = ScrollController(
    initialScrollOffset: (_w + AP.s3) * invoiceTemplates.indexWhere((t) => t.id == widget.template).clamp(0, invoiceTemplates.length),
  );

  @override
  void dispose() {
    _row.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final shown = [for (final t in invoiceTemplates) if (_group == 'all' || t.group == _group) t];
    final known = invoiceTemplates.any((t) => t.id == widget.template);
    final nameHeight = MediaQuery.textScalerOf(context).scale(13) * 1.5 * 2 + 1;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              for (final g in const ['all', 'boxes', 'statement', 'simple', 'colour', 'trade'])
                Padding(
                  padding: const EdgeInsetsDirectional.only(end: AP.s2),
                  child: PickChip(
                    _groupName(l, g),
                    selected: _group == g,
                    onTap: () {
                      setState(() => _group = g);
                      if (_row.hasClients) _row.jumpTo(0);
                    },
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: AP.s1),
        SizedBox(
          height: (_w - 4) * 297 / 210 + 4 + 6 + nameHeight,
          child: ListView.separated(
            controller: _row,
            scrollDirection: Axis.horizontal,
            itemCount: shown.length,
            separatorBuilder: (_, _) => const SizedBox(width: AP.s3),
            itemBuilder: (_, i) {
              final id = shown[i].id;
              final on = id == widget.template;
              return Semantics(
                button: widget.onPick != null,
                selected: on,
                label: templateName(l, id),
                excludeSemantics: true,
                onTap: widget.onPick == null ? null : () => widget.onPick!(id),
                child: GestureDetector(
                  onTap: widget.onPick == null ? null : () => widget.onPick!(id),
                  child: SizedBox(
                    width: _w,
                    child: Column(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(2),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(4),
                            color: on ? AP.mid : Colors.transparent,
                          ),
                          child: InvoicePage(id, colour: widget.colour, width: _w),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          templateName(l, id),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          textAlign: TextAlign.center,
                          strutStyle: const StrutStyle(fontSize: 13, height: 1.5, forceStrutHeight: true),
                          style: TextStyle(fontSize: 13, fontWeight: on ? FontWeight.w700 : FontWeight.w500, color: AP.t1),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
        ),
        if (known) ...[
          const SizedBox(height: AP.s4),
          Text(l.tplSamplePage(templateName(l, widget.template)), style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w500, color: AP.t2)),
          const SizedBox(height: AP.s2),
          Semantics(
            button: true,
            label: l.tplOpenPage,
            child: GestureDetector(
              onTap: () => Navigator.of(context, rootNavigator: true).push<void>(
                MaterialPageRoute(fullscreenDialog: true, builder: (_) => _FullPage(template: widget.template, colour: widget.colour)),
              ),
              child: InvoicePage(widget.template, colour: widget.colour),
            ),
          ),
        ],
      ],
    );
  }
}

/// The sample page on its own, to zoom into with two fingers.
class _FullPage extends StatelessWidget {
  const _FullPage({required this.template, required this.colour});
  final String template;
  final Color colour;
  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: AP.surf3,
    appBar: AppBar(title: Text(templateName(AppLocalizations.of(context), template))),
    body: SafeArea(
      child: InteractiveViewer(
        maxScale: 5,
        child: Center(
          child: Padding(padding: const EdgeInsets.all(AP.s3), child: InvoicePage(template, colour: colour)),
        ),
      ),
    ),
  );
}
