import 'package:flutter/material.dart';
import 'package:sakina_swipe/core/theme/app_colors.dart';
import 'package:sakina_swipe/core/theme/app_typography.dart';

/// The large button that counts. Its ring fills once for every [round].
class TasbihDial extends StatelessWidget {
  const TasbihDial({
    required this.count,
    required this.round,
    required this.onTap,
    super.key,
  });

  static const _size = 220.0;

  final int count;
  final int round;
  final VoidCallback onTap;

  /// Where the ring stands; full on the count that completes a round.
  double get _progress {
    if (count == 0) return 0;
    final inRound = count % round;
    return inRound == 0 ? 1 : inRound / round;
  }

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: 'Count, $count today',
      excludeSemantics: true,
      child: Material(
        color: AppColors.surfaceCard,
        shape: const CircleBorder(),
        elevation: 2,
        child: InkWell(
          onTap: onTap,
          customBorder: const CircleBorder(),
          child: SizedBox.square(
            dimension: _size,
            child: Stack(
              fit: StackFit.expand,
              children: [
                CircularProgressIndicator(
                  value: _progress,
                  strokeWidth: 10,
                  color: AppColors.secondary,
                  backgroundColor: AppColors.outlineVariant,
                ),
                Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      '$count',
                      style: AppTypography.headlineMd.copyWith(
                        fontSize: 56,
                        height: 1.1,
                        color: AppColors.primary,
                      ),
                    ),
                    Text(
                      '${count ~/ round} rounds of $round',
                      style: AppTypography.bodySm,
                    ),
                    const Text('Tap to count', style: AppTypography.labelSm),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
