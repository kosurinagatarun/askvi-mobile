import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import '../company/intake.dart';

/// The website's limit for the invoice logo (Books settings, CompanyLogoPanel): PNG or JPG under 280,000 bytes.
const logoMaxBytes = 280000;

/// Where a logo comes from.
enum LogoSource { camera, gallery, file }

/// Picks a logo image. Photos are made smaller on the way in, so they fit the limit.
abstract class LogoPicker {
  bool get hasCamera;
  Future<PickedDocument?> pick(LogoSource source);
}

class PluginLogoPicker implements LogoPicker {
  @override
  bool get hasCamera => defaultTargetPlatform == TargetPlatform.android || defaultTargetPlatform == TargetPlatform.iOS;

  @override
  Future<PickedDocument?> pick(LogoSource source) async {
    if (source == LogoSource.file) {
      final f = await FilePicker.pickFile(type: FileType.custom, allowedExtensions: ['png', 'jpg', 'jpeg']);
      return f == null ? null : PickedDocument(f.name, await f.readAsBytes());
    }
    final x = await ImagePicker().pickImage(
      source: source == LogoSource.camera ? ImageSource.camera : ImageSource.gallery,
      maxWidth: 900,
      maxHeight: 900,
      imageQuality: 85,
    );
    return x == null ? null : PickedDocument(x.name, await x.readAsBytes());
  }
}

final logoPickerProvider = Provider<LogoPicker>((ref) => PluginLogoPicker());

/// The image's real type from its first bytes: `png`, `jpeg`, or null for anything else.
String? logoType(Uint8List bytes) {
  if (bytes.length > 8 && bytes[0] == 0x89 && bytes[1] == 0x50 && bytes[2] == 0x4E && bytes[3] == 0x47) return 'png';
  if (bytes.length > 3 && bytes[0] == 0xFF && bytes[1] == 0xD8 && bytes[2] == 0xFF) return 'jpeg';
  return null;
}
