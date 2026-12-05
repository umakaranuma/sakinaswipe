/// A text as readers see it: the Arabic and the layers that explain it.
abstract interface class LayeredText {
  String get arabic;
  String? get transliteration;
  String get translation;
}
