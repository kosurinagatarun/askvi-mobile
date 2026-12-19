import 'package:flutter/foundation.dart';

/// Goes up each time the server answers that agreements must be accepted first (428).
final legalRequired = ValueNotifier<int>(0);
