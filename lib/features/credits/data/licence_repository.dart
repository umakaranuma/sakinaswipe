import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:sakina_swipe/core/utils/memoized.dart';
import 'package:sakina_swipe/features/credits/domain/bundled_font.dart';
import 'package:sakina_swipe/features/credits/domain/licence_catalog.dart';

abstract interface class LicenceRepository {
  Future<LicenceCatalog> load();
}

/// Reads what Flutter's packages and the app put in [LicenseRegistry], the
/// first time someone asks.
class RegistryLicenceRepository implements LicenceRepository {
  RegistryLicenceRepository({this._entries = _registry});

  static Stream<LicenseEntry> _registry() => LicenseRegistry.licenses;

  final Stream<LicenseEntry> Function() _entries;
  late final _catalog = Memoized(_read);

  @override
  Future<LicenceCatalog> load() => _catalog();

  Future<LicenceCatalog> _read() async =>
      LicenceCatalog.from(await _entries().toList());
}

/// Adds the licences of the [bundledFonts] to [LicenseRegistry].
void registerFontLicences() {
  LicenseRegistry.addLicense(() async* {
    for (final font in bundledFonts) {
      final text = await rootBundle.loadString(font.licencePath);
      yield LicenseEntryWithLineBreaks([font.name], text);
    }
  });
}
