import 'dart:typed_data';
import 'package:dio/dio.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../features/auth/auth_repository.dart';
import 'env.dart';
import 'legal_signal.dart';

enum ApiError { offline, signedOut, forbidden, notFound, tooMany, rejected, unavailable }

class ApiException implements Exception {
  const ApiException(this.error, {this.code, this.fields = const {}});

  /// The plan's limit is used up and a bigger plan has more: the server's sentence ends with "Upgrade to ... for more."
  bool get needsUpgrade => code != null && RegExp(r'\bUpgrade to (Starter|Business)\b').hasMatch(code!);
  final ApiError error;

  /// This month's AI requests are used up, on any plan. Everything done by hand still works.
  bool get aiUsedUp => code != null && RegExp(r'^You have used all \d+ AI requests').hasMatch(code!);

  /// The server's `error` text, for calls that answer with a short reason.
  final String? code;

  /// Field name to message, when a form was not accepted.
  final Map<String, String> fields;
  @override
  String toString() => 'ApiException(${error.name})';
}

/// This app's version, e.g. 1.0.4+5 (read once).
Future<String> appVersion() => _appVersion ??= PackageInfo.fromPlatform()
    .then((info) => '${info.version}+${info.buildNumber}')
    .catchError((Object _) => '1.0.4');
Future<String>? _appVersion;

/// Every signed-in call goes through here: adds the token, renews it once if the
/// server refuses it, and turns failures into the few cases screens can explain.
class ApiClient {
  ApiClient(this._auth, {Dio? dio})
    : _dio =
          dio ??
          Dio(
            BaseOptions(
              baseUrl: '${Env.apiBase}/api/mobile/v1',
              connectTimeout: const Duration(seconds: 15),
              receiveTimeout: const Duration(seconds: 30),
            ),
          );
  final AuthRepository _auth;
  final Dio _dio;

  Future<Map<String, dynamic>> send(String path,
      {String method = 'GET', Object? data, Map<String, dynamic>? query, Duration? receiveTimeout}) async {
    var token = await _auth.accessToken();
    if (token == null) throw const ApiException(ApiError.signedOut);
    for (var renewed = false; ; renewed = true) {
      try {
        final r = await _dio.request<Object?>(
          path,
          // A file upload can only be sent once, so each try gets its own copy.
          data: data is FormData ? data.clone() : (data is Uint8List ? Stream<List<int>>.value(data) : data),
          queryParameters: query,
          // The version tells the server this app opens Vi's links on its own screens (1.0.4+).
          options: Options(
            method: method,
            receiveTimeout: receiveTimeout,
            contentType: data is Uint8List ? 'application/octet-stream' : null,
            headers: {'Authorization': 'Bearer $token', 'X-AskVi-App': await appVersion(), if (data is Uint8List) 'Content-Length': data.length},
          ),
        );
        final body = r.data;
        if (body is Map<String, dynamic>) return body;
        if (r.statusCode == 204) return const {};
        throw const ApiException(ApiError.unavailable);
      } on DioException catch (e) {
        final status = e.response?.statusCode;
        if (status == 401 && !renewed) {
          final next = await _auth.renew(token!);
          if (next != null) {
            token = next;
            continue;
          }
          // Still signed in means renewal could not be done right now.
          throw ApiException(_auth.signedIn ? ApiError.unavailable : ApiError.signedOut);
        }
        final body = e.response?.data;
        if (status == 428 && body is Map && body['code'] == 'legal_acceptance_required') legalRequired.value++;
        final reason = body is Map && body['message'] is String
            ? body['message'] as String
            : (body is Map && body['error'] is String ? body['error'] as String : null);
        final fields = body is Map && body['fields'] is Map ? body['fields'] as Map : const {};
        throw ApiException(
          switch (status) {
            null => ApiError.offline,
            400 || 409 || 413 || 415 || 422 || 428 => ApiError.rejected,
            403 => ApiError.forbidden,
            404 => ApiError.notFound,
            429 => ApiError.tooMany,
            _ => ApiError.unavailable,
          },
          code: reason,
          fields: {for (final f in fields.entries) '${f.key}': '${f.value}'},
        );
      }
    }
  }
}

final apiClientProvider = Provider<ApiClient>((ref) => ApiClient(ref.watch(authRepositoryProvider)));
