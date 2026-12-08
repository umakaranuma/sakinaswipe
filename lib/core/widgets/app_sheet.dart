import 'package:flutter/material.dart';
import 'package:sakina_swipe/core/theme/app_colors.dart';
import 'package:sakina_swipe/core/theme/app_spacing.dart';
import 'package:sakina_swipe/core/theme/app_typography.dart';

/// The app's one kind of popup: a sheet from the bottom, which scrolls when it
/// is tall and rises above the keyboard.
Future<T?> showAppSheet<T>(
  BuildContext context, {
  required WidgetBuilder builder,
}) => showModalBottomSheet<T>(
  context: context,
  isScrollControlled: true,
  useSafeArea: true,
  showDragHandle: true,
  builder: (context) => Padding(
    padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
    child: SafeArea(
      top: false,
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.lg,
          0,
          AppSpacing.lg,
          AppSpacing.lg,
        ),
        child: builder(context),
      ),
    ),
  ),
);

/// The top of a sheet: an optional emblem, a title and a line under it.
class SheetHeader extends StatelessWidget {
  const SheetHeader({
    required this.title,
    this.message,
    this.leading,
    this.isDestructive = false,
    super.key,
  });

  /// An icon or an initial, shown in a disc.
  final Widget? leading;
  final String title;
  final String? message;
  final bool isDestructive;

  @override
  Widget build(BuildContext context) {
    final accent = isDestructive ? AppColors.error : AppColors.primary;

    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.md),
      child: Column(
        children: [
          if (leading != null) ...[
            Container(
              width: 56,
              height: 56,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: isDestructive
                    ? accent.withValues(alpha: 0.1)
                    : AppColors.primaryContainer,
                shape: BoxShape.circle,
              ),
              child: IconTheme.merge(
                data: IconThemeData(size: 26, color: accent),
                child: DefaultTextStyle.merge(
                  style: AppTypography.headlineMd.copyWith(color: accent),
                  child: leading!,
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
          ],
          Text(
            title,
            textAlign: TextAlign.center,
            style: AppTypography.titleMd,
          ),
          if (message != null) ...[
            const SizedBox(height: AppSpacing.xxs),
            Text(
              message!,
              textAlign: TextAlign.center,
              style: AppTypography.bodyMd,
            ),
          ],
        ],
      ),
    );
  }
}
