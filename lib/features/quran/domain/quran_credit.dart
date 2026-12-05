import 'package:sakina_swipe/features/credits/domain/source_credit.dart';

/// Tanzil's terms require its name and a link to tanzil.net.
const quranArabicCredit = SourceCredit(
  title: 'Quran text (Arabic)',
  notice:
      'Tanzil Quran Text (Uthmani, Version 1.1), Copyright (C) 2007-2026 '
      'Tanzil Project. Licensed under Creative Commons Attribution 3.0. The '
      'text is reproduced unchanged. Surah names and juz divisions are from '
      'Tanzil’s metadata.',
  links: [
    'https://tanzil.net',
    'https://tanzil.net/updates/',
    'https://creativecommons.org/licenses/by/3.0/',
  ],
);

const quranTranslationCredit = SourceCredit(
  title: 'Quran translation (English)',
  notice:
      'The Meaning of the Glorious Koran, translated by Mohammed Marmaduke '
      'Pickthall, first published 1930. Public domain.',
);

/// The two-line credit shown under the Quran's pages.
const quranCreditLine =
    'Arabic text: Tanzil Project (tanzil.net)\n'
    'Translation: M. M. Pickthall';
