import 'package:flutter/material.dart';
import 'package:sakina_swipe/core/theme/app_colors.dart';
import 'package:sakina_swipe/core/theme/app_typography.dart';

/// Tasbih counter: tap to count a recitation, long-press to start over.
class RepetitionRing extends StatelessWidget {
  const RepetitionRing({
    required this.count,
    required this.target,
    required this.onTap,
    required this.onReset,
    super.key,
  });

  static const _size = 48.0;

  final int count;
  final int target;
  final VoidCallback onTap;
  final VoidCallback onReset;

  @override
  Widget build(BuildContext context) {
    final isComplete = count >= target;

    return Semantics(
      button: true,
      label: 'Repetition counter, $count of $target',
      child: Material(
        color: isComplete ? AppColors.primary : AppColors.surfaceCard,
        shape: const CircleBorder(),
        child: InkWell(
          onTap: onTap,
          onLongPress: onReset,
          customBorder: const CircleBorder(),
          child: SizedBox.square(
            dimension: _size,
            child: Stack(
              fit: StackFit.expand,
              children: [
                CircularProgressIndicator(
                  value: count / target,
                  strokeWidth: 3,
                  color: AppColors.secondary,
                  backgroundColor: AppColors.outlineVariant,
                ),
                Center(
                  child: isComplete
                      ? const Icon(Icons.check, color: AppColors.onPrimary)
                      : Text(
                          '$count/$target',
                          style: AppTypography.labelSm.copyWith(
                            fontSize: target >= 100 ? 9 : 11,
                          ),
                        ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
