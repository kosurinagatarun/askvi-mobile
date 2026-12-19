import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../design/chrome.dart';
import '../../core/prefs.dart';
import '../../design/adaptive/page.dart';
import '../../design/icons.dart';
import '../../design/tokens.dart';
import '../../design/widgets.dart';
import '../../l10n/l10n.dart';
import '../support/in_app_page.dart';
import '../workspace/parts.dart' show CardList;
import '../workspace/workspace.dart';
import 'ai_consent.dart';
import 'legal.dart';

const _documents = ['terms', 'privacy', 'security', 'dpa', 'service_terms'];

/// Settings: the documents, what has been accepted, and the AI permission.
class LegalScreen extends ConsumerStatefulWidget {
  const LegalScreen({super.key});
  @override
  ConsumerState<LegalScreen> createState() => _LegalScreenState();
}

class _LegalScreenState extends ConsumerState<LegalScreen> {
  String? _user;

  @override
  void initState() {
    super.initState();
    aiUserKey(ref).then((key) {
      if (mounted) setState(() => _user = key);
    });
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final locale = localeCode(context);
    final prefs = ref.watch(appPrefsProvider);
    final history = rowsOf(ref.watch(remoteProvider('/legal?lang=$locale')).value?['history']);
    String name(Object? key) => switch (key) {
          'terms' => l.termsOfUse,
          'privacy' => l.privacyPolicy,
          'security' => l.legalSecurity,
          'dpa' => l.legalDpa,
          'service_terms' => l.legalServiceTerms,
          _ => '$key',
        };
    return ApPage(
      title: l.legalTitle,
      child: ApScroll(maxWidth: 640, children: [
        ApHero(title: l.legalTitle),
        const SizedBox(height: AP.s3),
        CardList([
          for (final key in _documents)
            ApRow(title: name(key), icon: TI.documents, onTap: () => openAskViPage(context, ref, documentUrl(key, locale))),
        ]),
        const SizedBox(height: AP.s4),
        if (_user != null)
          ApCard(
            child: ListenableBuilder(
              listenable: prefs,
              builder: (context, _) => SwitchListTile(
                title: Text(l.aiSharing, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600)),
                subtitle: Text(l.aiConsentBody, style: const TextStyle(fontSize: 12.5, color: AP.t2)),
                value: prefs.aiAllowed.contains(_user),
                onChanged: (on) => on ? prefs.allowAi(_user!) : prefs.withdrawAi(_user!),
              ),
            ),
          ),
        const SizedBox(height: AP.s4),
        ApSectionTitle(l.legalHistory),
        if (history.isEmpty)
          Text(l.legalNoHistory, style: const TextStyle(color: AP.t2))
        else
          CardList([
            for (final row in history)
              ApRow(
                title: name(row['doc_key']),
                subtitle: '${row['doc_version']} · ${'${row['accepted_at']}'.split('T').first}',
                icon: TI.check,
              ),
          ]),
      ]),
    );
  }
}
