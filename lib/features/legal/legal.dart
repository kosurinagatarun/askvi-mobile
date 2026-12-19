import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../workspace/workspace.dart';

/// One agreement still to be accepted, as the server describes it.
class PendingAgreement {
  PendingAgreement(Json j)
      : gate = '${j['gate']}',
        organisationId = j['organisationId'] as String?,
        organisationName = j['organisationName'] as String?,
        current = (j['current'] as Map).cast<String, dynamic>();

  final String gate;
  final String? organisationId;
  final String? organisationName;
  final Json current;

  /// The same id is sent again if this item has to be retried.
  final String idempotencyKey = _newKey();

  String get wording => '${current['wording'] ?? ''}';
  List<Json> get documents => rowsOf(current['documents']);

  Json body(String locale) => {
        'gate': gate,
        'organisationId': ?organisationId,
        'platform': defaultTargetPlatform == TargetPlatform.iOS ? 'ios' : 'android',
        'acceptance': {
          'gateVersion': current['gateVersion'],
          'locale': locale,
          'idempotencyKey': idempotencyKey,
          'documents': [for (final d in documents) {'id': d['id'], 'hash': d['content_hash']}],
        },
      };
}

String _newKey() {
  final random = Random.secure();
  return List.generate(32, (_) => random.nextInt(16).toRadixString(16)).join();
}

String documentUrl(String docKey, String locale) {
  final page = switch (docKey) {
    'service_terms' => 'service-terms',
    'account_deletion' => 'account-deletion',
    _ => docKey,
  };
  return 'https://askvi.ae/$page${locale == 'ar' ? '?lang=ar' : ''}';
}

/// What is pending. A failure to load counts as nothing pending: nobody is locked
/// out because the app could not ask.
Future<List<PendingAgreement>> loadPending(Workspace workspace, String locale) async {
  try {
    final answer = await workspace.get('/legal?lang=$locale');
    return [
      for (final row in rowsOf(answer['pending']))
        if (row['current'] is Map) PendingAgreement(row),
    ];
  } catch (_) {
    return const [];
  }
}

String localeCode(BuildContext context) => Localizations.localeOf(context).languageCode == 'ar' ? 'ar' : 'en';
