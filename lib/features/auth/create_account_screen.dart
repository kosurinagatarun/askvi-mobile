import 'package:flutter/material.dart';
import '../../core/prefs.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../design/icons.dart';
import '../../design/tokens.dart';
import '../../design/widgets.dart';
import '../../l10n/l10n.dart';
import '../../design/ring_icon.dart';
import '../workspace/workspace.dart' show toast;
import 'auth_layout.dart';
import 'code_step.dart';
import 'auth_repository.dart';

/// Name, work email and mobile number, then the same emailed code as signing in.
/// The account exists once the code is right; the name and number go with it.
class CreateAccountScreen extends ConsumerStatefulWidget {
  const CreateAccountScreen({super.key});
  @override
  ConsumerState<CreateAccountScreen> createState() => _CreateAccountState();
}

class _CreateAccountState extends ConsumerState<CreateAccountScreen> {
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _mobile = TextEditingController();
  final _code = TextEditingController();
  bool _codeStep = false, _busy = false, _verified = false;
  String? _error, _nameError, _emailError, _mobileError;

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _mobile.dispose();
    _code.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_busy) return;
    final l = context.l10n;
    if (!_codeStep) {
      final nameOk = _name.text.trim().length >= 2;
      final emailOk = RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$').hasMatch(_email.text.trim());
      final mobileOk = _mobile.text.replaceAll(RegExp(r'\D'), '').length >= 6;
      setState(() {
        _nameError = nameOk ? null : l.errName;
        _emailError = emailOk ? null : l.errEmail;
        _mobileError = mobileOk ? null : l.errMobile;
      });
      if (!nameOk || !emailOk || !mobileOk) return;
    }
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final repo = ref.read(authRepositoryProvider);
      if (!_codeStep) {
        await repo.sendCode(_email.text.trim());
        if (mounted) setState(() => _codeStep = true);
      } else {
        // A new account always walks through notifications, camera and the screen lock first.
        ref.read(appPrefsProvider).setupAgain();
        authHold.value = true; // stay here while "Verified" plays
        try {
          await repo.verifyCode(_email.text.trim(), _code.text.trim(), name: _name.text.trim(), mobile: _mobile.text.trim());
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
    } catch (e) {
      if (!mounted) return;
      setState(() => _error = authErrorText(l, e));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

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
      script: _codeStep ? l.handNearlyThere : l.handTwoMinutes,
      title: _codeStep ? l.checkEmail : l.createYourAccount,
      hero: _codeStep ? const ApRingIcon(TI.mail) : null,
      lede: _codeStep ? '${l.codeSentTo(_email.text.trim())} ${l.codeTenMinutes}' : l.createAccountLede,
      onBack: () => _codeStep ? setState(() => _codeStep = false) : (context.canPop() ? context.pop() : context.go('/welcome')),
      children: [
        if (!_codeStep) ...[
          ApField(
              key: const ValueKey('name'),
              label: l.fullName,
              controller: _name,
              autofocus: true,
              error: _nameError,
              onSubmitted: (_) => _submit()),
          const SizedBox(height: AP.s3),
          ApField(
              key: const ValueKey('email'),
              label: l.workEmail,
              controller: _email,
              keyboard: TextInputType.emailAddress,
              error: _emailError,
              onSubmitted: (_) => _submit()),
          const SizedBox(height: AP.s3),
          ApField(
              key: const ValueKey('mobile'),
              label: l.mobileNumber,
              controller: _mobile,
              keyboard: TextInputType.phone,
              error: _mobileError ?? _error,
              onSubmitted: (_) => _submit()),
          const SizedBox(height: AP.s3),
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: GestureDetector(
              onTap: () => context.go('/sign-in'),
              child: Text(l.alreadyHaveSignIn, style: const TextStyle(fontSize: 12.5, color: AP.t2)),
            ),
          ),
        ] else
          CodeBoxes(key: const ValueKey('code'), checking: _busy && !_verified, verified: _verified, controller: _code, error: _error, onSubmitted: (_) => _submit()),
      ],
      actions: [
        const SizedBox(height: 20),
        ApButton(_codeStep ? l.verify : l.sendCode, icon: _codeStep ? TI.check : TI.mail, loading: _busy, onPressed: _submit),
        if (_codeStep) ...[
          const SizedBox(height: 6),
          ApButton(l.sendNewCode, kind: BtnKind.ghost, onPressed: _busy ? null : _resend),
        ],
      ],
    );
  }
}
