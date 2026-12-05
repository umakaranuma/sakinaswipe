import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:sakina_swipe/core/theme/app_colors.dart';
import 'package:sakina_swipe/core/theme/app_spacing.dart';
import 'package:sakina_swipe/core/theme/reading_theme.dart';
import 'package:sakina_swipe/core/widgets/app_buttons.dart';
import 'package:sakina_swipe/core/widgets/feedback.dart';
import 'package:sakina_swipe/features/content/domain/content_card.dart';
import 'package:sakina_swipe/features/routines/application/daily_progress_controller.dart';
import 'package:sakina_swipe/features/routines/domain/active_routine.dart';
import 'package:sakina_swipe/features/settings/application/settings_controller.dart';
import 'package:sakina_swipe/features/settings/presentation/widgets/reading_theme_picker.dart';
import 'package:sakina_swipe/features/share/data/share_gateway.dart';
import 'package:sakina_swipe/features/share/presentation/widgets/share_canvas.dart';
import 'package:sakina_swipe/features/share/presentation/widgets/share_target_button.dart';

/// Renders a card as an image and sends it elsewhere.
class ShareScreen extends StatefulWidget {
  const ShareScreen({required this.card, super.key});

  static Route<void> route(ContentCard card) => MaterialPageRoute(
    fullscreenDialog: true,
    builder: (_) => ShareScreen(card: card),
  );

  final ContentCard card;

  @override
  State<ShareScreen> createState() => _ShareScreenState();
}

class _ShareScreenState extends State<ShareScreen> {
  /// Export resolution relative to the canvas: 360 pt becomes 1080 px.
  static const _pixelRatio = 3.0;

  final _canvasKey = GlobalKey();
  late ReadingTheme _theme = context
      .read<SettingsController>()
      .settings
      .readingTheme;

  /// Matches the heading the card carries in the feed right now.
  late final String _heading =
      activeRoutineFor(
        widget.card,
        context.read<DailyProgressController>().now,
      )?.title ??
      widget.card.type.label;
  bool _isBusy = false;

  ShareGateway get _gateway => context.read<ShareGateway>();

  Future<Uint8List> _renderPng() async {
    final boundary =
        _canvasKey.currentContext!.findRenderObject()! as RenderRepaintBoundary;
    final image = await boundary.toImage(pixelRatio: _pixelRatio);
    try {
      final data = await image.toByteData(format: ui.ImageByteFormat.png);
      return data!.buffer.asUint8List();
    } finally {
      image.dispose();
    }
  }

  Future<void> _share() => _guard(() async {
    final box = context.findRenderObject()! as RenderBox;
    final origin = box.localToGlobal(Offset.zero) & box.size;
    final gateway = _gateway;
    await gateway.shareImage(await _renderPng(), origin: origin);
  });

  Future<void> _save() => _guard(() async {
    final gateway = _gateway;
    final saved = await gateway.saveImage(await _renderPng());
    if (!mounted) return;
    showMessage(
      context,
      saved ? 'Saved to your photos.' : 'Allow photo access to save images.',
    );
  });

  Future<void> _copy() => _guard(() async {
    await _gateway.copyText(widget.card.shareText);
    if (!mounted) return;
    showMessage(context, 'Copied.');
  });

  /// Runs one export at a time and reports failures.
  Future<void> _guard(Future<void> Function() action) async {
    if (_isBusy) return;
    setState(() => _isBusy = true);
    try {
      await action();
    } on Exception catch (error) {
      debugPrint('Sharing ${widget.card.id} failed: $error');
      if (mounted) showMessage(context, 'Sharing failed. Please try again.');
    } finally {
      if (mounted) setState(() => _isBusy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<SettingsController>().settings;

    return Scaffold(
      appBar: AppBar(
        leading: Center(
          child: CircleIconButton(
            icon: Icons.close,
            tooltip: 'Close',
            size: 40,
            onPressed: () => Navigator.of(context).pop(),
          ),
        ),
        title: const Text('Share Reminder'),
        centerTitle: true,
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Column(
            children: [
              ReadingThemePicker(
                selected: _theme,
                onSelected: (theme) => setState(() => _theme = theme),
              ),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        border: Border.all(color: AppColors.outlineVariant),
                        borderRadius: AppRadius.lg,
                      ),
                      position: DecorationPosition.foreground,
                      child: ClipRRect(
                        borderRadius: AppRadius.lg,
                        child: RepaintBoundary(
                          key: _canvasKey,
                          child: ShareCanvas(
                            card: widget.card,
                            heading: _heading,
                            settings: settings,
                            theme: _theme,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              _targets,
            ],
          ),
        ),
      ),
    );
  }

  Widget get _targets {
    Widget target(
      IconData icon,
      String label,
      Future<void> Function() action, {
      bool isPrimary = false,
    }) {
      return Expanded(
        child: ShareTargetButton(
          icon: icon,
          label: label,
          isPrimary: isPrimary,
          onTap: _isBusy ? null : action,
        ),
      );
    }

    // WhatsApp and Instagram are reached through the system share sheet.
    return Row(
      spacing: AppSpacing.xs,
      children: [
        target(Icons.chat_outlined, 'WhatsApp', _share, isPrimary: true),
        target(Icons.photo_camera_outlined, 'Instagram', _share),
        target(Icons.download_outlined, 'Save Image', _save),
        target(Icons.copy_outlined, 'Copy Text', _copy),
      ],
    );
  }
}
