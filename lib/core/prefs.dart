import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path_provider/path_provider.dart';

/// Small choices kept on this device only: which first-run screens are done and
/// the chosen language. Kept in a plain file so signing out does not clear it.
///
/// A new [AppPrefs] has nothing pending, which is what tests and demo runs want;
/// [load] turns the first-run screens on for a new install.
class AppPrefs extends ChangeNotifier {
  AppPrefs({this.intro = false, this.setup = false, this.referrer = false, this.language, this.updateSeen, Set<String>? freeMonthSeen, Set<String>? aiAllowed, File? file})
      : freeMonthSeen = freeMonthSeen ?? <String>{},
        aiAllowed = aiAllowed ?? <String>{},
        _file = file;

  /// Companies whose "free month of Business" welcome was already shown on this device.
  final Set<String> freeMonthSeen;

  /// Accounts that allowed data to go to third-party AI providers on this device.
  final Set<String> aiAllowed;

  /// The three intro screens still have to be shown.
  bool intro;

  /// The steps after the first sign-in still have to be shown.
  bool setup;

  /// A new install: after the first sign-in, look once for a referral code the Play Store kept.
  bool referrer;

  /// 'en', 'ar', or null for the same language as the device.
  String? language;

  /// The build last offered as an update and the day, as '50@2026-12-24'.
  String? updateSeen;
  final File? _file;

  static Future<AppPrefs> load({required bool signedIn}) async {
    try {
      final file = File('${(await getApplicationSupportDirectory()).path}/prefs.txt');
      final lines = await file.exists() ? await file.readAsLines() : const <String>[];
      final prefs = AppPrefs(
        // Someone already signed in has been using the app: show them nothing new.
        intro: !signedIn && !lines.contains('intro'),
        setup: !signedIn && !lines.contains('setup'),
        referrer: !signedIn && !lines.contains('referrer'),
        language: lines.where((l) => l.startsWith('language=')).map((l) => l.substring(9)).firstOrNull,
        updateSeen: lines.where((l) => l.startsWith('update=')).map((l) => l.substring(7)).firstOrNull,
        freeMonthSeen: lines.where((l) => l.startsWith('freemonth=')).map((l) => l.substring(10)).toSet(),
        aiAllowed: lines.where((l) => l.startsWith('ai=')).map((l) => l.substring(3)).toSet(),
        file: file,
      );
      if (signedIn && lines.isEmpty) await prefs._save();
      return prefs;
    } catch (_) {
      return AppPrefs();
    }
  }

  void introDone() => _change(() => intro = false);
  void setupDone() => _change(() => setup = false);
  void setupAgain() => _change(() => setup = true);
  void referrerDone() => _change(() => referrer = false);
  void useLanguage(String? code) => _change(() => language = code);
  void freeMonthShown(String companyId) => _change(() => freeMonthSeen.add(companyId));

  static String _offer(int build, DateTime now) => '$build@${now.toIso8601String().substring(0, 10)}';

  /// Once a day for each new version.
  bool mayOfferUpdate(int build, DateTime now) => updateSeen != _offer(build, now);
  void updateOffered(int build, DateTime now) => _change(() => updateSeen = _offer(build, now));

  void allowAi(String user) => _change(() => aiAllowed.add(user));
  void withdrawAi(String user) => _change(() => aiAllowed.remove(user));

  void _change(VoidCallback change) {
    change();
    notifyListeners();
    _save();
  }

  Future<void> _save() async {
    try {
      await _file?.writeAsString([if (!intro) 'intro', if (!setup) 'setup', if (!referrer) 'referrer', if (language != null) 'language=$language', if (updateSeen != null) 'update=$updateSeen', for (final id in freeMonthSeen) 'freemonth=$id', for (final user in aiAllowed) 'ai=$user'].join('\n'));
    } catch (_) {} // Asked again next time, nothing worse.
  }
}

final appPrefsProvider = Provider<AppPrefs>((ref) => AppPrefs());
