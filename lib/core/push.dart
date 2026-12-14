// The classic phone token is what the server sends to (FCM HTTP v1 `token`),
// so the newer registration calls are not used yet.
// ignore_for_file: deprecated_member_use
import 'prefs.dart';
import 'dart:async';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../l10n/l10n.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../features/auth/auth_repository.dart';
import '../features/company/companies.dart';
import '../features/workspace/workspace.dart';
import 'env.dart';
import 'router.dart';

/// Where a tapped notification leads: the same kinds as the in-app list.
typedef PushTarget = ({String kind, String id});

/// A notification that arrived while the app was open.
typedef PushNote = ({String title, String body, PushTarget? target});

/// AskVi's short sound. Silent where the phone side is missing (tests, iPhone so far).
Future<void> playChime() async {
  try {
    await const MethodChannel('askvi/sound').invokeMethod<void>('chime');
  } catch (_) {}
}

final chimeProvider = Provider<Future<void> Function()>((ref) => playChime);

/// Lets a notification show over whichever screen is open.
final messengerKey = GlobalKey<ScaffoldMessengerState>();

/// Phone notifications, behind a small interface so tests need no Firebase.
abstract class Push {
  /// Asks permission and returns this phone's address, or null when push is
  /// not set up or not allowed.
  Future<String?> start();
  Stream<String> get changed;
  Stream<PushTarget> get opened;
  Stream<PushNote> get arrived;

  /// After sign-out the old address stops working.
  Future<void> stop();
}

class NoPush implements Push {
  @override
  Future<String?> start() async => null;
  @override
  Stream<String> get changed => const Stream.empty();
  @override
  Stream<PushTarget> get opened => const Stream.empty();
  @override
  Stream<PushNote> get arrived => const Stream.empty();
  @override
  Future<void> stop() async {}
}

/// Needs google-services.json (Android) or GoogleService-Info.plist (iPhone) in
/// the build; without them every call quietly does nothing.
class FirebasePush implements Push {
  final _opened = StreamController<PushTarget>.broadcast();
  final _changed = StreamController<String>.broadcast();
  final _arrived = StreamController<PushNote>.broadcast();
  bool? _ready;

  Future<bool> _setUp() async {
    if (_ready != null) return _ready!;
    try {
      await Firebase.initializeApp();
      FirebaseMessaging.onMessageOpenedApp.listen(_tapped);
      FirebaseMessaging.onMessage.listen((message) {
        final shown = message.notification;
        if (shown == null) return;
        _arrived.add((title: shown.title ?? '', body: shown.body ?? '', target: _target(message)));
      });
      // iPhone shows and sounds notifications itself, also while the app is open.
      await FirebaseMessaging.instance.setForegroundNotificationPresentationOptions(alert: true, badge: true, sound: true);
      FirebaseMessaging.instance.onTokenRefresh.listen(_changed.add);
      return _ready = true;
    } catch (_) {
      return _ready = false;
    }
  }

  static PushTarget? _target(RemoteMessage? message) {
    final kind = message?.data['kind'];
    final id = message?.data['id'];
    return kind is String && id is String && id.isNotEmpty ? (kind: kind, id: id) : null;
  }

  void _tapped(RemoteMessage? message) {
    final target = _target(message);
    if (target != null) _opened.add(target);
  }

  @override
  Future<String?> start() async {
    if (!await _setUp()) return null;
    try {
      final messaging = FirebaseMessaging.instance;
      final allowed = await messaging.requestPermission();
      if (allowed.authorizationStatus == AuthorizationStatus.denied) return null;
      // A notification that opened the app from closed.
      _tapped(await messaging.getInitialMessage());
      return await messaging.getToken();
    } catch (_) {
      return null;
    }
  }

  @override
  Stream<String> get changed => _changed.stream;
  @override
  Stream<PushTarget> get opened => _opened.stream;
  @override
  Stream<PushNote> get arrived => _arrived.stream;

  @override
  Future<void> stop() async {
    if (_ready != true) return;
    try {
      await FirebaseMessaging.instance.deleteToken();
    } catch (_) {}
  }
}

final pushProvider = Provider<Push>(
  (ref) => Env.hasApi && (defaultTargetPlatform == TargetPlatform.android || defaultTargetPlatform == TargetPlatform.iOS)
      ? FirebasePush()
      : NoPush(),
);

/// Registers the phone while someone is signed in, and opens what they tap.
class PushGate extends ConsumerStatefulWidget {
  const PushGate({super.key, required this.child});
  final Widget child;
  @override
  ConsumerState<PushGate> createState() => _PushGateState();
}

class _PushGateState extends ConsumerState<PushGate> {
  final _subs = <StreamSubscription<Object>>[];
  bool _on = false;
  late final AppPrefs _prefs;

  void _sync() => _follow(ref.read(signedInProvider) && !_prefs.setup);

  @override
  void initState() {
    super.initState();
    final push = ref.read(pushProvider);
    _subs
      ..add(push.changed.listen(_register))
      ..add(push.opened.listen(_open))
      ..add(push.arrived.listen(_show));
    // Not while the first-run steps are up: they ask for permission themselves.
    _prefs = ref.read(appPrefsProvider)..addListener(_sync);
    ref.listenManual(signedInProvider, (_, _) => _sync(), fireImmediately: true);
  }

  Future<void> _follow(bool signedIn) async {
    if (signedIn == _on) return;
    _on = signedIn;
    final push = ref.read(pushProvider);
    if (!signedIn) return push.stop();
    final token = await push.start();
    if (token != null) await _register(token);
  }

  Future<void> _register(String token) async {
    if (!_on || !mounted) return;
    final platform = defaultTargetPlatform == TargetPlatform.iOS ? 'ios' : 'android';
    // Tried again the next time the app starts.
    try {
      await ref.read(workspaceProvider).post('/push', {'token': token, 'platform': platform});
    } catch (_) {}
  }

  /// While the app is open: sound, a banner, and fresh lists. iPhone draws its own.
  void _show(PushNote note) {
    if (!_on || !mounted) return;
    ref.invalidate(remoteProvider);
    if (defaultTargetPlatform == TargetPlatform.iOS) return;
    ref.read(chimeProvider)();
    final target = note.target;
    messengerKey.currentState
      ?..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          duration: const Duration(seconds: 6),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(note.title, style: const TextStyle(fontWeight: FontWeight.w700)),
              if (note.body.isNotEmpty) Text(note.body),
            ],
          ),
          action: SnackBarAction(
            label: context.l10n.open,
            onPressed: () => _open(target ?? (kind: 'list', id: '')),
          ),
        ),
      );
  }

  void _open(PushTarget target) {
    if (!_on || !mounted) return;
    final router = ref.read(routerProvider);
    switch (target.kind) {
      case 'request':
        router.go('/company/requests/${Uri.encodeComponent(target.id)}');
      case 'ticket':
        router.go('/more/support/${Uri.encodeComponent(target.id)}');
      case 'company':
        ref.read(selectedCompanyIdProvider.notifier).select(target.id);
        router.go('/company');
      case 'inbox':
        // Vi's morning email brief: the id is the company.
        if (target.id.isNotEmpty) ref.read(selectedCompanyIdProvider.notifier).select(target.id);
        router.go('/home/inbox');
      default:
        router.go('/home/notifications');
    }
  }

  @override
  void dispose() {
    _prefs.removeListener(_sync);
    for (final s in _subs) {
      s.cancel();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
