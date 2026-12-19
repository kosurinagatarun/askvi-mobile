import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/api_client.dart';
import '../../design/adaptive/page.dart';
import '../../design/adaptive/states.dart';
import '../../design/icons.dart';
import '../../design/tokens.dart';
import '../../design/widgets.dart';
import '../../l10n/l10n.dart';
import '../workspace/parts.dart' show CardList;
import '../workspace/workspace.dart';
import 'help_data.dart';

String _lang(BuildContext context) => Localizations.localeOf(context).languageCode == 'ar' ? 'ar' : 'en';

/// Opens the Ask Vi tab with [question] already typed in the message box.
void askViAbout(BuildContext context, WidgetRef ref, String question) {
  ref.read(viPrefillProvider.notifier).set(question);
  context.go('/vi');
}

class HelpHomeScreen extends ConsumerStatefulWidget {
  const HelpHomeScreen({super.key});
  @override
  ConsumerState<HelpHomeScreen> createState() => _HelpHomeScreenState();
}

class _HelpHomeScreenState extends ConsumerState<HelpHomeScreen> {
  final _search = TextEditingController();
  Timer? _wait;
  String _query = '';

  @override
  void dispose() {
    _wait?.cancel();
    _search.dispose();
    super.dispose();
  }

  void _typed(String text) {
    _wait?.cancel();
    _wait = Timer(const Duration(milliseconds: 350), () {
      final next = text.trim();
      if (mounted && next != _query) setState(() => _query = next.length < 2 ? '' : next);
    });
  }

  void _topic(String title) {
    _search.text = title;
    _search.selection = TextSelection.collapsed(offset: title.length);
    setState(() => _query = title);
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final lang = _lang(context);
    final key = '$_query|$lang';
    final value = ref.watch(helpListProvider(key));
    return ApPage(
      title: l.navHelp,
      child: ApScroll(
        maxWidth: 640,
        onRefresh: () => ref.refresh(helpListProvider(key).future),
        children: [
          ApTextField(
            controller: _search,
            onChanged: _typed,
            textInputAction: TextInputAction.search,
            decoration: InputDecoration(
              hintText: l.helpSearchHint,
              prefixIcon: const Icon(TI.search, size: 20),
              suffixIcon: _search.text.isEmpty
                  ? null
                  : IconButton(
                      icon: const Icon(TI.close, size: 18),
                      onPressed: () => setState(() {
                        _search.clear();
                        _query = '';
                      }),
                    ),
            ),
          ),
          const SizedBox(height: AP.s3),
          _body(context, l, value, key),
        ],
      ),
    );
  }

  Widget _body(BuildContext context, AppLocalizations l, AsyncValue<Json> value, String key) {
    if (value.isLoading && !value.hasValue) {
      return const Padding(padding: EdgeInsets.symmetric(vertical: AP.s8), child: ApLoading());
    }
    if (value.hasError && !value.hasValue) {
      final (title, body, icon) = describeError(l, value.error!);
      return ApMessage(title: title, body: body, icon: icon, action: l.retry, onAction: () => ref.invalidate(helpListProvider(key)));
    }
    final data = value.requireValue;
    final stale = HelpRepository.wasStale('l:${HelpRepository.listKey(_query, _lang(context))}');
    final results = rowsOf(data['results']);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (stale) Padding(padding: const EdgeInsets.only(bottom: AP.s3), child: Text(l.helpOfflineShowing, style: const TextStyle(color: AP.t2, fontSize: 13))),
        if (_query.isNotEmpty) ...[
          if (results.isEmpty)
            Padding(
              padding: const EdgeInsets.only(top: AP.s4),
              child: Column(
                children: [
                  ApMessage(title: l.helpNoResults, body: l.helpNoResultsBody, icon: TI.search),
                  ApButton(l.helpAskViAbout, icon: TI.star, kind: BtnKind.secondary, onPressed: () => askViAbout(context, ref, _query)),
                ],
              ),
            )
          else ...[
            ApSectionTitle(l.helpResults),
            CardList([for (final r in results) _articleRow(context, r)]),
            const SizedBox(height: AP.s3),
            ApButton(l.helpAskViAbout, icon: TI.star, kind: BtnKind.secondary, onPressed: () => askViAbout(context, ref, _query)),
          ],
        ] else ...[
          if (rowsOf(data['popular']).isNotEmpty) ...[
            ApSectionTitle(l.helpPopular),
            CardList([for (final r in rowsOf(data['popular'])) _articleRow(context, r)]),
          ],
          if (rowsOf(data['categories']).isNotEmpty) ...[
            ApSectionTitle(l.helpTopics),
            CardList([
              for (final c in rowsOf(data['categories']))
                if ((c['count'] as num? ?? 0) > 0)
                  ApRow(
                    title: _lang(context) == 'ar' && '${c['ar'] ?? ''}'.isNotEmpty ? '${c['ar']}' : '${c['title']}',
                    subtitle: l.helpArticleCount((c['count'] as num).toInt()),
                    icon: TI.help,
                    onTap: () => _topic('${c['title']}'),
                  ),
            ]),
          ],
          const SizedBox(height: AP.s4),
          ApButton(l.helpAskViAbout, icon: TI.star, kind: BtnKind.secondary, onPressed: () => context.go('/vi')),
          const SizedBox(height: AP.s2),
          ApButton(l.helpStillStuck, icon: TI.tickets, kind: BtnKind.ghost, onPressed: () => context.go('/more/support/new')),
        ],
      ],
    );
  }

  Widget _articleRow(BuildContext context, Json r) => ApRow(
    title: '${r['title']}',
    subtitle: r['summary'] == null ? null : '${r['summary']}',
    icon: TI.documents,
    onTap: () => context.go('/more/help/${Uri.encodeComponent('${r['id']}')}'),
  );
}

