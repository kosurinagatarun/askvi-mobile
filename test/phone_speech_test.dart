import 'package:askvi_app/features/vi/dictation.dart';
import 'package:askvi_app/features/vi/phone_speech.dart';
import 'package:askvi_app/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'workspace_test.dart' as ws show Fake;

class FakePhone extends PhoneSpeech {
  late void Function(String) words;
  late void Function() ended;
  late void Function(String) failed;
  int listens = 0;

  @override
  Future<bool> ready() async => true;
  @override
  Future<String?> localeFor(String language) async => 'en-GB';
  @override
  Future<void> listen({required String locale, required void Function(String) onWords, required void Function(double) onLevel, required void Function() onEnded, required void Function(String) onError}) async {
    listens++;
    words = onWords;
    ended = onEnded;
    failed = onError;
  }

  @override
  Future<void> stop() async => ended();
  @override
  Future<void> cancel() async {}
}

void main() {
  final l = lookupAppLocalizations(const Locale('en'));

  testWidgets('the phone listens, carries on after a pause, and stop keeps every word after what was typed', (t) async {
    final fake = ws.Fake();
    final phone = FakePhone();
    final box = TextEditingController(text: 'Please');
    final d = DictationController(workspace: fake, words: box, maxLetters: 500, strings: () => l, phone: phone);

    await d.start();
    expect(d.byPhone, isTrue);
    phone.words('create an invoice');
    expect(box.text, 'Please create an invoice');
    await t.pump(const Duration(seconds: 2));
    phone.ended();
    await t.pump(const Duration(milliseconds: 300));
    expect(phone.listens, 2);
    phone.words('for Harrington Trading');
    await d.stop();
    expect(box.text, 'Please create an invoice for Harrington Trading');
    expect(d.phase, DictationPhase.idle);
    expect(fake.posts, isEmpty);
    d.dispose();
  });

  testWidgets('cancel puts the box back as it was', (t) async {
    final phone = FakePhone();
    final box = TextEditingController(text: 'Hello');
    final d = DictationController(workspace: ws.Fake(), words: box, maxLetters: 500, strings: () => l, phone: phone);
    await d.start();
    phone.words('never mind');
    await d.cancel();
    phone.words('late words');
    expect(box.text, 'Hello');
    d.dispose();
  });
}
