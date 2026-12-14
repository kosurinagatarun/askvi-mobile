import 'package:flutter/widgets.dart';

/// Layout follows the window width, not the device, so split view and resizing work.
enum ScreenSize {
  phone,
  tablet,
  desktop;

  static ScreenSize of(BuildContext context) {
    final w = MediaQuery.sizeOf(context).width;
    return w < 600 ? phone : (w < 1024 ? tablet : desktop);
  }
}
