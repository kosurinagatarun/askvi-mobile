import 'package:flutter/material.dart';
import '../../design/adaptive/sheet.dart';
import '../../design/tokens.dart';
import '../../design/widgets.dart';
import '../../l10n/l10n.dart';

/// Says how to upgrade. Plans are bought on the website, never in the app: words only, no price and no link to pay.
Future<void> showUpgrade(BuildContext context) => showApSheet<void>(
  context,
  title: context.l10n.upgradeTitle,
  builder: (c) {
    final l = c.l10n;
    final body = TextStyle(color: AP.t2, fontSize: 14.5, height: 1.45);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(l.upgradeBody, style: body),
        const SizedBox(height: AP.s3),
        for (final (i, step) in [l.upgradeStep1, l.upgradeStep2, l.upgradeStep3].indexed)
          Padding(
            padding: const EdgeInsets.only(bottom: AP.s2),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(width: 24, child: Text('${i + 1}.', style: const TextStyle(fontSize: 14.5, fontWeight: FontWeight.w600))),
                Expanded(child: Text(step, style: const TextStyle(fontSize: 14.5, height: 1.45))),
              ],
            ),
          ),
        const SizedBox(height: AP.s1),
        Text(l.upgradeAfter, style: body),
        const SizedBox(height: AP.s4),
        ApButton(l.done, onPressed: () => Navigator.of(c).pop()),
      ],
    );
  },
);
