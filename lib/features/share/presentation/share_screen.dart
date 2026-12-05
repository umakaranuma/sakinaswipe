import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:sakina_swipe/core/config/app_config.dart';
import 'package:sakina_swipe/core/theme/app_shadows.dart';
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

enum _Export { shareImage, download, shareText, copyText }

/// Renders a card as a watermarked image, to share or keep.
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

  /// The export in progress, if any.
  _Export? _running;

  ShareGateway get _gateway => context.read<ShareGateway>();

  /// A new name for every export, so downloads never overwrite each other.
  String get _fileName =>
      'sakina_${widget.card.id}_${DateTime.now().millisecondsSinceEpoch}';

  Rect get _origin {
    final box = context.findRenderObject()! as RenderBox;
    return box.localToGlobal(Offset.zero) & box.size;
  }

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

  Future<void> _shareImage() => _guard(_Export.shareImage, () async {
    final gateway = _gateway;
    final origin = _origin;
    final name = _fileName;
    await gateway.shareImage(await _renderPng(), name: name, origin: origin);
  });

  Future<void> _download() => _guard(_Export.download, () async {
    final gateway = _gateway;
    final name = _fileName;
    final place = await gateway.saveImage(await _renderPng(), name: name);
    if (!mounted) return;
    showMessage(
      context,
      place == null
          ? 'Allow storage access to save images.'
          : 'Saved to $place.',
    );
  });

  Future<void> _shareText() => _guard(_Export.shareText, () async {
    await _gateway.shareText(
      '${widget.card.shareText}\n\nShared from ${AppConfig.appName}',
      origin: _origin,
    );
  });

  Future<void> _copyText() => _guard(_Export.copyText, () async {
    await _gateway.copyText(widget.card.shareText);
    if (!mounted) return;
    showMessage(context, 'Copied.');
  });

  /// Runs one export at a time and reports failures.
  Future<void> _guard(_Export export, Future<void> Function() action) async {
    if (_running != null) return;
    setState(() => _running = export);
    try {
      await action();
    } on Exception catch (error) {
      debugPrint('Export of ${widget.card.id} failed: $error');
      if (mounted) showMessage(context, 'That did not work. Please try again.');
    } finally {
      if (mounted) setState(() => _running = null);
    }
  }

  @override
  Widget build(BuildContext context) {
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
            spacing: AppSpacing.sm,
            children: [
              ReadingThemePicker(
                selected: _theme,
                onSelected: (theme) => setState(() => _theme = theme),
              ),
              Expanded(child: _preview),
              PrimaryButton(
                label: 'Share Image',
                icon: Icons.ios_share,
                isBusy: _running == _Export.shareImage,
                onPressed: _shareImage,
              ),
              _secondaryActions,
            ],
          ),
        ),
      ),
    );
  }

  /// Exactly what will be exported, scaled to fit.
  Widget get _preview {
    final settings = context.watch<SettingsController>().settings;

    return Center(
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: DecoratedBox(
          decoration: const BoxDecoration(
            borderRadius: AppRadius.lg,
            boxShadow: AppShadows.raised,
          ),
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
    );
  }

  Widget get _secondaryActions {
    Widget action(
      _Export export,
      IconData icon,
      String label,
      VoidCallback onTap,
    ) {
      return Expanded(
        child: ShareTargetButton(
          icon: icon,
          label: label,
          isBusy: _running == export,
          onTap: _running == null ? onTap : null,
        ),
      );
    }

    return Row(
      spacing: AppSpacing.xs,
      children: [
        action(
          _Export.download,
          Icons.download_outlined,
          'Download',
          _download,
        ),
        action(
          _Export.shareText,
          Icons.send_outlined,
          'Share Text',
          _shareText,
        ),
        action(_Export.copyText, Icons.copy_outlined, 'Copy Text', _copyText),
      ],
    );
  }
}
