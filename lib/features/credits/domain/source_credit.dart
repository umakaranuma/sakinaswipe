import 'package:flutter/foundation.dart';

/// Where a bundled or downloaded work comes from, and what its terms require
/// the app to show.
@immutable
class SourceCredit {
  const SourceCredit({
    required this.title,
    required this.notice,
    this.links = const [],
  });

  final String title;
  final String notice;
  final List<String> links;

  /// The notice followed by its links, for plain-text surfaces.
  String get fullText => [notice, ...links].join('\n\n');
}
