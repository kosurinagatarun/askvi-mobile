import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../design/icons.dart';
import '../../design/widgets.dart';
import '../../l10n/l10n.dart';
import 'auth_layout.dart';
import 'auth_repository.dart';

class TwoStepScreen extends ConsumerStatefulWidget {
  const TwoStepScreen({super.key});
  @override
  ConsumerState<TwoStepScreen> createState() => _TwoStepState();
}

class _TwoStepState extends ConsumerState<TwoStepScreen> {
  final _code = TextEditingController();
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    _code.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_busy) return;
    final l = context.l10n;
    final code = _code.text.replaceAll(' ', '');
    if (!RegExp(r'^\d{6}$').hasMatch(code)) {
      setState(() => _error = l.errCodeFormat);
      return;
    }
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await ref.read(authRepositoryProvider).passTwoStep(code);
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
      title: l.twoStepTitle,
      lede: l.twoStepBody,
      // Going back means giving up this sign-in.
      onBack: () => ref.read(authRepositoryProvider).signOut(),
      children: [
        ApField(
            label: l.sixDigitCode,
            controller: _code,
            keyboard: TextInputType.number,
            autofocus: true,
            error: _error,
            onSubmitted: (_) => _submit()),
      ],
      actions: [
        const SizedBox(height: 20),
        ApButton(l.verify, icon: TI.check, loading: _busy, onPressed: _submit),
      ],
    );
  }
}
