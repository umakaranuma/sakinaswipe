import 'package:sakina_swipe/features/credits/domain/source_credit.dart';

/// Tanzil's terms require its name and a link to tanzil.net.
const quranArabicCredit = SourceCredit(
  subject: CreditSubject.arabicText,
  title: 'Quran text (Arabic)',
  provider: 'Tanzil Project',
  licence: 'CC BY 3.0',
  summary:
      'The Quran in Uthmani script, reproduced unchanged. Surah names and juz '
      'divisions come from Tanzil too.',
  notice:
      'Tanzil Quran Text (Uthmani, Version 1.1), Copyright (C) 2007-2026 '
      'Tanzil Project. Licensed under Creative Commons Attribution 3.0. The '
      'text is reproduced unchanged. Surah names and juz divisions are from '
      'Tanzil’s metadata.',
  links: [
    SourceLink('Tanzil website', 'https://tanzil.net'),
    SourceLink('Text updates', 'https://tanzil.net/updates/'),
    SourceLink('Licence terms', 'https://creativecommons.org/licenses/by/3.0/'),
  ],
);

const quranTranslationCredit = SourceCredit(
  subject: CreditSubject.translation,
  title: 'Quran translation (English)',
  provider: 'M. M. Pickthall',
  licence: 'Public domain',
  summary: 'An English rendering of the Quran, first published in 1930.',
  notice:
      'The Meaning of the Glorious Koran, translated by Mohammed Marmaduke '
      'Pickthall, first published 1930. Public domain.',
);

/// The two-line credit shown under the Quran's pages.
const quranCreditLine =
    'Arabic text: Tanzil Project (tanzil.net)\n'
    'Translation: M. M. Pickthall';
