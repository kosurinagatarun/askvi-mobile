import 'package:speech_to_text/speech_to_text.dart';

/// The phone's own speech recognition (Apple's on iPhone, Google's or the maker's on Android).
/// It may send audio to that company, which the box says. AskVi's own dictation is used when it can't listen.
class PhoneSpeech {
  SpeechToText? _speech;
  void Function()? _ended;
  void Function(String code)? _failed;

  /// False when this phone has no recogniser, or the person has not allowed it.
  Future<bool> ready() async {
    try {
      return await (_speech ??= SpeechToText()).initialize(
        onStatus: (s) {
          if (s == 'done') _ended?.call();
        },
        onError: (e) => _failed?.call(e.errorMsg),
      );
    } catch (_) {
      return false;
    }
  }

  /// The language and accent to listen in. "auto" follows the phone's own setting, so nobody has to choose.
  /// Empty means the phone's default; null means this phone cannot listen in that language.
  Future<String?> localeFor(String language) async {
    try {
      final system = (await _speech!.systemLocale())?.localeId ?? '';
      if (language == 'auto' || system.toLowerCase().startsWith(language)) return system;
      final all = [for (final l in await _speech!.locales()) l.localeId];
      String plain(String id) => id.replaceAll('_', '-').toLowerCase();
      for (final wanted in [if (language == 'en') 'en-gb', if (language == 'ar') 'ar-ae', if (language == 'ar') 'ar-sa', language]) {
        for (final id in all) {
          if (plain(id) == wanted || plain(id).startsWith('$wanted-')) return id;
        }
      }
      return null;
    } catch (_) {
      return null;
    }
  }

  /// One stretch of listening. The phone ends it by itself after a pause: [onEnded] then asks for the next one.
  Future<void> listen({
    required String locale,
    required void Function(String words) onWords,
    required void Function(double level) onLevel,
    required void Function() onEnded,
    required void Function(String code) onError,
  }) async {
    _ended = onEnded;
    _failed = onError;
    await _speech!.listen(
      onResult: (r) => onWords(r.recognizedWords),
      // Android reports about -2..10, iPhone decibels below zero.
      onSoundLevelChange: (v) => onLevel((v < 0 ? (v + 50) / 40 : v / 10).clamp(0.0, 1.0).toDouble()),
      listenOptions: SpeechListenOptions(
        localeId: locale.isEmpty ? null : locale,
        partialResults: true,
        listenMode: ListenMode.dictation,
        autoPunctuation: true,
        listenFor: const Duration(minutes: 5),
        pauseFor: const Duration(seconds: 30),
      ),
    );
  }

  /// Finish: the last words still arrive through [listen]'s callbacks.
  Future<void> stop() async {
    try {
      await _speech?.stop();
    } catch (_) {}
  }

  Future<void> cancel() async {
    _ended = null;
    _failed = null;
    try {
      await _speech?.cancel();
    } catch (_) {}
  }
}
