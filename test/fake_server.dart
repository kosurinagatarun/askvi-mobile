import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';

/// A pretend server: [handle] returns a status and body, or null for "no network".
class FakeServer implements HttpClientAdapter {
  FakeServer(this.handle);
  final Future<(int, Object?)?> Function(RequestOptions) handle;
  final seen = <RequestOptions>[];

  @override
  Future<ResponseBody> fetch(RequestOptions o, Stream<Uint8List>? body, Future<void>? cancel) async {
    await body?.drain<void>();
    seen.add(o);
    final reply = await handle(o);
    if (reply == null) throw DioException.connectionError(requestOptions: o, reason: 'offline');
    return ResponseBody.fromString(jsonEncode(reply.$2), reply.$1, headers: {
      Headers.contentTypeHeader: ['application/json'],
    });
  }

  @override
  void close({bool force = false}) {}
}

Dio dioFor(FakeServer s) => Dio(BaseOptions(baseUrl: 'https://test.invalid'))..httpClientAdapter = s;
