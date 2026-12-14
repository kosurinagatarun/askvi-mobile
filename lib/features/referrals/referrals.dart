import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:share_plus/share_plus.dart';
import '../../core/api_client.dart';
import '../../design/adaptive/page.dart';
import '../../design/adaptive/sheet.dart';
import '../../design/adaptive/states.dart' show describeError;
import '../../design/chrome.dart';
import '../../design/icons.dart';
import '../../design/tokens.dart';
import '../../design/widgets.dart';
import '../../l10n/l10n.dart';
import '../books/forms.dart' show FormError;
import '../books/money.dart' show Money;
import '../workspace/parts.dart';
import '../workspace/workspace.dart';

const referralsPath = '/referrals';
const referralTermsUrl = 'https://askvi.ae/referral';

/// Hands words to the phone's share sheet.
final textSharerProvider = Provider<Future<void> Function(String text)>(
  (ref) => (text) => SharePlus.instance.share(ShareParams(text: text)),
);

/// Which app this is, as the server records where a sign-up came from.
String get referralPlatform => defaultTargetPlatform == TargetPlatform.iOS ? 'ios' : 'android';

/// Amounts on this screen arrive as dirhams; [Money] shows whole fils.
int _fils(Object? aed) => aed is num ? (aed * 100).round() : 0;

/// Refer and earn: join, then share a link and code and see who signed up and paid.
class ReferralScreen extends ConsumerWidget {
  const ReferralScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    return ApPage(
      title: l.navRefer,
      child: Remote(
        referralsPath,
        builder: (data, refresh) => ApScroll(
          maxWidth: 640,
          onRefresh: refresh,
          children: [
            ApHero(script: l.handRefer, title: l.navRefer, sub: data['joined'] == true ? null : l.referJoinSub),
            const SizedBox(height: AP.s3),
            if (data['joined'] == true) ..._dashboard(context, ref, data) else ...[
              _Rule('${data['rule'] ?? ''}'),
              const SizedBox(height: AP.s4),
              const _JoinForm(),
            ],
            if (data['referredBy'] is String) ...[
              const SizedBox(height: AP.s4),
              Text(l.referredBy('${data['referredBy']}'), style: const TextStyle(color: AP.t2, fontSize: 13.5)),
            ],
            if (data['canEnterCode'] == true) ...[
              ApSectionTitle(l.haveCodeTitle),
              const ApCard(padding: EdgeInsets.all(AP.s4), child: ReferralCodeBox()),
            ],
          ],
        ),
      ),
    );
  }

  List<Widget> _dashboard(BuildContext context, WidgetRef ref, Json data) {
    final l = context.l10n;
    final referrer = (data['referrer'] as Map?)?.cast<String, dynamic>() ?? const {};
    final counts = (data['counts'] as Map?) ?? const {};
    final rewards = (data['rewardsAed'] as Map?) ?? const {};
    final earned = [rewards['pending'], rewards['approved'], rewards['paid']].fold<num>(0, (s, v) => s + (v is num ? v : 0));
    final people = rowsOf(data['people']);
    final invites = counts['invites'] is num ? (counts['invites'] as num).toInt() : 0;
    String n(Object? v) => '${v is num ? v.toInt() : 0}';
    return [
      if (referrer['status'] != null && referrer['status'] != 'active') ...[
        ApCard(
          padding: const EdgeInsets.all(AP.s4),
          child: Text(l.referPaused, style: const TextStyle(color: AP.warn, fontSize: 14, height: 1.45)),
        ),
        const SizedBox(height: AP.s3),
      ],
      _LinkCard(link: '${referrer['link'] ?? ''}', code: '${referrer['code'] ?? ''}', shareText: '${referrer['shareText'] ?? referrer['link'] ?? ''}'),
      const SizedBox(height: AP.s4),
      ApStats([
        (l.referVisits, Text(n(counts['visits']))),
        (l.referSignedUp, Text(n(counts['signedUp']))),
        (l.referPaying, Text(n(counts['paying']))),
        (l.referRewards, Money(_fils(earned), size: 24, weight: FontWeight.w300)),
      ]),
      const SizedBox(height: AP.s2),
      Text(
        l.referRewardsLine(_aed(rewards['pending']), _aed(rewards['approved']), _aed(rewards['paid'])),
        style: const TextStyle(color: AP.t3, fontSize: 12.5),
      ),
      ApSectionTitle(l.referPeople),
      if (people.isEmpty)
        ApCard(
          padding: const EdgeInsets.all(AP.s4),
          child: Text(l.referNoPeople, style: const TextStyle(color: AP.t2, fontSize: 14)),
        )
      else
        for (final p in people) _Person(p),
      if (invites > 0) Padding(
        padding: const EdgeInsets.only(top: AP.s1),
        child: Text(l.referInvites(invites), style: const TextStyle(color: AP.t3, fontSize: 12.5)),
      ),
      ApSectionTitle(l.referRule),
      _Rule('${data['rule'] ?? ''}'),
    ];
  }

  static String _aed(Object? v) => (v is num ? v : 0).toStringAsFixed(2);
}

