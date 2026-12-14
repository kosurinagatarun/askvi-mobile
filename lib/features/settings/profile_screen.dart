import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../design/adaptive/page.dart';
import '../../design/chrome.dart';
import '../../design/icons.dart';
import '../../design/tokens.dart';
import '../../design/widgets.dart';
import '../../l10n/l10n.dart';
import '../books/forms.dart' show FormError;
import '../workspace/workspace.dart';

/// Your own name and mobile number. The email is how you sign in, so it is shown only.
class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    return ApPage(
      title: l.navProfile,
      child: Remote(
        '/profile',
        builder: (data, refresh) => _Form(data),
      ),
    );
  }
}

class _Form extends ConsumerStatefulWidget {
  const _Form(this.profile);
  final Json profile;
  @override
  ConsumerState<_Form> createState() => _FormState();
}

class _FormState extends ConsumerState<_Form> {
  late final _name = TextEditingController(text: '${widget.profile['name'] ?? ''}');
  late final _phone = TextEditingController(text: '${widget.profile['phone'] ?? ''}');
  String? _error;
  bool _busy = false;

  @override
  void dispose() {
    _name.dispose();
    _phone.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_busy) return;
    final l = context.l10n;
    final phone = _phone.text.trim();
    if (_name.text.trim().isEmpty) return setState(() => _error = l.errName);
    if (phone.isNotEmpty && phone.replaceAll(RegExp(r'\D'), '').length < 6) return setState(() => _error = l.errMobile);
    setState(() {
      _busy = true;
      _error = null;
    });
    final saved = await attempt(context, () => ref.read(workspaceProvider).post('/profile', {'name': _name.text.trim(), 'phone': phone}));
    if (!mounted) return;
    setState(() => _busy = false);
    if (saved) toast(context, l.profileSaved);
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return ApScroll(
      maxWidth: 640,
      children: [
        ApHero(title: l.navProfile, sub: '${widget.profile['email'] ?? ''}'),
        const SizedBox(height: AP.s4),
        ApCard(
          padding: const EdgeInsets.all(AP.s4),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              ApTextField(controller: _name, maxLength: 120, decoration: InputDecoration(labelText: l.fullName, counterText: '')),
              const SizedBox(height: AP.s3),
              ApTextField(controller: _phone, maxLength: 30, keyboardType: TextInputType.phone, decoration: InputDecoration(labelText: l.mobileNumber, counterText: '')),
            ],
          ),
        ),
        if (_error != null) ...[const SizedBox(height: AP.s3), FormError(_error!)],
        const SizedBox(height: AP.s4),
        ApButton(l.save, icon: TI.check, loading: _busy, onPressed: _save),
      ],
    );
  }
}

/// Which notices may ring this person's phone. Everything still shows in the app.
class NoticeSettingsScreen extends ConsumerStatefulWidget {
  const NoticeSettingsScreen({super.key});
  @override
  ConsumerState<NoticeSettingsScreen> createState() => _NoticeSettingsState();
}

class _NoticeSettingsState extends ConsumerState<NoticeSettingsScreen> {
  /// What was last switched, shown before the server answers.
  final _changed = <String, bool>{};

  Future<void> _set(Json saved, String key, bool value) async {
    final before = _changed[key] ?? saved[key] != false;
    setState(() => _changed[key] = value);
    final body = <String, dynamic>{for (final k in ['requests', 'tickets', 'dates']) k: _changed[k] ?? saved[k] != false};
    final done = await attempt(context, () => ref.read(workspaceProvider).post('/notification-settings', body));
    if (!done && mounted) setState(() => _changed[key] = before);
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return ApPage(
      title: l.navNotifications,
      child: Remote(
        '/notification-settings',
        builder: (data, refresh) => ApScroll(
          maxWidth: 640,
          children: [
            ApHero(title: l.navNotifications, sub: l.noticeSettingsSub),
            const SizedBox(height: AP.s4),
            ApCard(
              child: Column(
                children: [
                  for (final (key, title, note) in [
                    ('dates', l.noticeDates, l.noticeDatesNote),
                    ('requests', l.noticeRequests, l.noticeRequestsNote),
                    ('tickets', l.noticeTickets, l.noticeTicketsNote),
                  ])
                    SwitchListTile(
                      title: Text(title, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600)),
                      subtitle: Text(note, style: const TextStyle(fontSize: 12.5, color: AP.t2)),
                      value: _changed[key] ?? data[key] != false,
                      onChanged: (v) => _set(data, key, v),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
