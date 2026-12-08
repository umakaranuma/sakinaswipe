import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:sakina_swipe/core/theme/app_spacing.dart';
import 'package:sakina_swipe/core/widgets/app_buttons.dart';
import 'package:sakina_swipe/core/widgets/app_sheet.dart';

/// Asks which verse of a surah with [last] verses to jump to.
Future<int?> askVerseNumber(BuildContext context, {required int last}) =>
    showAppSheet<int>(context, builder: (_) => _VerseNumberSheet(last: last));

class _VerseNumberSheet extends StatefulWidget {
  const _VerseNumberSheet({required this.last});

  final int last;

  @override
  State<_VerseNumberSheet> createState() => _VerseNumberSheetState();
}

class _VerseNumberSheetState extends State<_VerseNumberSheet> {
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
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SheetHeader(title: 'Go to verse'),
        TextField(
          autofocus: true,
          textAlign: TextAlign.center,
          keyboardType: TextInputType.number,
          inputFormatters: [FilteringTextInputFormatter.digitsOnly],
          decoration: InputDecoration(
            hintText: '1 – ${widget.last}',
            border: const OutlineInputBorder(borderRadius: AppRadius.md),
          ),
          onChanged: (value) => setState(() => _input = value),
          onSubmitted: (_) => _submit(),
        ),
        const SizedBox(height: AppSpacing.md),
        PrimaryButton(label: 'Go', onPressed: _verse == null ? null : _submit),
      ],
    );
  }
}
