import 'package:flutter/foundation.dart';
import 'package:sakina_swipe/features/credits/domain/bundled_font.dart';

/// A library or font and the licence texts it is shared under.
@immutable
class LicensedComponent {
  const LicensedComponent({required this.name, required this.licences});

  final String name;
  final List<LicenseEntry> licences;

  String get licenceCount =>
      licences.length == 1 ? '1 licence' : '${licences.length} licences';
}

/// Everything from other authors that the app is built with.
@immutable
class LicenceCatalog {
  const LicenceCatalog({required this.fonts, required this.libraries});

  /// Groups [entries] by the components they cover, each list sorted by name.
  factory LicenceCatalog.from(Iterable<LicenseEntry> entries) {
    final byName = <String, List<LicenseEntry>>{};
    for (final entry in entries) {
      for (final name in entry.packages) {
        (byName[name] ??= []).add(entry);
      }
    }
    final names = byName.keys.toList()
      ..sort((a, b) => a.toLowerCase().compareTo(b.toLowerCase()));
    final fontNames = {for (final font in bundledFonts) font.name};

    List<LicensedComponent> components({required bool fonts}) => [
      for (final name in names)
        if (fontNames.contains(name) == fonts)
          LicensedComponent(name: name, licences: byName[name]!),
    ];

    return LicenceCatalog(
      fonts: components(fonts: true),
      libraries: components(fonts: false),
    );
  }

  final List<LicensedComponent> fonts;
  final List<LicensedComponent> libraries;

  /// The components whose names contain [query], ignoring case.
  LicenceCatalog matching(String query) {
    final wanted = query.trim().toLowerCase();
    if (wanted.isEmpty) return this;

    List<LicensedComponent> filtered(List<LicensedComponent> components) => [
      for (final component in components)
        if (component.name.toLowerCase().contains(wanted)) component,
    ];

    return LicenceCatalog(
      fonts: filtered(fonts),
      libraries: filtered(libraries),
    );
  }
}
