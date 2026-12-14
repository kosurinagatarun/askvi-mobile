import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'env.dart';

/// Sends the app's own unhandled errors to the AskVi server: the message and
/// where it happened, never what was on screen. Native crashes are not seen.
class CrashReporter {
  CrashReporter({required Future<void> Function(Map<String, String>) send, required Future<String> Function() version})
    : _send = send,
      _version = version;

  final Future<void> Function(Map<String, String>) _send;
  final Future<String> Function() _version;
  final _seen = <String>{};

  /// A broken screen can throw on every frame, so each fault goes once and
  /// only a few go in one run.
  static const most = 5;

  Future<void> report(Object error, StackTrace? stack) async {
    final message = '$error';
    if (_seen.length >= most || !_seen.add(message)) return;
    try {
      await _send({
        'message': message.length > 500 ? message.substring(0, 500) : message,
        'stack': '${stack ?? ''}'.split('\n').take(30).join('\n'),
        'platform': defaultTargetPlatform.name.toLowerCase(),
        'version': await _version(),
      });
    } catch (_) {
      // Reporting a fault must never cause one.
    }
  }

  void listen() {
    final before = FlutterError.onError;
    FlutterError.onError = (details) {
      before?.call(details);
      // Layout warnings and failed pictures are marked silent.
      if (!details.silent) report(details.exception, details.stack);
    };
    PlatformDispatcher.instance.onError = (error, stack) {
      report(error, stack);
      return false;
    };
  }
}

/// Only released apps with a server report.
void startCrashReports() {
  if (!kReleaseMode || !Env.hasApi) return;
  final dio = Dio(BaseOptions(baseUrl: '${Env.apiBase}/api/mobile/v1', connectTimeout: const Duration(seconds: 10)));
  CrashReporter(
    send: (body) => dio.post<void>('/errors', data: body),
    version: () async {
      final info = await PackageInfo.fromPlatform();
      return '${info.version}+${info.buildNumber}';
    },
  ).listen();
}
