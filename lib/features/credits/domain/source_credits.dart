import 'package:sakina_swipe/features/audio/domain/recitation_credit.dart';
import 'package:sakina_swipe/features/credits/domain/source_credit.dart';
import 'package:sakina_swipe/features/duas/domain/dua_credit.dart';
import 'package:sakina_swipe/features/quran/domain/quran_credit.dart';

/// Every credit the app has to show.
const sourceCredits = <SourceCredit>[
  quranArabicCredit,
  quranTranslationCredit,
  duaBookCredit,
  RecitationCredit.source,
];
