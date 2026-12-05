import 'package:flutter/material.dart';
import 'package:sakina_swipe/core/theme/app_spacing.dart';
import 'package:sakina_swipe/core/widgets/app_buttons.dart';
import 'package:sakina_swipe/features/credits/presentation/credit_footer.dart';
import 'package:sakina_swipe/features/quran/domain/quran.dart';
import 'package:sakina_swipe/features/quran/domain/quran_credit.dart';
import 'package:sakina_swipe/features/quran/domain/surah.dart';

/// End of a surah: on to its neighbours, and where the text comes from.
class SurahFooter extends StatelessWidget {
  const SurahFooter({
    required this.quran,
    required this.surah,
    required this.onOpen,
    super.key,
  });

  final Quran quran;
  final Surah surah;

  /// Called with the number of the surah to read next.
  final ValueChanged<int> onOpen;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        const SizedBox(height: AppSpacing.sm),
        Wrap(
          alignment: WrapAlignment.center,
          spacing: AppSpacing.xs,
          children: [
            if (surah.number > 1) _button(Icons.arrow_back, surah.number - 1),
            if (surah.number < quran.surahs.length)
              _button(Icons.arrow_forward, surah.number + 1),
          ],
        ),
        const CreditFooter(line: quranCreditLine),
      ],
    );
  }

  Widget _button(IconData icon, int number) => PillButton(
    icon: icon,
    label: quran.surah(number).name,
    isTonal: true,
    onPressed: () => onOpen(number),
  );
}
