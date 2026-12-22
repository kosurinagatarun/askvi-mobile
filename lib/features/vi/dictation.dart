import 'dart:async';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:record/record.dart';
import '../../design/tokens.dart';
import '../../l10n/l10n.dart';
import '../company/intake.dart';
import '../workspace/workspace.dart';
import 'phone_speech.dart';

const _maxSeconds = 300;
const _bars = 28;
const _slice = 12800; // 0.4 s of 16 kHz 16-bit audio.
const _languages = ['auto', 'en', 'ar'];
const _speakingAt = 0.12;

enum DictationPhase { idle, requesting, recording, transcribing, failed }

/// Voice typing for the chat box: words appear in the box while you speak, and stopping swaps in the
/// tidied text. It only fills the box; the person still taps Send. Audio stays in memory only.
class DictationController extends ChangeNotifier {
  DictationController({required this.workspace, required this.words, required this.maxLetters, required this.strings, PhoneSpeech? phone})
      : _phone = phone ?? PhoneSpeech();

  final PhoneSpeech _phone;
  /// The phone itself is listening; otherwise AskVi's speech service is.
  bool byPhone = false;
  bool _phoneBroken = false;
  bool _stopping = false;
  int _segment = 0;
  int _quickEnds = 0;
  DateTime _segmentStarted = DateTime.now();
  String _heard = '';
  String _now = '';
  Completer<void>? _lastWords;

  final Workspace workspace;
  final TextEditingController words;
  final int maxLetters;
  final AppLocalizations Function() strings;

  // Made only when someone first taps the microphone.
  AudioRecorder? _rec;
  AudioRecorder get _recorder => _rec ??= AudioRecorder();
  final _pcm = BytesBuilder(copy: false);
  final _outbox = BytesBuilder(copy: false);
  StreamSubscription<Uint8List>? _audio;
  StreamSubscription<Amplitude>? _amp;
  Timer? _clock;
  int _run = 0;
  String _base = '';
  String? _liveId;
  String? _job;
  bool _sending = false;
  bool _disposed = false;
  Uint8List? _whole;
  DateTime _started = DateTime.now();

  DictationPhase phase = DictationPhase.idle;
  String language = 'auto';
  String live = '';
  bool liveTried = false;
  bool liveOn = false;
  int seconds = 0;
  bool speaking = false;
  bool slow = false;
  String message = '';
  String? error;
  String? status;
  final List<double> levels = List<double>.filled(_bars, 0);

  bool get busy => phase == DictationPhase.requesting || phase == DictationPhase.recording || phase == DictationPhase.transcribing;
  String get languageLabel => switch (language) { 'en' => strings().dictLangEn, 'ar' => strings().dictLangAr, _ => strings().dictLangAuto };

  void nextLanguage() {
    language = _languages[(_languages.indexOf(language) + 1) % _languages.length];
    _tell();
    if (byPhone && phase == DictationPhase.recording) unawaited(_switchPhoneLanguage());
  }

  void _tell() {
    if (!_disposed) notifyListeners();
  }

  String _compose(String text) => _base.isEmpty ? text : '$_base $text';

  void _put(String text) {
    var value = _compose(text);
    if (value.length > maxLetters) value = value.substring(0, maxLetters);
    words.value = TextEditingValue(text: value, selection: TextSelection.collapsed(offset: value.length));
  }

  int _count(String s) => s.split(RegExp(r'\s+')).where((w) => w.isNotEmpty).length;

  Future<void> toggle() async {
    if (phase == DictationPhase.recording) return stop();
    if (phase == DictationPhase.requesting || phase == DictationPhase.transcribing) return;
    return start();
  }

