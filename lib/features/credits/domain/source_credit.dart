import 'package:flutter/foundation.dart';

/// What a credited work gives the app.
enum CreditSubject { arabicText, translation, duas, recitation }

/// A page behind a credit, such as the publisher's site or the licence.
@immutable
class SourceLink {
  const SourceLink(this.label, this.url);

  final String label;
  final String url;

  /// The url as people read it, e.g. `tanzil.net/updates`.
  String get address =>
      url.replaceFirst('https://', '').replaceFirst(RegExp(r'/$'), '');
}

/// Where a bundled or downloaded work comes from, and what its terms require
/// the app to show.
@immutable
class SourceCredit {
  const SourceCredit({
    required this.subject,
    required this.title,
    required this.provider,
    required this.licence,
    required this.summary,
    required this.notice,
    this.links = const [],
  });

  final CreditSubject subject;
  final String title;
  final String provider;

  /// Short name of the terms, e.g. `CC BY 4.0`.
  final String licence;

  /// What the work is, in the app's own words.
  final String summary;

  /// The full credit, in the wording the terms ask for.
  final String notice;
  final List<SourceLink> links;
}
