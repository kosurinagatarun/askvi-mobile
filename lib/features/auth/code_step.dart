import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../design/tokens.dart';
import '../../l10n/l10n.dart';

/// Six boxes for the emailed code. One real field lies over them, so typing,
/// pasting and the phone's code suggestion all work as usual.
class CodeBoxes extends StatefulWidget {
  const CodeBoxes({super.key, required this.controller, this.error, this.onSubmitted});
  final TextEditingController controller;
  final String? error;
  final ValueChanged<String>? onSubmitted;
  @override
  State<CodeBoxes> createState() => _CodeBoxesState();
}

class _CodeBoxesState extends State<CodeBoxes> {
  void _changed() => setState(() {});

  @override
  void initState() {
    super.initState();
    widget.controller.addListener(_changed);
  }

  @override
  void dispose() {
    widget.controller.removeListener(_changed);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final code = widget.controller.text;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // A code reads left to right in every language.
        Directionality(
          textDirection: TextDirection.ltr,
          child: SizedBox(
            height: 58,
            child: Stack(
              children: [
                ExcludeSemantics(
                  child: Row(
                    children: [
                      for (var i = 0; i < 6; i++) ...[
                        if (i > 0) const SizedBox(width: 8),
                        Expanded(
                          child: Container(
                            height: 58,
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(18),
                              border: Border.all(
                                color: widget.error != null ? AP.neg : (i == code.length ? AP.mid : AP.line3),
                                width: i == code.length ? 1.6 : 1,
                              ),
                            ),
                            child: Text(i < code.length ? code[i] : '', style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w500)),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                Positioned.fill(
                  child: Semantics(
                    label: context.l10n.sixDigitCode,
                    child: Opacity(
                      opacity: 0,
                      alwaysIncludeSemantics: true,
                      child: TextField(
                        controller: widget.controller,
                        autofocus: true,
                        expands: true,
                        maxLines: null,
                        showCursor: false,
                        keyboardType: TextInputType.number,
                        autofillHints: const [AutofillHints.oneTimeCode],
                        inputFormatters: [FilteringTextInputFormatter.digitsOnly, LengthLimitingTextInputFormatter(6)],
                        textInputAction: TextInputAction.done,
                        onSubmitted: widget.onSubmitted,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        if (widget.error != null)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Semantics(liveRegion: true, child: Text(widget.error!, style: const TextStyle(color: AP.neg, fontSize: 12.5))),
          ),
      ],
    );
  }
}
