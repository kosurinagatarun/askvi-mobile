import 'package:flutter/material.dart';
import '../../design/icons.dart';
import '../../design/tokens.dart';
import '../../l10n/l10n.dart';

/// One thing Vi did while answering, in the server's plain words.
class ViStep {
  const ViStep(this.label, {this.state = 'done', this.detail});
  final String label;
  final String state;
  final String? detail;

  static List<ViStep> listFrom(Object? raw) => [
    if (raw is List)
      for (final s in raw)
        if (s is Map && s['label'] is String) ViStep(s['label'] as String, state: '${s['state'] ?? 'done'}', detail: s['detail'] as String?),
  ];
}

IconData _icon(String label) {
  final l = label.toLowerCase();
  if (l.contains('invoice') || l.contains('estimate') || l.contains('bill')) return TI.invoices;
  if (l.contains('payroll') || l.contains('employee') || l.contains('leave')) return TI.payroll;
  if (l.contains('document') || l.contains('guide')) return TI.documents;
  if (l.contains('date') || l.contains('compliance') || l.contains('licence')) return TI.calendar;
  if (l.contains('customer') || l.contains('supplier')) return TI.customers;
  return TI.reports;
}

/// The steps, joined by a line: a tick when done, a green ring on the one running.
class ViStepsCard extends StatelessWidget {
  const ViStepsCard(this.steps, {super.key, this.working = false});
  final List<ViStep> steps;

  /// The answer is still coming, so "Writing your answer" waits at the end.
  final bool working;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final rows = [...steps, if (working) ViStep(l.viWriting, state: 'waiting')];
    return Container(
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 0),
      decoration: BoxDecoration(color: AP.surf, borderRadius: BorderRadius.circular(AP.rMoment), border: Border.all(color: AP.line2)),
      child: Column(
        children: [
          for (final (i, step) in rows.indexed)
            IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(
                    width: 36,
                    child: Column(
                      children: [
                        Container(
                          width: 36,
                          height: 36,
                          decoration: BoxDecoration(
                            color: AP.tint,
                            shape: BoxShape.circle,
                            border: step.state == 'running' ? Border.all(color: AP.pos, width: 2) : null,
                          ),
                          child: Icon(step.state == 'waiting' ? TI.check : _icon(step.label), size: 17, color: AP.link),
                        ),
                        if (i < rows.length - 1) Expanded(child: SizedBox(width: 2, child: ColoredBox(color: AP.line))),
                      ],
                    ),
                  ),
                  const SizedBox(width: AP.s3),
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.only(top: 8, bottom: 14),
                      child: Wrap(
                        alignment: WrapAlignment.spaceBetween,
                        spacing: AP.s2,
                        children: [
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(step.label, style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w600)),
                              if (step.detail case final d? when d.isNotEmpty) Text(d, style: TextStyle(fontSize: 12, color: AP.t3)),
                            ],
                          ),
                          Text(
                            switch (step.state) {
                              'running' => l.viStepWorking,
                              'waiting' => l.viStepWaiting,
                              'failed' => l.viStepFailed,
                              _ => l.viStepDone,
                            },
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: step.state == 'running' ? FontWeight.w700 : FontWeight.w400,
                              color: switch (step.state) { 'running' => AP.pos, 'failed' => AP.neg, _ => AP.t3 },
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

/// "3 steps done" above an answer; a tap shows what they were.
class ViStepsDone extends StatefulWidget {
  const ViStepsDone(this.steps, {super.key});
  final List<ViStep> steps;
  @override
  State<ViStepsDone> createState() => _ViStepsDoneState();
}

class _ViStepsDoneState extends State<ViStepsDone> {
  bool _open = false;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Semantics(
        button: true,
        expanded: _open,
        child: InkWell(
          borderRadius: BorderRadius.circular(999),
          onTap: () => setState(() => _open = !_open),
          child: Container(
            constraints: const BoxConstraints(minHeight: 48),
             padding: const EdgeInsetsDirectional.only(start: 10, end: 14),
            decoration: BoxDecoration(color: AP.posBg, borderRadius: BorderRadius.circular(999)),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(TI.checkCircle, size: 17, color: AP.pos),
                const SizedBox(width: AP.s2),
                Flexible(child: Text(context.l10n.viStepsDone(widget.steps.length), style: TextStyle(color: AP.pos, fontSize: 12.5, fontWeight: FontWeight.w700))),
                const SizedBox(width: 6),
                Icon(_open ? TI.chevronUp : TI.chevronDown, size: 14, color: AP.pos),
              ],
            ),
          ),
        ),
      ),
      if (_open) ...[const SizedBox(height: AP.s2), ViStepsCard(widget.steps)],
    ],
  );
}
