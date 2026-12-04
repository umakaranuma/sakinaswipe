import 'package:flutter/widgets.dart';

/// Lets a long, scrollable card inside a vertical `PageView` still turn pages:
/// dragging past either end of the text moves to the neighbouring card.
class OverscrollPageHandoff extends StatefulWidget {
  const OverscrollPageHandoff({
    required this.child,
    required this.onNext,
    required this.onPrevious,
    super.key,
  });

  final Widget child;
  final VoidCallback onNext;
  final VoidCallback onPrevious;

  @override
  State<OverscrollPageHandoff> createState() => _OverscrollPageHandoffState();
}

class _OverscrollPageHandoffState extends State<OverscrollPageHandoff> {
  static const _threshold = 48.0;

  double _overscroll = 0;

  bool _onNotification(ScrollNotification notification) {
    switch (notification) {
      case ScrollStartNotification():
        _overscroll = 0;
      case OverscrollNotification(:final overscroll, :final dragDetails)
          when dragDetails != null:
        _overscroll += overscroll;
      case ScrollEndNotification():
        if (_overscroll > _threshold) widget.onNext();
        if (_overscroll < -_threshold) widget.onPrevious();
        _overscroll = 0;
      default:
    }
    return false;
  }

  @override
  Widget build(BuildContext context) {
    return NotificationListener<ScrollNotification>(
      onNotification: _onNotification,
      child: widget.child,
    );
  }
}
