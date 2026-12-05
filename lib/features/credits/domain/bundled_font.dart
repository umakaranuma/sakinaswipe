import 'package:flutter/foundation.dart';

/// A font shipped with the app. No package declares its licence, so the app
/// registers it itself.
@immutable
class BundledFont {
  const BundledFont({
    required this.name,
    required this.use,
    required this.licencePath,
  });

  final String name;
  final String use;
  final String licencePath;
}

/// Both are under the SIL Open Font License 1.1.
const bundledFonts = [
  BundledFont(
    name: 'Lato',
    use: 'App text',
    licencePath: 'assets/fonts/lato/OFL.txt',
  ),
  BundledFont(
    name: 'Amiri',
    use: 'Arabic text',
    licencePath: 'assets/fonts/amiri/OFL.txt',
  ),
];