class HelpArticleScreen extends ConsumerWidget {
  const HelpArticleScreen(this.id, {super.key});
  final String id;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final lang = _lang(context);
    final key = '$id|$lang';
    final value = ref.watch(helpArticleProvider(key));
    return ApPage(
      title: l.navHelp,
      child: value.when(
        loading: () => const ApLoading(),
        error: (error, _) {
          if (error is ApiException && error.error == ApiError.notFound) {
            return ApMessage(title: l.helpArticleMissing, body: l.helpArticleMissingBody, icon: TI.help, action: l.navHelp, onAction: () => context.go('/more/help'));
          }
          final (title, body, icon) = describeError(l, error);
          return ApMessage(title: title, body: body, icon: icon, action: l.retry, onAction: () => ref.invalidate(helpArticleProvider(key)));
        },
        data: (a) => _article(context, ref, l, a, HelpRepository.wasStale('a:$key')),
      ),
    );
  }

  Widget _article(BuildContext context, WidgetRef ref, AppLocalizations l, Json a, bool stale) {
    final steps = rowsOf(a['steps']);
    final tips = (a['tips'] as List? ?? const []).map((t) => '$t').toList();
    final related = rowsOf(a['related']);
    return ApScroll(
      maxWidth: 640,
      onRefresh: () => ref.refresh(helpArticleProvider('$id|${_lang(context)}').future),
      children: [
        if (stale) Padding(padding: const EdgeInsets.only(bottom: AP.s3), child: Text(l.helpOfflineShowing, style: const TextStyle(color: AP.t2, fontSize: 13))),
        Text('${a['title']}', style: const TextStyle(fontSize: 26, fontWeight: FontWeight.w600, letterSpacing: -.4, height: 1.2)),
        const SizedBox(height: AP.s2),
        Text('${a['summary'] ?? ''}', style: const TextStyle(color: AP.t2, height: 1.5, fontSize: 15)),
        if (steps.isNotEmpty) ...[
          ApSectionTitle(l.helpStepsTitle),
          for (final (i, s) in steps.indexed) ...[
            ApCard(
              padding: const EdgeInsets.all(AP.s4),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        width: 28,
                        height: 28,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(color: AP.tint, borderRadius: BorderRadius.circular(10)),
                        child: Text('${i + 1}', style: const TextStyle(fontWeight: FontWeight.w700, color: AP.mid)),
                      ),
                      const SizedBox(width: AP.s3),
                      Expanded(child: Text('${s['text']}', style: const TextStyle(height: 1.5))),
                    ],
                  ),
                  if (s['appPath'] is String && '${s['appPath']}'.startsWith('/')) ...[
                    const SizedBox(height: AP.s3),
                    ApButton(l.helpOpenScreen, icon: TI.externalLink, kind: BtnKind.secondary, onPressed: () => context.go('${s['appPath']}')),
                  ],
                ],
              ),
            ),
            const SizedBox(height: AP.s2),
          ],
        ],
        if (tips.isNotEmpty) ...[
          ApSectionTitle(l.helpTipsTitle),
          ApCard(
            padding: const EdgeInsets.all(AP.s4),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [for (final t in tips) Padding(padding: const EdgeInsets.symmetric(vertical: 3), child: Text(t, style: const TextStyle(color: AP.t2, height: 1.5)))],
            ),
          ),
        ],
        if (related.isNotEmpty) ...[
          ApSectionTitle(l.helpRelatedTitle),
          CardList([
            for (final r in related)
              ApRow(title: '${r['title']}', icon: TI.documents, onTap: () => context.go('/more/help/${Uri.encodeComponent('${r['id']}')}')),
          ]),
        ],
        const SizedBox(height: AP.s4),
        ApButton(l.helpAskViAbout, icon: TI.star, onPressed: () => askViAbout(context, ref, '${a['title']}')),
        const SizedBox(height: AP.s2),
        ApButton(l.helpStillStuck, icon: TI.tickets, kind: BtnKind.secondary, onPressed: () => context.go('/more/support/new')),
      ],
    );
  }
}
