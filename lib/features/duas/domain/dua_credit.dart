import 'package:sakina_swipe/features/credits/domain/source_credit.dart';

/// OpenDua's data licence requires this string word for word, the licence with
/// a link, and credit to the collection. Keep it in step with
/// `tool/build_library.py`.
const duaBookAttribution =
    'OpenDua dataset v0.0.4 (https://opendua.org), by Ihsan Labs at the Human '
    "Development Fund. Based on Hisn al-Muslim by Sa'id ibn Ali ibn Wahf "
    'al-Qahtani. OpenDua editorial text, dataset structure and the recitation '
    'by Muhammad Jumah are licensed CC BY 4.0. OpenDua makes no ownership '
    'claim over the underlying religious texts.';

const duaBookCredit = SourceCredit(
  subject: CreditSubject.duas,
  title: 'Duas (Hisn al-Muslim)',
  provider: 'OpenDua, by Ihsan Labs',
  licence: 'CC BY 4.0',
  summary:
      "The Hisn al-Muslim collection by Sa'id al-Qahtani, with OpenDua's "
      'translation and transliteration.',
  notice:
      '$duaBookAttribution\n\n'
      'The data is arranged differently in this app; the text itself is '
      'unchanged.',
  links: [
    SourceLink('OpenDua data licence', 'https://opendua.org/licence/data'),
    SourceLink('Licence terms', 'https://creativecommons.org/licenses/by/4.0/'),
  ],
);

/// The credit shown under the book's pages.
const duaCreditLine =
    'Hisn al-Muslim · Translation and transliteration: OpenDua, CC BY 4.0';
