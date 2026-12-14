import 'package:flutter/material.dart';
import '../../design/adaptive/breakpoints.dart';
import '../../design/chrome.dart';
import '../../design/tokens.dart';
import '../../l10n/l10n.dart';
import 'auth_repository.dart';

/// Sign-in steps: a short form under the ribbons (beside them on a wide screen).
class AuthPage extends StatelessWidget {
  const AuthPage({super.key, this.hero, this.script, required this.title, required this.lede, required this.children, this.actions = const [], required this.onBack});
  final Widget? hero;
  final String? script;
  final String title;
  final String lede;
  final List<Widget> children;

  /// The buttons: pinned to the bottom on a phone.
  final List<Widget> actions;
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) => ArtPage(
    ribbons: Ribbons.right,
    photo: ScreenSize.of(context) == ScreenSize.phone ? null : const AssetImage('assets/photos/vi.jpg'),
    onBack: onBack,
    footer: ScreenSize.of(context) == ScreenSize.phone && actions.isNotEmpty ? Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: actions) : null,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (hero != null) ...[Center(child: hero), const SizedBox(height: AP.s4)],
        if (script != null) HandText(script!),
        Text(title, style: const TextStyle(fontSize: 30, fontWeight: FontWeight.w300, letterSpacing: -.7, height: 1.12)),
        const SizedBox(height: 6),
        Text(lede, style: const TextStyle(color: AP.t2, fontSize: 14, height: 1.5)),
        const SizedBox(height: AP.s5),
        ...children,
        if (ScreenSize.of(context) != ScreenSize.phone) ...actions,
      ],
    ),
  );
}

/// Errors never blame the person and always offer a way forward.
String authErrorText(AppLocalizations l, Object error) => switch (error) {
      AuthException(error: AuthError.codeFormat) => l.errCodeFormat,
      AuthException(error: AuthError.tooMany) => l.errTooMany,
      AuthException(error: AuthError.send) => l.errSend,
      AuthException(error: AuthError.wrongCode) => l.errWrongCode,
      AuthException(error: AuthError.verify) => l.errVerify,
      AuthException(error: AuthError.wrongTwoStep) => l.errTwoStep,
      AuthException(error: AuthError.google) => l.errGoogle,
      AuthException(error: AuthError.apple) => l.errApple,
      FormatException(:final message) => message,
      _ => l.errGeneric,
    };
