import 'package:flutter_test/flutter_test.dart';
import 'package:sakina_swipe/features/credits/data/licence_repository.dart';
import 'package:sakina_swipe/features/credits/domain/licence_catalog.dart';
import 'package:sakina_swipe/features/credits/domain/source_credits.dart';

import '../../support/fakes.dart';

void main() {
  late LicenceCatalog catalog;

  setUp(() async {
    catalog = await RegistryLicenceRepository(entries: fakeLicences).load();
  });

  List<String> names(List<LicensedComponent> components) => [
    for (final component in components) component.name,
  ];

  test('groups licences by component, with the bundled fonts apart', () {
    expect(names(catalog.fonts), ['Lato']);
    expect(names(catalog.libraries), ['async', 'provider']);
    expect(catalog.libraries.first.licenceCount, '1 licence');
    expect(catalog.libraries.last.licenceCount, '2 licences');
  });

  test('searches names without minding case or spaces', () {
    final found = catalog.matching('  LAT ');
    expect(names(found.fonts), ['Lato']);
    expect(found.libraries, isEmpty);
    expect(catalog.matching(''), same(catalog));
  });

  test('every credit names its provider, terms and secure links', () {
    for (final credit in sourceCredits) {
      expect(credit.provider, isNotEmpty);
      expect(credit.licence, isNotEmpty);
      for (final link in credit.links) {
        expect(link.url, startsWith('https://'));
        expect(link.address, isNot(contains('https')));
      }
    }
  });

  test('Tanzil is named and linked, as its terms require', () {
    final credit = sourceCredits.first;
    expect(credit.provider, 'Tanzil Project');
    expect(credit.links.first.address, 'tanzil.net');
  });
}
