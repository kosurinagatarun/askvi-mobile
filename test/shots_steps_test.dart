// Pictures of Vi's steps: SHOTS=1 SHOT_DIR=/some/dir flutter test test/shots_steps_test.dart
import 'dart:io';
import 'package:askvi_app/design/theme.dart';
import 'package:askvi_app/design/tokens.dart';
import 'package:askvi_app/features/vi/vi_steps.dart';
import 'package:askvi_app/l10n/l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'shots_test.dart';

void main() {
  testWidgets('shots steps', (t) async {
    Directory(dir).createSync(recursive: true);
    await loadFonts();
    t.view.physicalSize = const Size(780, 1500);
    t.view.devicePixelRatio = 2;
    addTearDown(t.view.reset);
    const done = [ViStep('Checking invoices'), ViStep('Looking up customers'), ViStep('Reading your accounts')];
    await t.pumpWidget(RepaintBoundary(
      key: shotKey,
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: buildTheme(),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          backgroundColor: AP.canvasApp,
          body: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: const [
                ViStepsCard([ViStep('Checking invoices'), ViStep('Looking up customers', state: 'running')], working: true),
                SizedBox(height: 24),
                ViStepsDone(done),
                SizedBox(height: 24),
                ViStepsCard(done),
              ],
            ),
          ),
        ),
      ),
    ));
    await t.pumpAndSettle();
    await shot(t, 'steps');
  }, skip: !on);
}