class _Rule extends ConsumerWidget {
  const _Rule(this.text);
  final String text;
  @override
  Widget build(BuildContext context, WidgetRef ref) => ApCard(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(AP.s4, AP.s4, AP.s4, AP.s1),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Icon(TI.gift, color: AP.amberInk, size: 22),
              const SizedBox(width: AP.s3),
              Expanded(child: Text(text, style: const TextStyle(fontSize: 14.5, height: 1.45))),
            ],
          ),
        ),
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: Padding(
            padding: const EdgeInsetsDirectional.only(start: AP.s2, bottom: AP.s1),
            child: TextButton(
              onPressed: () async {
                final l = context.l10n;
                if (!await ref.read(linkOpenerProvider)(Uri.parse(referralTermsUrl)) && context.mounted) toast(context, l.cannotOpen);
              },
              child: Text(context.l10n.referReadTerms),
            ),
          ),
        ),
      ],
    ),
  );
}

class _LinkCard extends ConsumerWidget {
  const _LinkCard({required this.link, required this.code, required this.shareText});
  final String link, code, shareText;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    Future<void> copy(String text) async {
      await Clipboard.setData(ClipboardData(text: text));
      if (context.mounted) toast(context, l.copiedLabel);
    }

    Widget line(String label, String value, {bool big = false}) => Padding(
      padding: const EdgeInsets.symmetric(vertical: AP.s1),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: const TextStyle(color: AP.t3, fontSize: 12.5)),
                const SizedBox(height: 2),
                SelectableText(
                  value,
                  textDirection: TextDirection.ltr,
                  style: TextStyle(fontSize: big ? 22 : 15, fontWeight: big ? FontWeight.w600 : FontWeight.w500, letterSpacing: big ? 1.5 : 0),
                ),
              ],
            ),
          ),
          IconButton(tooltip: '${l.copyLabel} $label', onPressed: () => copy(value), icon: const Icon(TI.copy, color: AP.mid)),
        ],
      ),
    );

    return ApCard(
      padding: const EdgeInsets.all(AP.s4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          line(l.referYourLink, link),
          const Divider(height: AP.s4, color: AP.line2),
          line(l.referYourCode, code, big: true),
          const SizedBox(height: AP.s3),
          Row(
            children: [
              Expanded(child: ApButton(l.copyLabel, icon: TI.copy, kind: BtnKind.secondary, onPressed: () => copy(link))),
              const SizedBox(width: AP.s2),
              Expanded(child: ApButton(l.shareLabel, icon: TI.share, onPressed: () => ref.read(textSharerProvider)(shareText))),
            ],
          ),
        ],
      ),
    );
  }
}

class _Person extends StatelessWidget {
  const _Person(this.p);
  final Json p;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final how = switch (p['channel']) {
      'invite' => l.referViaInvite,
      'code' => l.referViaCode,
      'manual' => l.referViaManual,
      _ => l.referViaLink,
    };
    final where = switch (p['platform']) {
      'android' => l.referOnAndroid,
      'ios' => l.referOnIos,
      _ => l.referOnWeb,
    };
    final badge = switch (p['status']) {
      'paid' => ApBadge(l.referStatusPaid, kind: BadgeKind.pos),
      'rejected' => ApBadge(l.referStatusRejected, kind: BadgeKind.neg),
      _ => ApBadge(l.referStatusSignedUp, kind: BadgeKind.info),
    };
    final rewardStatus = switch (p['rewardStatus']) {
      'pending' => l.rewardPending,
      'approved' => l.rewardApproved,
      'paid' => l.rewardPaid,
      'mixed' => l.rewardMixed,
      _ => null,
    };
    final reward = (p['rewardTotal'] as num?) ?? 0;
    final name = '${p['name'] ?? ''}'.trim();
    return ApRecord(
      title: name.isEmpty ? '${p['email'] ?? ''}' : name,
      badge: badge,
      fields: [
        if (name.isNotEmpty && p['email'] != null) (l.emailLabel, Text('${p['email']}', textDirection: TextDirection.ltr)),
        (l.referHow, Text(joined([how, where]))),
        (l.referSignedUpOn, Text(dayText(context, p['signedUpAt']))),
        if (p['firstPaidAt'] != null) (l.referFirstPaid, Text(dayText(context, p['firstPaidAt']))),
        if (((p['paidTotal'] as num?) ?? 0) > 0) (l.referTheyPaid, Money(_fils(p['paidTotal']))),
        if (reward > 0)
          (
            l.referYourReward,
            Wrap(
              alignment: WrapAlignment.end,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: AP.s2,
              children: [Money(_fils(reward), bold: true), if (rewardStatus != null) Text(rewardStatus, style: const TextStyle(color: AP.t3, fontSize: 12.5))],
            ),
          ),
      ],
    );
  }
}

class _JoinForm extends ConsumerStatefulWidget {
  const _JoinForm();
  @override
  ConsumerState<_JoinForm> createState() => _JoinFormState();
}

