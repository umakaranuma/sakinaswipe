import 'package:sakina_swipe/features/sync/data/cloud_store.dart';
import 'package:sakina_swipe/features/sync/domain/sync_row.dart';
import 'package:sakina_swipe/features/sync/domain/sync_section.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// The tables of `supabase/schema.sql`. Row level security already limits each
/// call to the signed-in user; the owner is named as well.
class SupabaseCloudStore implements CloudStore {
  const SupabaseCloudStore(this._client);

  static const _owner = 'user_id';

  final SupabaseClient _client;

  @override
  Future<List<SyncRow>> fetch(SyncSection section, String userId) {
    var query = _client
        .from(section.table)
        .select(section.columns.join(','))
        .eq(_owner, userId);
    for (final MapEntry(:key, :value) in section.filter.entries) {
      query = query.eq(key, value);
    }
    final key = section.keyColumn;
    // Supabase orders descending unless told otherwise.
    return key == null ? query : query.order(key).limit(section.limit);
  }

  @override
  Future<void> upsert(SyncSection section, String userId, List<SyncRow> rows) {
    return _client.from(section.table).upsert([
      for (final row in rows) {...row, _owner: userId},
    ], onConflict: [_owner, ?section.keyColumn].join(','));
  }

  @override
  Future<void> delete(SyncSection section, String userId, List<SyncRow> rows) {
    final key = section.keyColumn;
    final query = _client.from(section.table).delete().eq(_owner, userId);
    return key == null
        ? query
        : query.inFilter(key, [for (final row in rows) row[key]]);
  }
}
