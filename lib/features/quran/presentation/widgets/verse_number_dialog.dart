import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:sakina_swipe/core/theme/app_typography.dart';

/// Asks which verse of a surah with [last] verses to jump to.
Future<int?> askVerseNumber(BuildContext context, {required int last}) =>
    showDialog<int>(
      context: context,
      builder: (_) => _VerseNumberDialog(last: last),
    );

class _VerseNumberDialog extends StatefulWidget {
  const _VerseNumberDialog({required this.last});

  final int last;

  @override
  State<_VerseNumberDialog> createState() => _VerseNumberDialogState();
}

class _VerseNumberDialogState extends State<_VerseNumberDialog> {
  String _input = '';

  int? get _verse {
    final number = int.tryParse(_input);
    return number != null && number >= 1 && number <= widget.last
        ? number
        : null;
  }

  void _submit() {
    if (_verse case final verse?) Navigator.of(context).pop(verse);
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Go to verse', style: AppTypography.titleMd),
      content: TextField(
        autofocus: true,
        keyboardType: TextInputType.number,
        inputFormatters: [FilteringTextInputFormatter.digitsOnly],
        decoration: InputDecoration(hintText: '1 – ${widget.last}'),
        onChanged: (value) => setState(() => _input = value),
        onSubmitted: (_) => _submit(),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        TextButton(
          onPressed: _verse == null ? null : _submit,
          child: const Text('Go'),
        ),
      ],
    );
  }
}