  Future<void> start() async {
    final l = strings();
    final mine = ++_run;
    _base = words.text.trim();
    _pcm.clear();
    _outbox.clear();
    _whole = null;
    live = '';
    liveOn = false;
    liveTried = false;
    seconds = 0;
    speaking = false;
    slow = false;
    error = null;
    status = null;
    for (var i = 0; i < levels.length; i++) {
      levels[i] = 0;
    }
    byPhone = false;
    phase = DictationPhase.requesting;
    _tell();
    if (!_phoneBroken && await _phone.ready()) {
      final locale = await _phone.localeFor(language);
      if (mine != _run || _disposed) return;
      if (locale != null) return _startPhone(mine, locale);
    }
    if (mine != _run || _disposed) return;
    try {
      if (!await _recorder.hasPermission()) return _fail(l.dictNoMic);
      final stream = await _recorder.startStream(
        const RecordConfig(encoder: AudioEncoder.pcm16bits, sampleRate: 16000, numChannels: 1, autoGain: true, echoCancel: false, noiseSuppress: false),
      );
      if (mine != _run) {
        unawaited(_recorder.cancel());
        return;
      }
      _started = DateTime.now();
      _sound = false;
      _audio = stream.listen(_onAudio);
      // Some microphones send silence for the first moment: "recording" starts once sound really flows (or after 2 s).
      _soundTimer?.cancel();
      _soundTimer = Timer(const Duration(seconds: 2), () => _begin(mine));
      _beginRun = mine;
    } catch (_) {
      _fail(l.dictNoMic);
    }
  }

  bool _sound = false;
  int _beginRun = 0;
  Timer? _soundTimer;

  void _begin(int mine) {
    _soundTimer?.cancel();
    if (_sound || mine != _run || _disposed || phase != DictationPhase.requesting) return;
    _sound = true;
    _started = DateTime.now();
    _amp = _recorder.onAmplitudeChanged(const Duration(milliseconds: 80)).listen((a) {
      // About -50 dB (quiet room) to -10 dB (loud speech) fills the bars.
      final level = ((a.current + 50) / 40).clamp(0.0, 1.0);
      levels..removeAt(0)..add(level);
      speaking = levels.skip(_bars - 6).any((v) => v > _speakingAt);
      _tell();
    });
    _clock = Timer.periodic(const Duration(milliseconds: 250), (_) {
      final elapsed = DateTime.now().difference(_started).inMilliseconds / 1000;
      seconds = elapsed.floor();
      _tell();
      if (elapsed >= _maxSeconds) unawaited(stop());
    });
    phase = DictationPhase.recording;
    _tell();
    unawaited(_startLive(mine));
  }

  // ---- The phone's own recogniser ----

  Future<void> _startPhone(int mine, String locale) async {
    byPhone = true;
    _stopping = false;
    _heard = '';
    _now = '';
    _quickEnds = 0;
    _lastWords = null;
    _started = DateTime.now();
    phase = DictationPhase.recording;
    _clock?.cancel();
    _clock = Timer.periodic(const Duration(milliseconds: 250), (_) {
      seconds = DateTime.now().difference(_started).inSeconds;
      _tell();
      if (seconds >= _maxSeconds) unawaited(stop());
    });
    _tell();
    await _listen(mine, locale);
  }

  Future<void> _listen(int mine, String locale) async {
    final segment = ++_segment;
    bool stale() => mine != _run && !_stopping || segment != _segment || _disposed || !byPhone;
    _segmentStarted = DateTime.now();
    try {
      await _phone.listen(
        locale: locale,
        onWords: (text) {
          if (stale()) return;
          _now = text.trim();
          live = [_heard, _now].where((x) => x.isNotEmpty).join(' ');
          if (live.isNotEmpty) _put(live);
          _tell();
        },
        onLevel: (level) {
          if (stale() || phase != DictationPhase.recording) return;
          levels..removeAt(0)..add(level);
          speaking = level > _speakingAt;
          _tell();
        },
        onEnded: () {
          if (!stale()) _segmentEnded(mine, locale);
        },
        onError: (code) {
          if (stale()) return;
          // Silence is not a fault: carry on listening.
          if (code == 'error_no_match' || code == 'error_speech_timeout') return _segmentEnded(mine, locale);
          if (live.isEmpty) return unawaited(_useAskViInstead());
          _endPhone();
        },
      );
    } catch (_) {
      if (!stale() && live.isEmpty) await _useAskViInstead();
    }
  }

