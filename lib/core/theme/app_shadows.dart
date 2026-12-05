import 'package:flutter/painting.dart';

/// Soft elevation, used sparingly to lift cards off the background.
abstract final class AppShadows {
  /// For swipe pages: small enough to fit inside the page, which clips it.
  static const page = [
    BoxShadow(color: Color(0x141B4332), blurRadius: 12, offset: Offset(0, 4)),
  ];

  static const raised = [
    BoxShadow(color: Color(0x141B4332), blurRadius: 24, offset: Offset(0, 10)),
    BoxShadow(color: Color(0x0A1B4332), blurRadius: 4, offset: Offset(0, 1)),
  ];
}
