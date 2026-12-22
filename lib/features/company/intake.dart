import 'package:dio/dio.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import '../../core/api_client.dart';
import '../../core/env.dart';
import 'companies.dart';

/// The form fields, named as the server names them.
const companyFields = [
  'legalName',
  'jurisdiction',
  'legalForm',
  'licenceNumber',
  'registrationNumber',
  'incorporationDate',
  'licenceExpiry',
];

/// Larger files are refused by the server.
const scanMaxBytes = 9 * 1024 * 1024;

class PickedDocument {
  const PickedDocument(this.name, this.bytes);
  final String name;
  final Uint8List bytes;
}

abstract class LicencePicker {
  bool get hasCamera;
  Future<PickedDocument?> camera();

  /// A photo already on the phone.
  Future<PickedDocument?> gallery();
  Future<PickedDocument?> file();
}

class PluginLicencePicker implements LicencePicker {
  @override
  bool get hasCamera => defaultTargetPlatform == TargetPlatform.android || defaultTargetPlatform == TargetPlatform.iOS;

  @override
  Future<PickedDocument?> camera() => _image(ImageSource.camera);

  @override
  Future<PickedDocument?> gallery() => _image(ImageSource.gallery);

  Future<PickedDocument?> _image(ImageSource source) async {
    // Resized on the way in: readable, and a fraction of the size of a raw photo.
    final x = await ImagePicker().pickImage(source: source, maxWidth: 2500, maxHeight: 2500, imageQuality: 85);
    return x == null ? null : PickedDocument(x.name, await x.readAsBytes());
  }

  @override
  Future<PickedDocument?> file() async {
    final f = await FilePicker.pickFile(type: FileType.custom, allowedExtensions: ['pdf', 'jpg', 'jpeg', 'png', 'webp', 'heic', 'heif']);
    return f == null ? null : PickedDocument(f.name, await f.readAsBytes());
  }
}

final licencePickerProvider = Provider<LicencePicker>((ref) => PluginLicencePicker());

class CompanyDraft {
  const CompanyDraft(
      {this.companyId, this.values = const {}, this.activities = const [], this.stored = true, this.agreementRequired = false});

  /// Null until the server has made the draft (typed by hand).
  final String? companyId;
  final Map<String, String> values;
  final List<(String id, String name)> activities;

  /// False if the scanned file itself could not be saved.
  final bool stored;

  /// The new company's agreement must be accepted before the file can be saved.
  final bool agreementRequired;
}

abstract class CompanyIntake {
  /// [companyId] sends the file again for the draft an earlier call made.
  Future<CompanyDraft> scan(PickedDocument document, {String? companyId});
  Future<String> create(Map<String, String> values);
  Future<void> confirm(String companyId, Map<String, String> values, List<String> rejectedActivities);
}

class ApiCompanyIntake implements CompanyIntake {
  ApiCompanyIntake(this._api);
  final ApiClient _api;

  @override
  Future<CompanyDraft> scan(PickedDocument document, {String? companyId}) async {
    final j = await _api.send(
      '/companies/scan',
      method: 'POST',
      data: FormData.fromMap({
        'file': MultipartFile.fromBytes(document.bytes, filename: document.name),
        'agreementFirst': '1',
        'companyId': ?companyId,
      }),
      receiveTimeout: const Duration(seconds: 100), // the reading takes a while
    );
    final values = j['company'] as Map<String, dynamic>;
    return CompanyDraft(
      companyId: j['companyId'] as String,
      values: {for (final k in companyFields) k: values[k] as String? ?? ''},
      activities: [for (final a in j['activities'] as List) ((a as Map)['id'] as String, a['name'] as String)],
      stored: j['stored'] != false,
      agreementRequired: j['agreementRequired'] == true,
    );
  }

  @override
  Future<String> create(Map<String, String> values) async =>
      (await _api.send('/companies', method: 'POST', data: values))['companyId'] as String;

  @override
  Future<void> confirm(String companyId, Map<String, String> values, List<String> rejectedActivities) async {
    await _api.send('/companies/$companyId/confirm', method: 'POST', data: {...values, 'rejectedActivities': rejectedActivities});
  }
}

/// Demo mode: reads nothing, adds to the sample list.
class DemoCompanyIntake implements CompanyIntake {
  @override
  Future<CompanyDraft> scan(PickedDocument document, {String? companyId}) async => const CompanyDraft(
        companyId: 'demo-new',
        values: {'legalName': 'Sample Scanned LLC', 'jurisdiction': 'Dubai', 'licenceExpiry': '2027-11-30'},
        activities: [('a1', 'General trading')],
      );

  @override
  Future<String> create(Map<String, String> values) async => 'demo-new';

  @override
  Future<void> confirm(String companyId, Map<String, String> values, List<String> rejectedActivities) async {
    demoAdded
      ..removeWhere((c) => c.id == companyId)
      ..add(Company(
          id: companyId,
          name: values['legalName']!,
          jurisdiction: values['jurisdiction'],
          licenceExpiry: DateTime.tryParse(values['licenceExpiry'] ?? '')));
  }
}

final companyIntakeProvider =
    Provider<CompanyIntake>((ref) => Env.hasApi ? ApiCompanyIntake(ref.watch(apiClientProvider)) : DemoCompanyIntake());
