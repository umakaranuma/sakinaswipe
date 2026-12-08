import 'dart:async';

import 'package:flutter/material.dart';

/// "Resend code", which waits out the server's limit on emails before it can
/// be pressed again.
class ResendCodeButton extends StatefulWidget {
  const ResendCodeButton({
    required this.onResend,
    this.cooldown = const Duration(seconds: 60),
    super.key,
  });

  final Future<void> Function() onResend;
  final Duration cooldown;

  @override
  State<ResendCodeButton> createState() => _ResendCodeButtonState();
}

class _ResendCodeButtonState extends State<ResendCodeButton> {
  Timer? _timer;
  late int _secondsLeft = widget.cooldown.inSeconds;

  @override
  void initState() {
    super.initState();
    _startCountdown();
  }

  void _startCountdown() {
    _secondsLeft = widget.cooldown.inSeconds;
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      setState(() => _secondsLeft--);
      if (_secondsLeft <= 0) timer.cancel();
    });
  }

  Future<void> _resend() async {
    _startCountdown();
    await widget.onResend();
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isWaiting = _secondsLeft > 0;
    return TextButton(
      onPressed: isWaiting ? null : _resend,
      child: Text(
        isWaiting ? 'Resend code in ${_secondsLeft}s' : 'Resend code',
      ),
    );
  }
}
