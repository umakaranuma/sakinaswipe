import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:sakina_swipe/core/theme/app_spacing.dart';
import 'package:sakina_swipe/core/theme/app_typography.dart';
import 'package:sakina_swipe/core/widgets/surface_card.dart';
import 'package:sakina_swipe/features/settings/application/settings_controller.dart';
import 'package:sakina_swipe/features/settings/domain/app_settings.dart';

class TextSizeControl extends StatelessWidget {
  const TextSizeControl({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = context.watch<SettingsController>();
    final scale = controller.settings.textScale;

    return SurfaceCard(
      child: Column(
        children: [
          Text(
            'سُبْحَانَ اللَّهِ',
            textDirection: TextDirection.rtl,
            style: AppTypography.arabicDisplay.copyWith(
              fontSize: AppTypography.arabicDisplay.fontSize! * scale,
            ),
          ),
          Row(
            spacing: AppSpacing.xs,
            children: [
              const Text('A', style: AppTypography.bodySm),
              Expanded(
                child: Slider(
                  value: scale,
                  min: AppSettings.minTextScale,
                  max: AppSettings.maxTextScale,
                  divisions: 11,
                  label: '${(scale * 100).round()}%',
                  onChanged: controller.setTextScale,
                ),
              ),
              const Text('A', style: AppTypography.headlineMd),
            ],
          ),
        ],
      ),
    );
  }
}
