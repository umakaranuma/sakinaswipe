import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:sakina_swipe/features/auth/domain/account.dart';
import 'package:sakina_swipe/features/sync/data/cloud_store.dart';
import 'package:sakina_swipe/features/sync/data/sync_ledger.dart';
import 'package:sakina_swipe/features/sync/domain/sync_row.dart';
import 'package:sakina_swipe/features/sync/domain/sync_section.dart';

enum SyncStatus { idle, syncing, failed }

/// Keeps the signed-in user's data the same on this device and in the cloud.
/// The app always works from the device; this runs behind it.
class SyncController extends ChangeNotifier {
  SyncController({
    required this._accounts,
    required this._store,
    required this._ledger,
    required this._sections,
    this._delay = const Duration(seconds: 3),
    this._clock = DateTime.now,
  });

  final ValueListenable<Account?> _accounts;

  /// `null` when this build has no cloud.
  final CloudStore? _store;
  final SyncLedger _ledger;
  final List<SyncSection> _sections;

  /// How long changes are gathered before they are sent.
  final Duration _delay;
  final DateTime Function() _clock;

  SyncStatus _status = SyncStatus.idle;
  Future<bool>? _running;
  Timer? _pending;
  bool _isAskedAgain = false;
  bool _isWriting = false;

  bool get isAvailable => _store != null;
  SyncStatus get status => _status;
  DateTime? get lastSyncedAt => _ledger.lastSyncedAt;

  /// Syncs now, and from here on whenever the account or the data changes.
  void start() {
    _accounts.addListener(_onAccountChanged);
    for (final section in _sections) {
      section.changes.addListener(_onDataChanged);
    }
    unawaited(syncNow());
  }

  /// Whether the device and the account agree afterwards.
  Future<bool> syncNow() {
    _pending?.cancel();
    if (_store == null || _accounts.value == null) return Future.value(false);
    if (_running case final running?) {
      _isAskedAgain = true;
      return running;
    }
    return _running = _run().whenComplete(() => _running = null);
  }

  /// Removes the user's data from this device. Call only once it is safely in
  /// the account, or the account is gone.
  Future<void> forget() async {
    _pending?.cancel();
    // A run still under way must not write over what is cleared here.
    await _running;
    await _wipe();
    _setStatus(SyncStatus.idle);
  }

  void _onAccountChanged() => unawaited(syncNow());

  void _onDataChanged() {
    // What sync itself writes is not news.
    if (_isWriting || _store == null || _accounts.value == null) return;
    _pending?.cancel();
    _pending = Timer(_delay, () => unawaited(syncNow()));
  }

  Future<bool> _run() async {
    _setStatus(SyncStatus.syncing);
    try {
      do {
        _isAskedAgain = false;
        final userId = _accounts.value?.id;
        if (userId == null) break;
        await _claimDevice(userId);
        for (final section in _sections) {
          await _syncSection(section, userId);
        }
        if (_accounts.value?.id == userId) {
          await _ledger.markSynced(_clock());
        }
      } while (_isAskedAgain);
      _setStatus(SyncStatus.idle);
      return true;
    } on Object catch (error) {
      debugPrint('Sync failed: $error');
      _setStatus(SyncStatus.failed);
      return false;
    }
  }

  /// One person's data must never be sent to another person's account.
  Future<void> _claimDevice(String userId) async {
    final owner = _ledger.owner;
    if (owner == userId) return;
    if (owner != null) await _wipe();
    await _ledger.setOwner(userId);
  }

  /// Empties the device and the ledger.
  ///
  /// What was agreed is forgotten first: should the app stop halfway, an empty
  /// device must never pass for one where the user deleted everything.
  Future<void> _wipe() async {
    for (final section in _sections) {
      await _ledger.forgetBase(section.table);
    }
    // In order, so that records made from others are cleared last.
    await _quietly(() async {
      for (final section in _sections) {
        await section.clear();
      }
    });
    await _ledger.clear();
  }

  Future<void> _syncSection(SyncSection section, String userId) async {
    final store = _store!;
    Map<String, SyncRow> byKey(List<SyncRow> rows) => {
      for (final row in rows)
        if (section.includes(row)) section.keyOf(row): row,
    };

    final remote = byKey(await store.fetch(section, userId));
    // Signed out, or someone else signed in, while waiting.
    if (_accounts.value?.id != userId) return;

    // Read after the wait, so that nothing done during it is overwritten.
    final local = byKey(section.read());
    final agreed = _ledger.baseOf(section.table);
    final base = byKey(agreed ?? const []);
    final result = <String, SyncRow>{
      for (final key in {...local.keys, ...remote.keys, ...base.keys})
        key: ?section.resolve(
          base: base[key],
          local: local[key],
          remote: remote[key],
          isFirstSync: agreed == null,
        ),
    };

    final isLocalStale =
        result.length != local.length ||
        result.entries.any((e) => !isSameRow(e.value, local[e.key]));
    if (isLocalStale) {
      await _quietly(() => section.write(result.values.toList()));
    }

    final changed = [
      for (final MapEntry(:key, :value) in result.entries)
        if (!isSameRow(value, remote[key])) value,
    ];
    final removed = [
      for (final MapEntry(:key, :value) in remote.entries)
        if (!result.containsKey(key)) value,
    ];
    if (changed.isNotEmpty) await store.upsert(section, userId, changed);
    if (removed.isNotEmpty) await store.delete(section, userId, removed);
    await _ledger.saveBase(section.table, result.values.toList());
  }

  Future<void> _quietly(Future<void> Function() write) async {
    _isWriting = true;
    try {
      await write();
    } finally {
      _isWriting = false;
    }
  }

  void _setStatus(SyncStatus status) {
    _status = status;
    notifyListeners();
  }

  @override
  void dispose() {
    _pending?.cancel();
    _accounts.removeListener(_onAccountChanged);
    for (final section in _sections) {
      section.changes.removeListener(_onDataChanged);
    }
    super.dispose();
  }
}
