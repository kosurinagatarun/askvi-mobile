import 'dart:io';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path_provider/path_provider.dart';
import 'package:record/record.dart';
import '../company/intake.dart';

/// The microphone, behind a small interface so tests need no device.
abstract class Recorder {
  /// False when the person has not allowed the microphone.
  Future<bool> start();

  /// What was recorded, or null when there is nothing. The file is not kept.
  Future<PickedDocument?> stop();
  Future<void> dispose();
}

class DeviceRecorder implements Recorder {
  AudioRecorder? _recorder;

  @override
  Future<bool> start() async {
    final recorder = _recorder ??= AudioRecorder();
    if (!await recorder.hasPermission()) return false;
    final folder = await getTemporaryDirectory();
    // Speech only, so a minute stays well under the server's 1 MB.
    await recorder.start(
      const RecordConfig(encoder: AudioEncoder.aacLc, bitRate: 32000, sampleRate: 16000, numChannels: 1),
      path: '${folder.path}/vi-question.m4a',
    );
    return true;
  }

  @override
  Future<PickedDocument?> stop() async {
    final path = await _recorder?.stop();
    if (path == null) return null;
    final file = File(path);
    if (!await file.exists()) return null;
    final bytes = await file.readAsBytes();
    await file.delete();
    return bytes.isEmpty ? null : PickedDocument('question.m4a', bytes);
  }

  @override
  Future<void> dispose() async {
    final recorder = _recorder;
    if (recorder == null) return;
    // Leaving the screen mid-sentence leaves no recording behind.
    await recorder.cancel();
    await recorder.dispose();
  }
}

final recorderProvider = Provider.autoDispose<Recorder>((ref) {
  final recorder = DeviceRecorder();
  ref.onDispose(() => recorder.dispose().ignore());
  return recorder;
});