  void _segmentEnded(int mine, String locale) {
    _segment++; // One ending is enough, even if the phone reports it twice.
    _heard = live;
    _now = '';
    if (_stopping) {
      if (!(_lastWords?.isCompleted ?? true)) _lastWords!.complete();
      return;
    }
    _quickEnds = DateTime.now().difference(_segmentStarted).inMilliseconds < 1000 ? _quickEnds + 1 : 0;
    if (_quickEnds > 4) {
      if (live.isEmpty) {
        unawaited(_useAskViInstead());
      } else {
        _endPhone();
      }
      return;
    }
    final next = _segment;
    Future<void>.delayed(const Duration(milliseconds: 200), () {
      if (mine == _run && next == _segment && !_disposed) _listen(mine, locale);
    });
  }

  Future<void> _switchPhoneLanguage() async {
    final mine = _run;
    final segment = ++_segment;
    _heard = live;
    _now = '';
    await _phone.cancel();
    final locale = await _phone.localeFor(language);
    if (mine == _run && segment == _segment && !_disposed && locale != null) await _listen(mine, locale);
  }

  /// The phone could not listen at all: record for AskVi's own service, for as long as this screen lives.
  Future<void> _useAskViInstead() async {
    _phoneBroken = true;
    byPhone = false;
    _segment++;
    _clock?.cancel();
    await _phone.cancel();
    if (_disposed) return;
    words.text = _base;
    await start();
  }

  Future<void> _stopPhone() async {
    _stopping = true;
    _clock?.cancel();
    final mine = _run;
    final waiting = _lastWords = Completer<void>();
    phase = DictationPhase.transcribing;
    message = strings().dictFinishing;
    speaking = false;
    _tell();
    await _phone.stop();
    await waiting.future.timeout(const Duration(milliseconds: 1500), onTimeout: () {});
    if (mine == _run && !_disposed && byPhone) _endPhone();
  }

  void _endPhone() {
    _run++;
    _segment++;
    _clock?.cancel();
    byPhone = false;
    unawaited(_phone.cancel());
    for (var i = 0; i < levels.length; i++) {
      levels[i] = 0;
    }
    if (live.isEmpty) {
      words.text = _base;
      return _fail(strings().dictNoSpeech);
    }
    _put(live);
    phase = DictationPhase.idle;
    status = strings().dictAdded;
    live = '';
    _tell();
  }

  // ---- AskVi's speech service ----

  Future<void> _startLive(int mine) async {
    try {
      final started = await workspace.post('/dictate/live?op=start&language=$language', const {});
      final id = started['id'];
      if (mine != _run || _disposed) {
        if (id is String) unawaited(workspace.delete('/dictate/live?id=$id').catchError((_) {}));
        return;
      }
      if (id is String) {
        _liveId = id;
        liveOn = true;
        unawaited(_pump());
      }
    } catch (_) {
      // Without live words the recording is transcribed in one go when you stop.
    }
    liveTried = true;
    _tell();
  }

  void _onAudio(Uint8List data) {
    if (!_sound) {
      // Leading digital silence is not recorded: it would only delay the words.
      var loud = false;
      final v = ByteData.sublistView(data);
      for (var i = 0; i + 1 < data.length; i += 2) {
        if (v.getInt16(i, Endian.little).abs() > 3) {
          loud = true;
          break;
        }
      }
      if (!loud) return;
      _begin(_beginRun);
      if (!_sound) return;
    }
    _pcm.add(data);
    _outbox.add(data);
    if (_outbox.length >= _slice) unawaited(_pump());
  }

  Future<void> _pump() async {
    if (_sending || _liveId == null || _outbox.isEmpty) return;
    _sending = true;
    try {
      while (_outbox.isNotEmpty && _liveId != null) {
        final id = _liveId!;
        final bytes = _outbox.takeBytes();
        for (var at = 0; at < bytes.length; at += 160000) {
          final end = at + 160000 < bytes.length ? at + 160000 : bytes.length;
          final view = await workspace.sendBytes('/dictate/live?op=audio&id=$id', Uint8List.sublistView(bytes, at, end));
          if (_disposed || _liveId != id) return;
          final lines = [for (final x in (view['lines'] as List? ?? const [])) '$x'];
          final text = [...lines, '${view['partial'] ?? ''}'].where((s) => s.isNotEmpty).join(' ').trim();
          live = text;
          if (text.isNotEmpty && (phase == DictationPhase.recording || phase == DictationPhase.transcribing)) _put(text);
          _tell();
        }
      }
    } catch (_) {
      _liveId = null;
      liveOn = false;
      _tell();
    } finally {
      _sending = false;
    }
  }

