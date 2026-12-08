import 'dart:async';

import 'package:flutter/material.dart';
import 'package:sakina_swipe/core/widgets/disc_tile.dart';
import 'package:sakina_swipe/features/tasbih/presentation/tasbih_screen.dart';

/// The way into the tasbih counter.
class TasbihTile extends StatelessWidget {
  const TasbihTile({super.key});

  @override
  Widget build(BuildContext context) {
    return DiscTile(
      leading: const TintedDisc(child: Icon(Icons.touch_app_outlined)),
      title: 'Tasbih counter',
      subtitle: 'SubhanAllah, istighfar and more',
      trailing: const Icon(Icons.chevron_right),
      onTap: () => unawaited(Navigator.of(context).push(TasbihScreen.route())),
    );
  }
}
