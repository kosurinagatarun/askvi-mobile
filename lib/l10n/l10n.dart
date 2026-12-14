import 'package:flutter/widgets.dart';
import 'app_localizations.dart';

export 'app_localizations.dart';

extension L10nX on BuildContext {
  AppLocalizations get l10n => AppLocalizations.of(this);

  /// Tight headline spacing is for Latin text only: it breaks the joins in Arabic.
  double tight(double spacing) => Directionality.of(this) == TextDirection.rtl ? 0 : spacing;
}
