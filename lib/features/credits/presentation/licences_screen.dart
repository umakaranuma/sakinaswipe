import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:sakina_swipe/core/config/app_config.dart';
import 'package:sakina_swipe/core/theme/app_spacing.dart';
import 'package:sakina_swipe/core/widgets/disc_tile.dart';
import 'package:sakina_swipe/core/widgets/future_content.dart';
import 'package:sakina_swipe/core/widgets/index_list.dart';
import 'package:sakina_swipe/core/widgets/search_field.dart';
import 'package:sakina_swipe/features/credits/data/licence_repository.dart';
import 'package:sakina_swipe/features/credits/domain/licence_catalog.dart';
import 'package:sakina_swipe/features/credits/presentation/sources_screen.dart';
import 'package:sakina_swipe/features/credits/presentation/widgets/component_section.dart';
import 'package:sakina_swipe/features/credits/presentation/widgets/intro_banner.dart';

/// The fonts and open-source libraries the app is built with.
class LicencesScreen extends StatelessWidget {
  const LicencesScreen({super.key});

  static Route<void> route() =>
      MaterialPageRoute(builder: (_) => const LicencesScreen());

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Licences')),
      body: SafeArea(
        child: FutureContent<LicenceCatalog>(
          load: context.read<LicenceRepository>().load,
          builder: (_, catalog) => _LicenceIndex(catalog: catalog),
        ),
      ),
    );
  }
}

class _LicenceIndex extends StatefulWidget {
  const _LicenceIndex({required this.catalog});

  final LicenceCatalog catalog;

  @override
  State<_LicenceIndex> createState() => _LicenceIndexState();
}

class _LicenceIndexState extends State<_LicenceIndex> {
  var _query = '';

  @override
  Widget build(BuildContext context) {
    final found = widget.catalog.matching(_query);

    return IndexList(
      banner: _banner(context),
      search: SearchField(
        hint: 'Search fonts and libraries',
        onChanged: (query) => setState(() => _query = query),
      ),
      tiles: [
        ...componentSection(context, title: 'Fonts', components: found.fonts),
        ...componentSection(
          context,
          title: 'Open-source libraries',
          components: found.libraries,
        ),
      ],
      emptyMessage: 'Nothing matches your search.',
      footer: const SizedBox(height: AppSpacing.md),
    );
  }

  Widget _banner(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: AppSpacing.sm,
    children: [
      const IntroBanner(
        title: AppConfig.appName,
        message: 'Built with open-source work, with thanks to its authors.',
      ),
      DiscTile(
        leading: const TintedDisc(child: Icon(Icons.menu_book_outlined)),
        title: 'Quran, duas & recitations',
        subtitle: 'See sources and credits',
        trailing: const Icon(Icons.chevron_right),
        onTap: () => Navigator.of(context).push(SourcesScreen.route()),
      ),
    ],
  );
}
