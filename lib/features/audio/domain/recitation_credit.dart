import 'package:sakina_swipe/features/credits/domain/source_credit.dart';

/// The attribution that the recitations' licence (CC BY 4.0) requires the app
/// to show. Keep it in step with `tool/recitations.json`.
abstract final class RecitationCredit {
  static const line = 'Recitation by Muhammad Jumah for OpenDua · CC BY 4.0';

  static const source = SourceCredit(
    subject: CreditSubject.recitation,
    title: 'Recitations',
    provider: 'Muhammad Jumah for OpenDua',
    licence: 'CC BY 4.0',
    summary:
        'The audio you can play and download. Some recordings are excerpts, '
        'cut to match the text shown.',
    notice:
        'Recitation by Muhammad Jumah for OpenDua.\n\n'
        'Licensed under Creative Commons Attribution 4.0 International '
        '(CC BY 4.0). Some recordings are excerpts, cut from longer '
        'recordings to match the text shown.',
    links: [
      SourceLink('OpenDua audio licence', 'https://opendua.org/licence/audio'),
      SourceLink(
        'Licence terms',
        'https://creativecommons.org/licenses/by/4.0/',
      ),
    ],
  );
}
