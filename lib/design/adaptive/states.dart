import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/api_client.dart';
import '../../l10n/l10n.dart';
import '../tokens.dart';
import '../widgets.dart';
import '../icons.dart';

/// Thin bar and quiet blocks. No spinner over content.
class ApLoading extends StatelessWidget {
  const ApLoading({super.key});
  @override
  Widget build(BuildContext context) => Semantics(
    label: context.l10n.loading,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (!MediaQuery.disableAnimationsOf(context)) const LinearProgressIndicator(minHeight: 2, color: AP.mid, backgroundColor: AP.tint),
        for (var i = 0; i < 3; i++)
          Container(
            height: AP.row,
            margin: const EdgeInsets.fromLTRB(AP.s4, AP.s3, AP.s4, 0),
            decoration: BoxDecoration(color: AP.surf3, borderRadius: BorderRadius.circular(AP.rXl)),
          ),
      ],
    ),
  );
}

/// Empty, error and "not yet" screens: what it is, why, and one button.
class ApMessage extends StatelessWidget {
  const ApMessage({super.key, required this.title, this.body, this.icon, this.action, this.onAction});
  final String title;
  final String? body;
  final IconData? icon;
  final String? action;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) => Center(
    child: SingleChildScrollView(
      padding: const EdgeInsets.all(AP.s6),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 360),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (icon != null) ...[_Tile(icon!), const SizedBox(height: AP.s5)],
            Text(
              title,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 28, fontWeight: FontWeight.w300, letterSpacing: -.6, height: 1.15),
            ),
            if (body != null) ...[
              const SizedBox(height: AP.s2),
              Text(
                body!,
                textAlign: TextAlign.center,
                style: const TextStyle(color: AP.t2, height: 1.5, fontSize: 14.5),
              ),
            ],
            if (action != null) ...[
              const SizedBox(height: AP.s4),
              ApButton(action!, block: false, onPressed: onAction),
            ],
          ],
        ),
      ),
    ),
  );
}

/// The board's state icon: a tile with a halo and a faint ring around it.
class _Tile extends StatelessWidget {
  const _Tile(this.icon);
  final IconData icon;
  @override
  Widget build(BuildContext context) {
    final bad = icon == TI.error;
    final tone = bad ? AP.negBg : Colors.white;
    return SizedBox(
      width: 168,
      height: 168,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Container(width: 168, height: 168, decoration: BoxDecoration(shape: BoxShape.circle, color: (bad ? AP.neg : AP.t4).withValues(alpha: .08))),
          Container(width: 128, height: 128, decoration: BoxDecoration(shape: BoxShape.circle, color: (bad ? AP.neg : AP.t4).withValues(alpha: .12))),
          Container(
            width: 84,
            height: 84,
            decoration: BoxDecoration(color: tone, borderRadius: BorderRadius.circular(28), boxShadow: const [BoxShadow(color: Color(0x14000000), blurRadius: 24, offset: Offset(0, 8))]),
            child: Icon(icon, size: 34, color: bad ? AP.neg : AP.t1),
          ),
        ],
      ),
    );
  }
}

(String, String, IconData) describeError(AppLocalizations l, Object error) => switch (error) {
  ApiException(error: ApiError.offline) => (l.offlineTitle, l.offlineBody, TI.offline),
  ApiException(error: ApiError.forbidden, :final code) => (l.forbiddenTitle, code != null && code.contains(' ') ? code : l.forbiddenBody, TI.lock),
  ApiException(error: ApiError.signedOut) => (l.signedOutTitle, l.signedOutBody, TI.lock),
  ApiException(error: ApiError.notFound) => (l.goneTitle, l.goneBody, TI.error),
  ApiException(error: ApiError.tooMany) => (l.busyTitle, l.errTooMany, TI.hourglass),
  _ => (l.serverTitle, l.serverBody, TI.error),
};

/// Loading, error and data in one place. If a refresh fails, what was already
/// loaded stays on screen under a notice.
class ApAsync<T> extends StatelessWidget {
  const ApAsync({super.key, required this.value, required this.onRetry, required this.data});
  final AsyncValue<T> value;
  final VoidCallback onRetry;
  final Widget Function(T) data;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    if (value.hasValue) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (value.hasError && !value.isLoading)
            Material(
              color: AP.warnBg,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: AP.s4, vertical: AP.s1),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(describeError(l, value.error!).$1, style: const TextStyle(color: AP.warn, fontSize: 13)),
                    ),
                    TextButton(onPressed: onRetry, child: Text(l.retry)),
                  ],
                ),
              ),
            ),
          Expanded(child: data(value.requireValue)),
        ],
      );
    }
    if (value.hasError && !value.isLoading) {
      final (title, body, icon) = describeError(l, value.error!);
      return ApMessage(title: title, body: body, icon: icon, action: l.retry, onAction: onRetry);
    }
    return const ApLoading();
  }
}
