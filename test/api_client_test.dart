import 'dart:async';

import 'package:askvi_app/core/api_client.dart';
import 'package:askvi_app/core/token_store.dart';
import 'package:askvi_app/features/auth/auth_repository.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

import 'fake_server.dart';

const fresh = {'access': 'new', 'refresh': 'r2', 'expiresIn': 3600};

/// Signed in with an access token the API no longer accepts.
Future<(ApiClient, ApiAuthRepository, FakeServer, FakeServer, MemoryTokenStore)> setUpWith({
  required Future<(int, Object?)?> Function(RequestOptions) refresh,
  Future<(int, Object?)?> Function(RequestOptions)? api,
}) async {
  final auth = FakeServer(refresh);
  final data = FakeServer(api ??
      (o) async => o.headers['Authorization'] == 'Bearer new' ? (200, {'ok': true}) : (401, {'error': 'Sign in required'}));
  final store = MemoryTokenStore();
  await store.write(Tokens('old', 'r1', DateTime.now().add(const Duration(hours: 1))));
  final repo = ApiAuthRepository(store, dio: dioFor(auth));
  await repo.restore();
  return (ApiClient(repo, dio: dioFor(data)), repo, auth, data, store);
}

Matcher fails(ApiError e) => throwsA(isA<ApiException>().having((x) => x.error, 'error', e));

void main() {
  test('a refused token is renewed once and the call repeated', () async {
    final (api, _, auth, data, store) = await setUpWith(refresh: (_) async => (200, fresh));
    expect(await api.send('/companies'), {'ok': true});
    expect(auth.seen.length, 1);
    expect(data.seen.length, 2);
    expect((await store.read())!.refresh, 'r2');
  });

  test('two calls refused together share one renewal', () async {
    final (api, _, auth, _, _) = await setUpWith(refresh: (_) async {
      await Future<void>.delayed(const Duration(milliseconds: 20));
      return (200, fresh);
    });
    await Future.wait([api.send('/a'), api.send('/b')]);
    expect(auth.seen.length, 1);
  });

  test('a refused renewal signs out', () async {
    final (api, repo, _, _, store) = await setUpWith(refresh: (_) async => (401, {'error': 'Sign in required'}));
    await expectLater(api.send('/companies'), fails(ApiError.signedOut));
    expect(repo.signedIn, false);
    expect(await store.read(), isNull);
  });

  for (final (name, reply) in <(String, (int, Object?)?)>[('server trouble', (503, {})), ('too many tries', (429, {})), ('no network', null)]) {
    test('$name during renewal keeps the session', () async {
      final (api, repo, _, _, _) = await setUpWith(refresh: (_) async => reply);
      await expectLater(api.send('/companies'), fails(ApiError.unavailable));
      expect(repo.signedIn, true);
    });
  }

  test('signing out while a renewal is on its way stays signed out', () async {
    final gate = Completer<void>();
    final (api, repo, auth, _, store) = await setUpWith(refresh: (o) async {
      if (o.path != '/refresh') return (204, null);
      await gate.future;
      return (200, fresh);
    });
    final call = expectLater(api.send('/companies'), fails(ApiError.signedOut));
    while (auth.seen.isEmpty) {
      await Future<void>.delayed(const Duration(milliseconds: 1));
    }
    await repo.signOut();
    gate.complete();
    await call;
    expect(repo.signedIn, false);
    expect(await store.read(), isNull);
  });

  test('sign-out tells the server which session to end', () async {
    final (_, repo, auth, _, _) = await setUpWith(refresh: (_) async => (204, null));
    await repo.signOut();
    expect(auth.seen.single.path, '/logout');
    expect(auth.seen.single.headers['Authorization'], 'Bearer old');
    expect(auth.seen.single.data, {'refresh': 'r1'});
  });

  for (final (name, reply, error) in <(String, (int, Object?)?, ApiError)>[
    ('no network', null, ApiError.offline),
    ('403', (403, {}), ApiError.forbidden),
    ('404', (404, {}), ApiError.notFound),
    ('429', (429, {}), ApiError.tooMany),
    ('500', (500, {}), ApiError.unavailable),
    ('a reply that is not JSON data', (200, 'hello'), ApiError.unavailable),
  ]) {
    test('$name is reported as ${error.name}', () async {
      final (api, _, _, _, _) = await setUpWith(refresh: (_) async => (200, fresh), api: (_) async => reply);
      await expectLater(api.send('/companies'), fails(error));
    });
  }

  test('a file upload survives a token renewal', () async {
    final (api, _, _, data, _) = await setUpWith(refresh: (_) async => (200, fresh));
    final form = FormData.fromMap({'file': MultipartFile.fromBytes([1, 2, 3], filename: 'a.pdf')});
    expect(await api.send('/companies/scan', method: 'POST', data: form), {'ok': true});
    expect(data.seen.length, 2);
  });

  test('a refused form says why and which fields', () async {
    final (api, _, _, _, _) = await setUpWith(
      refresh: (_) async => (200, fresh),
      api: (_) async => (400, {'error': 'Check the highlighted fields.', 'fields': {'legalName': 'Too long'}}),
    );
    await expectLater(
      api.send('/companies', method: 'POST', data: {}),
      throwsA(isA<ApiException>()
          .having((e) => e.error, 'error', ApiError.rejected)
          .having((e) => e.fields, 'fields', {'legalName': 'Too long'})),
    );
  });
}
