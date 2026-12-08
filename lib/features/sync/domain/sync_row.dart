import 'dart:convert';

/// One row of a synced table, without its owner: column name to value.
typedef SyncRow = Map<String, Object?>;

/// Whether two rows hold the same values, whatever order their keys are in.
bool isSameRow(SyncRow? a, SyncRow? b) =>
    jsonEncode(_ordered(a)) == jsonEncode(_ordered(b));

Object? _ordered(Object? value) => switch (value) {
  final Map<String, Object?> map => {
    for (final key in map.keys.toList()..sort()) key: _ordered(map[key]),
  },
  final List<Object?> list => [for (final item in list) _ordered(item)],
  _ => value,
};