  Uint8List _wav(Uint8List pcm) {
    final h = ByteData(44);
    void tag(int at, String s) {
      for (var i = 0; i < s.length; i++) {
        h.setUint8(at + i, s.codeUnitAt(i));
      }
    }
    tag(0, 'RIFF');
    h.setUint32(4, 36 + pcm.length, Endian.little);
    tag(8, 'WAVEfmt ');
    h.setUint32(16, 16, Endian.little);
    h.setUint16(20, 1, Endian.little);
    h.setUint16(22, 1, Endian.little);
    h.setUint32(24, 16000, Endian.little);
    h.setUint32(28, 32000, Endian.little);
    h.setUint16(32, 2, Endian.little);
    h.setUint16(34, 16, Endian.little);
    tag(36, 'data');
    h.setUint32(40, pcm.length, Endian.little);
    return Uint8List.fromList([...h.buffer.asUint8List(), ...pcm]);
  }

  /// Stop recording; the live words stay in the box until the tidied text replaces them.
  Future<void> stop() async {
    if (phase != DictationPhase.recording) return;
    if (byPhone) return _stopPhone();
    final l = strings();
    _clock?.cancel();
    _soundTimer?.cancel();
    await _audio?.cancel();
    await _amp?.cancel();
    await _recorder.stop();
    final pcm = _pcm.toBytes();
    if (DateTime.now().difference(_started).inMilliseconds < 800 || pcm.length < 12000) {
      _dropLive();
      words.text = _base;
      return _fail(l.dictTooShort);
    }
    _whole = _wav(pcm);
    final mine = ++_run;
    phase = DictationPhase.transcribing;
    message = l.dictFinishing;
    speaking = false;
    for (var i = 0; i < levels.length; i++) {
      levels[i] = 0;
    }
    _tell();
    final id = _liveId;
    if (id != null) {
      for (var i = 0; i < 100 && (_outbox.isNotEmpty || _sending); i++) {
        unawaited(_pump());
        await Future<void>.delayed(const Duration(milliseconds: 50));
      }
      if (mine != _run) return;
      try {
        final finished = await workspace.post('/dictate/live?op=finish&id=$id&language=$language', const {});
        _liveId = null;
        final job = finished['id'];
        if (job is String) return _poll(job, mine);
      } catch (_) {
        _liveId = null;
      }
    }
    if (mine == _run) await _submitWhole(mine);
  }

  Future<void> _submitWhole(int mine) async {
    final l = strings();
    try {
      final sent = await workspace.dictateWhole(PickedDocument('recording.wav', _whole!), language);
      if (mine != _run || _disposed) return;
      final job = sent['id'];
      if (job is! String) return _giveUp(l.dictUnavailable);
      await _poll(job, mine);
    } catch (_) {
      if (mine == _run && !_disposed) _giveUp(l.dictUnavailable);
    }
  }

  Future<void> _poll(String job, int mine) async {
    _job = job;
    final l = strings();
    final began = DateTime.now();
    for (var tries = 0; tries < 400; tries++) {
      await Future<void>.delayed(Duration(milliseconds: tries == 0 ? 80 : (tries < 4 ? 300 : 800)));
      if (mine != _run || _disposed) return;
      try {
        final v = await workspace.get('/dictate?id=$job');
        if (mine != _run || _disposed) return;
        final state = v['state'];
        if (state == 'failed') return _giveUp(l.dictFailed);
        if (state == 'done') {
          _job = null;
          return _finish('${v['text'] ?? ''}', [for (final c in (v['checks'] as List? ?? const [])) '${(c as Map)['text']}']);
        }
        if (!slow && live.isNotEmpty && DateTime.now().difference(began).inMilliseconds > 3000) slow = true;
        final ahead = (v['position'] as num?)?.toInt() ?? 0;
        message = state == 'queued' ? (ahead > 0 ? l.dictWaiting(ahead) : l.dictFinishing) : l.dictPolishing;
        _tell();
      } catch (_) {
        // A dropped moment: try again on the next beat.
      }
    }
    if (!_disposed) _giveUp(l.dictFailed);
  }

