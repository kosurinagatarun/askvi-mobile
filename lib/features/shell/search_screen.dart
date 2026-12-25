import 'package:flutter/material.dart';
import '../../design/chrome.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../design/adaptive/page.dart';
import '../../design/icons.dart';
import '../../design/tokens.dart';
import '../../design/widgets.dart';
import '../../l10n/l10n.dart';
import '../company/companies.dart';
import '../company/firm_access.dart';
import '../vi/vi_screen.dart';
import '../workspace/parts.dart';
import 'nav.dart';

/// "Search or ask Vi": finds a page or one of your companies; anything else goes to Vi.
class SearchScreen extends ConsumerStatefulWidget {
  const SearchScreen({super.key});
  @override
  ConsumerState<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends ConsumerState<SearchScreen> {
  final _words = TextEditingController();

  @override
  void dispose() {
    _words.dispose();
    super.dispose();
  }

  void _ask() {
    final text = _words.text.trim();
    if (text.isEmpty) return;
    setState(_words.clear);
    ref.read(viAskProvider.notifier).ask(text);
    context.go('/vi');
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final refer = offersReferrals(ref);
    final firm = firmOf(ref);
    final typed = _words.text.trim();
    final needle = typed.toLowerCase();
    bool matches(String name) => name.toLowerCase().contains(needle);
    final companies = needle.isEmpty
        ? const <Company>[]
        : [for (final c in ref.watch(companiesProvider).value ?? const <Company>[]) if (matches(c.name)) c];
    final pages = [
      for (final area in navAreas) ...[
        if (area.path != '/home' && pathOpen(firm, area.path) && matches(area.label(l))) (area.path, area.label(l), area.icon),
        for (final page in area.pages)
          if (page.path != '/home/search' && pathOpen(firm, page.path) && (refer || page.path != '/more/refer') && matches(page.label(l))) (page.path, page.label(l), page.icon),
      ],
    ];
    return ApPage(
      showSearch: false,
      title: l.navSearch,
      child: ApScroll(
        maxWidth: 720,
        children: [
          ApHero(title: l.navSearch),
          const SizedBox(height: AP.s3),
          TextField(
            controller: _words,
            autofocus: true,
            textInputAction: TextInputAction.search,
            onChanged: (_) => setState(() {}),
            onSubmitted: (_) => _ask(),
            decoration: InputDecoration(hintText: l.searchHint, hintMaxLines: 1, prefixIcon: const Icon(TI.search, size: 18)),
          ),
          if (typed.isNotEmpty) ...[
            const SizedBox(height: AP.s4),
            ApCard(child: ApRow(title: l.searchAsk(typed), icon: TI.star, amber: true, onTap: _ask)),
          ],
          if (companies.isNotEmpty) ...[
            const SizedBox(height: AP.s4),
            ApSectionTitle(l.searchCompanies),
            CardList([
              for (final c in companies)
                ApRow(
                  title: c.name,
                  icon: TI.company,
                  onTap: () {
                    ref.read(selectedCompanyIdProvider.notifier).select(c.id);
                    context.go('/company');
                  },
                ),
            ]),
          ],
          if (pages.isNotEmpty) ...[
            const SizedBox(height: AP.s4),
            ApSectionTitle(l.searchPages),
            CardList([for (final (path, name, icon) in pages) ApRow(title: name, icon: icon, onTap: () => context.go(path))]),
          ],
        ],
      ),
    );
  }
}