class _JoinFormState extends ConsumerState<_JoinForm> {
  final _name = TextEditingController();
  final _phone = TextEditingController();
  bool _agreed = false, _busy = false, _filled = false;
  String? _error;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_filled) return;
    _filled = true;
    // Start from the profile's name and number; either can be changed here.
    ref.read(workspaceProvider).get('/profile').then((p) {
      if (!mounted) return;
      if (_name.text.isEmpty && p['name'] is String) _name.text = p['name'] as String;
      if (_phone.text.isEmpty && p['phone'] is String) _phone.text = p['phone'] as String;
    }, onError: (_) {});
  }

  @override
  void dispose() {
    _name.dispose();
    _phone.dispose();
    super.dispose();
  }

  Future<void> _join() async {
    if (_busy) return;
    final l = context.l10n;
    final name = _name.text.trim().replaceAll(RegExp(r'\s+'), ' ');
    final phone = _phone.text.trim();
    if (name.length < 2) return setState(() => _error = l.errName);
    if (phone.isNotEmpty && !RegExp(r'^[+0-9 ()-]{6,30}$').hasMatch(phone)) return setState(() => _error = l.errMobile);
    if (!_agreed) return setState(() => _error = l.referMustAgree);
    setState(() {
      _busy = true;
      _error = null;
    });
    final done = await attempt(context, () => ref.read(workspaceProvider).post('$referralsPath/join', {'name': name, if (phone.isNotEmpty) 'phone': phone}));
    if (!mounted) return;
    setState(() => _busy = false);
    if (done) {
      toast(context, l.referJoined);
      ref.invalidate(remoteProvider(referralsPath));
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ApCard(
          padding: const EdgeInsets.all(AP.s4),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              ApTextField(controller: _name, maxLength: 80, decoration: InputDecoration(labelText: l.fullName, counterText: '')),
              const SizedBox(height: AP.s3),
              ApTextField(controller: _phone, maxLength: 30, keyboardType: TextInputType.phone, decoration: InputDecoration(labelText: l.referPhoneOptional, counterText: '')),
              const SizedBox(height: AP.s2),
              CheckboxListTile(
                value: _agreed,
                contentPadding: EdgeInsets.zero,
                controlAffinity: ListTileControlAffinity.leading,
                title: Text(l.referAgree, style: const TextStyle(fontSize: 14.5)),
                onChanged: (v) => setState(() => _agreed = v ?? false),
              ),
            ],
          ),
        ),
        if (_error != null) ...[const SizedBox(height: AP.s3), FormError(_error!)],
        const SizedBox(height: AP.s4),
        ApButton(l.referJoin, icon: TI.gift, loading: _busy, onPressed: _join),
      ],
    );
  }
}

/// Enter the code of the person who told you about AskVi.
class ReferralCodeBox extends ConsumerStatefulWidget {
  const ReferralCodeBox({super.key, this.onLinked});

  /// Called once the account is linked.
  final VoidCallback? onLinked;
  @override
  ConsumerState<ReferralCodeBox> createState() => _ReferralCodeBoxState();
}

class _ReferralCodeBoxState extends ConsumerState<ReferralCodeBox> {
  final _code = TextEditingController();
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    _code.dispose();
    super.dispose();
  }

  Future<void> _apply() async {
    if (_busy) return;
    final l = context.l10n;
    final code = _code.text.trim().toUpperCase().replaceAll(RegExp(r'[\s-]'), '');
    if (code.isEmpty) return setState(() => _error = l.referCodeEmpty);
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final answer = await ref.read(workspaceProvider).post('$referralsPath/claim', {'code': code, 'platform': referralPlatform});
      if (!mounted) return;
      final message = answer['message'] is String ? answer['message'] as String : null;
      if (answer['ok'] == true) {
        toast(context, message ?? l.referAutoLinked);
        ref.invalidate(remoteProvider(referralsPath));
        widget.onLinked?.call();
      } else {
        setState(() => _error = message ?? describeError(l, const ApiException(ApiError.rejected)).$1);
      }
    } catch (e) {
      if (mounted) setState(() => _error = e is ApiException && (e.code?.contains(' ') ?? false) ? e.code : describeError(l, e).$1);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(l.haveCodeBody, style: const TextStyle(color: AP.t2, fontSize: 13.5, height: 1.45)),
        const SizedBox(height: AP.s3),
        ApTextField(
          controller: _code,
          maxLength: 20,
          textCapitalization: TextCapitalization.characters,
          decoration: InputDecoration(labelText: l.referCodeLabel, counterText: ''),
          onSubmitted: (_) => _apply(),
        ),
        if (_error != null) ...[const SizedBox(height: AP.s2), FormError(_error!)],
        const SizedBox(height: AP.s3),
        ApButton(l.applyCode, kind: BtnKind.secondary, loading: _busy, onPressed: _apply),
      ],
    );
  }
}

/// The code box on its own, for right after signing up.
Future<void> showReferralCodeSheet(BuildContext context) => showApSheet<void>(
  context,
  title: context.l10n.haveCodeTitle,
  builder: (sheet) => Padding(
    padding: const EdgeInsets.only(bottom: AP.s4),
    child: ReferralCodeBox(onLinked: () => Navigator.of(sheet).maybePop()),
  ),
);