  /// The tidied text replaces the live words, unless it somehow lost words; then the live words stay.
  void _finish(String finalText, List<String> checks) {
    final l = strings();
    var text = finalText.trim();
    String? note;
    if (text.isEmpty && live.isNotEmpty) {
      text = live;
      note = l.dictUsedLive;
    } else if (live.isNotEmpty && _count(text) < _count(live) * 0.6) {
      text = live;
      note = l.dictUsedLive;
    }
    if (text.isEmpty) {
      words.text = _base;
      return _fail(l.dictNoSpeech);
    }
    _put(text);
    phase = DictationPhase.idle;
    status = note ?? (checks.isNotEmpty ? l.dictCheckBeforeSend(checks.join(', ')) : l.dictAdded);
    live = '';
    _tell();
  }

  /// The tidy-up is slow: stop waiting and keep the live words so the text can be edited right away.
  void useLiveNow() {
    if (phase != DictationPhase.transcribing || live.isEmpty) return;
    _run++;
    final job = _job;
    _job = null;
    if (job != null) unawaited(workspace.delete('/dictate?id=$job').catchError((_) {}));
    _put(live);
    phase = DictationPhase.idle;
    slow = false;
    status = strings().dictUsedLive;
    live = '';
    _tell();
  }

  /// The tidy-up failed: keep what was heard live rather than lose it.
  void _giveUp(String failure) {
    _job = null;
    if (live.isNotEmpty) {
      _put(live);
      phase = DictationPhase.idle;
      status = strings().dictUsedLive;
      live = '';
      return _tell();
    }
    words.text = _base;
    _fail(failure);
  }

  void _fail(String failure) {
    _clock?.cancel();
    _soundTimer?.cancel();
    phase = DictationPhase.failed;
    error = failure;
    message = failure;
    _tell();
  }

  void _dropLive() {
    final id = _liveId;
    _liveId = null;
    _outbox.clear();
    if (id != null) unawaited(workspace.delete('/dictate/live?id=$id').catchError((_) {}));
  }

  /// Throw the recording away and put the box back as it was.
  Future<void> cancel() async {
    _run++;
    _clock?.cancel();
    _soundTimer?.cancel();
    if (busy) words.text = _base;
    _segment++;
    if (byPhone) unawaited(_phone.cancel());
    byPhone = false;
    phase = DictationPhase.idle;
    live = '';
    error = null;
    status = null;
    _tell();
    _dropLive();
    final job = _job;
    _job = null;
    if (job != null) unawaited(workspace.delete('/dictate?id=$job').catchError((_) {}));
    await _audio?.cancel();
    await _amp?.cancel();
    await _rec?.cancel(); // Never made when the phone did the listening.
  }

  @override
  void dispose() {
    _disposed = true;
    if (byPhone) unawaited(_phone.cancel());
    _run++;
    _clock?.cancel();
    _soundTimer?.cancel();
    _audio?.cancel();
    _amp?.cancel();
    final live = _liveId;
    if (live != null) workspace.delete('/dictate/live?id=$live').catchError((_) {});
    _rec?.cancel().ignore();
    _rec?.dispose().ignore();
    super.dispose();
  }
}

/// The slim bar inside the chat box while dictating: moving bars when you speak, dots when it is quiet.
class DictationStrip extends StatelessWidget {
  const DictationStrip(this.dictation, {super.key});
  final DictationController dictation;

