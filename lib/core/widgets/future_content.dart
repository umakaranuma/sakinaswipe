import 'package:flutter/material.dart';
import 'package:sakina_swipe/core/theme/app_spacing.dart';
import 'package:sakina_swipe/core/widgets/app_buttons.dart';
import 'package:sakina_swipe/core/widgets/feedback.dart';

/// Shows content that has to be loaded first, with a retry if that fails.
class FutureContent<T extends Object> extends StatefulWidget {
  const FutureContent({required this.load, required this.builder, super.key});

  final Future<T> Function() load;
  final Widget Function(BuildContext context, T value) builder;

  @override
  State<FutureContent<T>> createState() => _FutureContentState<T>();
}

class _FutureContentState<T extends Object> extends State<FutureContent<T>> {
  late Future<T> _value = widget.load();

  void _retry() => setState(() {
    _value = widget.load();
  });

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<T>(
      future: _value,
      builder: (context, snapshot) {
        if (snapshot.data case final value?) {
          return widget.builder(context, value);
        }
        if (snapshot.hasError) return _failure;
        return const Center(child: CircularProgressIndicator());
      },
    );
  }

  Widget get _failure => Column(
    mainAxisAlignment: MainAxisAlignment.center,
    children: [
      const EmptyState(
        icon: Icons.error_outline,
        title: 'Could not open this',
        message: 'Please try again.',
      ),
      const SizedBox(height: AppSpacing.xs),
      PillButton(label: 'Try again', icon: Icons.refresh, onPressed: _retry),
    ],
  );
}
