import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:package_info_plus/package_info_plus.dart';
import '../../core/prefs.dart';
import '../../design/adaptive/page.dart';
import '../../design/icons.dart';
import '../../design/tokens.dart';
import '../../design/widgets.dart';
import '../../l10n/l10n.dart';
import '../workspace/parts.dart';
import '../workspace/workspace.dart';

class LanguageScreen extends ConsumerWidget {
  const LanguageScreen({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final prefs = ref.watch(appPrefsProvider);
    return ApPage(
      title: l.navLanguage,
      child: ApScroll(
        maxWidth: 640,
        children: [
          ListenableBuilder(
            listenable: prefs,
            builder: (context, _) => CardList([
              // Each language is written in itself, so it can be found from either one.
              for (final (code, name) in [(null, l.sameAsDevice), ('en', 'English'), ('ar', 'العربية')])
                ApRow(
                  title: name,
                  trailing: prefs.language == code ? const Icon(TI.check, color: AP.mid2) : null,
                  onTap: () => prefs.useLanguage(code),
                ),
            ]),
          ),
        ],
      ),
    );
  }
}

class AboutScreen extends ConsumerWidget {
  const AboutScreen({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    ApRow link(String title, String page) => ApRow(
      title: title,
      icon: TI.externalLink,
      onTap: () async {
        if (!await ref.read(linkOpenerProvider)(Uri.parse('https://askvi.ae/$page')) && context.mounted) toast(context, l.cannotOpen);
      },
    );
    return ApPage(
      title: l.navAbout,
      child: ApScroll(
        maxWidth: 640,
        children: [
          FutureBuilder<PackageInfo>(
            future: PackageInfo.fromPlatform(),
            builder: (context, info) => CardList([
              ApRow(
                title: 'AskVi',
                subtitle: info.data == null ? null : l.versionLabel('${info.data!.version} (${info.data!.buildNumber})'),
                icon: TI.star,
              ),
            ]),
          ),
          const SizedBox(height: AP.s4),
          CardList([
            link(l.contactUs, 'contact'),
            link(l.privacyPolicy, 'privacy'),
            link(l.termsOfUse, 'terms'),
            ApRow(
              title: l.openSourceLicences,
              icon: TI.documents,
              onTap: () => showLicensePage(context: context, applicationName: 'AskVi'),
            ),
          ]),
        ],
      ),
    );
  }
}
