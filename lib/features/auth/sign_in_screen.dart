import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sign_in_with_apple/sign_in_with_apple.dart' show SignInWithAppleButton;
import 'package:go_router/go_router.dart';
import '../../design/icons.dart';
import '../../design/widgets.dart';
import '../../l10n/l10n.dart';
import '../../design/ring_icon.dart';
import '../workspace/workspace.dart' show toast;
import 'auth_layout.dart';
import 'code_step.dart';
import 'auth_repository.dart';
import 'apple.dart';
import 'google.dart';
import 'welcome_screen.dart' show GoogleMark;

class SignInScreen extends ConsumerStatefulWidget {
  const SignInScreen({super.key, this.email});

  /// Typed on the welcome screen: the code is sent straight away.
  final String? email;
  @override
  ConsumerState<SignInScreen> createState() => _SignInState();
}

class _SignInState extends ConsumerState<SignInScreen> {
  final _email = TextEditingController();
  final _code = TextEditingController();
  bool _codeStep = false, _busy = false, _verified = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    final email = widget.email;
    if (email != null) {
      _email.text = email;
      WidgetsBinding.instance.addPostFrameCallback((_) => _submit());
    }
  }

  @override
  void dispose() {
    _email.dispose();
    _code.dispose();
    super.dispose();
  }

  Future<void> _run(Future<void> Function() f) async {
    if (_busy) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await f();
    } catch (e) {
      if (!mounted) return;
      final text = authErrorText(context.l10n, e);
      setState(() => _error = text);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  // Signing in moves on by itself: the router sends the person to Home or to the two-step code.
  Future<void> _submit() => _run(() async {
        final repo = ref.read(authRepositoryProvider);
        if (!_codeStep) {
          if (!_email.text.contains('@')) throw FormatException(context.l10n.errEmail);
          await repo.sendCode(_email.text.trim());
          if (mounted) setState(() => _codeStep = true);
        } else {
          authHold.value = true; // stay here while "Verified" plays
          try {
            await repo.verifyCode(_email.text.trim(), _code.text.trim());
          } catch (_) {
            authHold.value = false;
            rethrow;
          }
          if (!mounted) {
            authHold.value = false;
            return;
          }
          setState(() => _verified = true);
          await Future<void>.delayed(verifiedPause(context));
          authHold.value = false;
          if (mounted) context.go('/home');
        }
      });

  Future<void> _resend() async {
    if (_busy) return;
    final l = context.l10n;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await ref.read(authRepositoryProvider).sendCode(_email.text.trim());
      _code.clear();
      if (mounted) toast(context, l.newCodeSent);
    } catch (e) {
      if (mounted) setState(() => _error = authErrorText(l, e));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return AuthPage(
      script: _codeStep ? l.handNearlyThere : l.handWelcomeBack,
      title: _codeStep ? l.checkEmail : l.signIn,
      hero: _codeStep ? const ApRingIcon(TI.mail) : null,
      lede: _codeStep ? '${l.codeSentTo(_email.text.trim())} ${l.codeTenMinutes}' : l.emailYouCode,
      onBack: () => _codeStep ? setState(() => _codeStep = false) : (context.canPop() ? context.pop() : context.go('/welcome')),
      children: [
        if (!_codeStep)
          ApField(
              key: const ValueKey('email'),
              label: l.workEmail,
              controller: _email,
              keyboard: TextInputType.emailAddress,
              autofocus: true,
              error: _error,
              onSubmitted: (_) => _submit())
        else
          CodeBoxes(key: const ValueKey('code'), checking: _busy && !_verified, verified: _verified, controller: _code, error: _error, onSubmitted: (_) => _submit()),
      ],
      actions: [
        const SizedBox(height: 20),
        ApButton(_codeStep ? l.verify : l.sendCode, icon: _codeStep ? TI.check : TI.mail, loading: _busy, onPressed: _submit),
        if (_codeStep) ...[
          const SizedBox(height: 6),
          ApButton(l.sendNewCode, kind: BtnKind.ghost, onPressed: _busy ? null : _resend),
        ],
        if (!_codeStep && ref.watch(appleAvailableProvider)) ...[
          const SizedBox(height: 10),
          // Apple's own look, as its guidelines ask.
          SignInWithAppleButton(
              text: l.continueWithApple,
              height: 48,
              onPressed: _busy
                  ? () {}
                  : () => _run(() => ref.read(authRepositoryProvider).signInWithApple(ref.read(appleSheetProvider)))),
        ],
        if (!_codeStep && ref.watch(googleAvailableProvider)) ...[
          const SizedBox(height: 10),
          ApButton(l.continueWithGoogle,
              leading: const GoogleMark(),
              kind: BtnKind.secondary,
              onPressed: _busy
                  ? null
                  : () => _run(() => ref.read(authRepositoryProvider).signInWithGoogle(ref.read(signInBrowserProvider)))),
        ],
      ],
    );
  }
}