  @override
  Widget build(BuildContext context) {
    final d = dictation;
    if (!d.busy) return const SizedBox.shrink();
    final l = context.l10n;
    final recording = d.phase == DictationPhase.recording;
    final mm = '${d.seconds ~/ 60}:${(d.seconds % 60).toString().padLeft(2, '0')}';
    final left = _maxSeconds - d.seconds;
    final hint = switch (d.phase) {
      DictationPhase.requesting => l.dictAllow,
      DictationPhase.transcribing => d.message,
      _ => left <= 30 ? l.dictSecondsLeft(left) : (d.liveTried && !d.liveOn ? l.dictKeepTalking : (d.live.isEmpty ? l.dictListening : l.dictHint)),
    };
    return Padding(
      padding: const EdgeInsetsDirectional.fromSTEB(8, 4, 4, 6),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Row(children: [
          Container(width: 8, height: 8, decoration: BoxDecoration(color: const Color(0xFFE5484D).withValues(alpha: recording ? 1 : 0.35), shape: BoxShape.circle)),
          const SizedBox(width: AP.s2),
          Expanded(
            child: ExcludeSemantics(
              child: LayoutBuilder(
                builder: (context, box) {
                  // As many bars as fit beside the buttons; the newest sound is always on the right.
                  final fit = ((box.maxWidth - 1) / 7).floor().clamp(0, _bars);
                  final shown = d.levels.sublist(_bars - fit);
                  return SizedBox(
                    height: 28,
                    child: Row(mainAxisAlignment: MainAxisAlignment.end, crossAxisAlignment: CrossAxisAlignment.center, children: [
                      for (final level in shown)
                        AnimatedContainer(
                          duration: const Duration(milliseconds: 80),
                          width: level > _speakingAt ? 3 : 4,
                          height: level > _speakingAt ? 5 + level * 21 : 4,
                          margin: const EdgeInsets.symmetric(horizontal: 1.5),
                          decoration: BoxDecoration(
                            color: AP.mid.withValues(alpha: recording ? (level > _speakingAt ? 1 : 0.4) : 0.2),
                            borderRadius: BorderRadius.circular(3),
                          ),
                        ),
                    ]),
                  );
                },
              ),
            ),
          ),
          const SizedBox(width: AP.s2),
          Semantics(
            label: mm,
            child: Text(mm, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600, fontFeatures: [FontFeature.tabularFigures()], color: AP.t1)),
          ),
          const SizedBox(width: AP.s2),
          if (recording)
            InkWell(
              borderRadius: BorderRadius.circular(16),
              onTap: d.nextLanguage,
              child: Container(
                constraints: const BoxConstraints(minHeight: 36, minWidth: 44),
                alignment: Alignment.center,
                padding: const EdgeInsets.symmetric(horizontal: AP.s2),
                decoration: BoxDecoration(border: Border.all(color: AP.line), borderRadius: BorderRadius.circular(16)),
                child: Text(d.languageLabel, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w500, color: AP.t2)),
              ),
            ),
          TextButton(
            onPressed: d.cancel,
            style: TextButton.styleFrom(minimumSize: const Size(44, 40), foregroundColor: AP.t2, padding: const EdgeInsets.symmetric(horizontal: AP.s2)),
            child: Text(l.dictCancel),
          ),
          FilledButton(
            onPressed: recording ? d.stop : null,
            style: FilledButton.styleFrom(
              minimumSize: const Size(0, 40),
              shape: const StadiumBorder(),
              backgroundColor: AP.mid,
              foregroundColor: AP.onBlue,
              disabledBackgroundColor: AP.line2,
              padding: const EdgeInsets.symmetric(horizontal: AP.s3),
            ),
            child: Row(mainAxisSize: MainAxisSize.min, children: [
              Container(width: 10, height: 10, decoration: BoxDecoration(color: AP.onBlue, borderRadius: BorderRadius.circular(2))),
              const SizedBox(width: 6),
              Text(l.dictStop),
            ]),
          ),
        ]),
        if (recording && d.liveTried && !d.liveOn)
          Padding(
            padding: const EdgeInsetsDirectional.only(start: 8, top: 4),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: AP.s3, vertical: 6),
              decoration: BoxDecoration(border: Border.all(color: AP.line), borderRadius: BorderRadius.circular(16)),
              child: Row(mainAxisSize: MainAxisSize.min, children: [
                Container(width: 8, height: 8, decoration: const BoxDecoration(color: Color(0xFFE5484D), shape: BoxShape.circle)),
                const SizedBox(width: 8),
                Flexible(child: Text(l.dictRecordingNoLive(d.languageLabel), style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w500, color: AP.t1))),
              ]),
            ),
          ),
        if (d.phase == DictationPhase.transcribing && d.slow)
          Align(alignment: AlignmentDirectional.centerStart, child: TextButton(onPressed: d.useLiveNow, child: Text(l.dictUseWords))),
        Padding(
          padding: const EdgeInsetsDirectional.only(start: 16, top: 2),
          child: Text(d.byPhone ? '${l.dictByPhone}\n$hint' : hint, style: const TextStyle(fontSize: 12, color: AP.t3)),
        ),
      ]),
    );
  }
}
