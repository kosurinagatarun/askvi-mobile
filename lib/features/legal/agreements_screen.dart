import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../design/chrome.dart';
import '../../design/adaptive/page.dart';
import '../../design/icons.dart';
import '../../design/tokens.dart';
import '../../design/widgets.dart';
import '../../l10n/l10n.dart';
import '../auth/auth_repository.dart';
import '../settings/delete_account.dart';
import '../support/in_app_page.dart';
import '../workspace/parts.dart' show CardList;
import '../workspace/workspace.dart';
import 'legal.dart';

/// Unchecked box for each pending agreement. Nothing is recorded until Continue.
/// Account deletion, support and sign out stay reachable without accepting.
class AgreementsScreen extends ConsumerStatefulWidget {
  const AgreementsScreen({super.key});
  @override
  ConsumerState<AgreementsScreen> createState() => _AgreementsScreenState();
}

class _AgreementsScreenState extends ConsumerState<AgreementsScreen> {
  List<PendingAgreement>? _pending;
  final _ticked = <PendingAgreement>{};
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _load());
  }

  Future<void> _load() async {
    final pending = await loadPending(ref.read(workspaceProvider), localeCode(context));
    if (!mounted) return;
    if (pending.isEmpty) return _leave();
    setState(() {
      _pending = pending;
      _ticked.clear();
    });
  }

  void _leave() => context.canPop() ? context.pop() : context.go('/home');

  Future<void> _continue() async {
    final pending = _pending!;
    final locale = localeCode(context);
    setState(() => _busy = true);
    final ok = await attempt(context, () async {
      for (final item in pending) {
        await ref.read(workspaceProvider).post('/legal', item.body(locale));
      }
    });
    if (!mounted) return;
    setState(() => _busy = false);
    if (ok) return _leave();
    // The text may have changed since it was shown.
    await _load();
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final pending = _pending;
    final locale = localeCode(context);
    return PopScope(
      canPop: false,
      child: Scaffold(
        body: SafeArea(
          child: pending == null
              ? const Center(child: CircularProgressIndicator())
              : ApScroll(maxWidth: 640, children: [
                  ApHero(title: l.legalAgreeTitle),
                  Text(l.legalAgreeLede, style: const TextStyle(color: AP.t2, height: 1.5)),
                  for (final item in pending) ...[
                    const SizedBox(height: AP.s4),
                    if (item.organisationName != null) ApSectionTitle(item.organisationName!),
                    ApCard(
                      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                        CheckboxListTile(
                          value: _ticked.contains(item),
                          controlAffinity: ListTileControlAffinity.leading,
                          title: Text(item.wording, style: const TextStyle(fontSize: 14, height: 1.45)),
                          onChanged: _busy ? null : (on) => setState(() => on == true ? _ticked.add(item) : _ticked.remove(item)),
                        ),
                        for (final doc in item.documents)
                          TextButton(
                            onPressed: () => openAskViPage(context, ref, documentUrl('${doc['doc_key']}', locale)),
                            child: Text('${doc['title']} (${doc['version']})'),
                          ),
                      ]),
                    ),
                  ],
                  const SizedBox(height: AP.s4),
                  ApButton(l.continueLabel, loading: _busy, onPressed: _ticked.length == pending.length ? _continue : null),
                  const SizedBox(height: AP.s6),
                  CardList([
                    ApRow(title: l.legalSupport, icon: TI.documents, onTap: () => openAskViPage(context, ref, 'https://askvi.ae/contact')),
                    ApRow(title: l.signOut, icon: TI.signOut, onTap: () => ref.read(authRepositoryProvider).signOut()),
                  ]),
                  const SizedBox(height: AP.s4),
                  const DeleteAccountButton(),
                ]),
        ),
      ),
    );
  }
}
