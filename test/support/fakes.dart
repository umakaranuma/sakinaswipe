import 'dart:async';
import 'dart:ui';

import 'package:flutter/foundation.dart';
import 'package:sakina_swipe/features/audio/data/recitation_cache.dart';
import 'package:sakina_swipe/features/audio/data/recitation_player.dart';
import 'package:sakina_swipe/features/auth/data/auth_service.dart';
import 'package:sakina_swipe/features/auth/domain/account.dart';
import 'package:sakina_swipe/features/auth/domain/auth_problem.dart';
import 'package:sakina_swipe/features/credits/data/link_opener.dart';
import 'package:sakina_swipe/features/daily_widget/data/home_widget_gateway.dart';
import 'package:sakina_swipe/features/daily_widget/domain/widget_entry.dart';
import 'package:sakina_swipe/features/duas/data/dua_book_repository.dart';
import 'package:sakina_swipe/features/duas/domain/dua_book.dart';
import 'package:sakina_swipe/features/quran/data/quran_repository.dart';
import 'package:sakina_swipe/features/quran/domain/quran.dart';
import 'package:sakina_swipe/features/reminders/data/reminder_scheduler.dart';
import 'package:sakina_swipe/features/reminders/domain/daily_notification.dart';
import 'package:sakina_swipe/features/share/data/share_gateway.dart';
import 'package:sakina_swipe/features/subscription/domain/feature_access.dart';
import 'package:sakina_swipe/features/subscription/domain/pro_feature.dart';

class FakeRecitationPlayer implements RecitationPlayer {
  final playing = StreamController<bool>.broadcast(sync: true);
  final completion = StreamController<void>.broadcast(sync: true);
  final log = <String>[];
  Exception? openError;

  @override
  Stream<Duration> get positionStream => const Stream.empty();

  @override
  Stream<bool> get playingStream => playing.stream;

  @override
  Stream<void> get completionStream => completion.stream;

  @override
  Stream<Object> get errorStream => const Stream.empty();

  @override
  Future<Duration?> open(String path) async {
    if (openError case final error?) throw error;
    log.add('open $path');
    return const Duration(seconds: 18);
  }

  @override
  Future<void> play() async => log.add('play');

  @override
  Future<void> pause() async => log.add('pause');

  @override
  Future<void> stop() async => log.add('stop');

  @override
  Future<void> dispose() async {
    await playing.close();
    await completion.close();
  }
}

class FakeRecitationCache implements RecitationCache {
  static const fileSize = 200 * 1024;

  final evicted = <Uri>[];
  Exception? fetchError;

  /// Sizes of the files that count as downloaded.
  final stored = <Uri, int>{};

  /// When set, downloads wait until the test completes the matching entry.
  Map<Uri, Completer<String>>? pending;

  @override
  Future<String> fetch(Uri url) {
    if (fetchError case final error?) return Future.error(error);
    final waiting = pending;
    if (waiting == null) {
      stored[url] = fileSize;
      return Future.value('/cache${url.path}');
    }
    return (waiting[url] = Completer<String>()).future.then((path) {
      stored[url] = fileSize;
      return path;
    });
  }

  @override
  Future<int?> sizeOf(Uri url) async => stored[url];

  @override
  Future<void> evict(Uri url) async {
    evicted.add(url);
    stored.remove(url);
  }

  @override
  Future<void> clear() async => stored.clear();
}

class FakeReminderScheduler implements ReminderScheduler {
  bool permissionGranted = true;
  final applied = <DailyNotification>[];

  @override
  Future<bool> requestPermission() async => permissionGranted;

  @override
  Future<void> apply(DailyNotification notification) async =>
      applied.add(notification);
}

class FakeShareGateway implements ShareGateway {
  final copied = <String>[];

  /// Names of the images shared and saved.
  final shared = <String>[];
  final saved = <String>[];
  final sharedTexts = <String>[];
  bool storageGranted = true;

  @override
  Future<void> shareImage(
    Uint8List png, {
    required String name,
    required Rect origin,
  }) async => shared.add(name);

  @override
  Future<void> shareText(String text, {required Rect origin}) async =>
      sharedTexts.add(text);

  @override
  Future<String?> saveImage(Uint8List png, {required String name}) async {
    if (!storageGranted) return null;
    saved.add(name);
    return 'Downloads/Sakina Swipe';
  }

  @override
  Future<void> copyText(String text) async => copied.add(text);
}

class FakeQuranRepository implements QuranRepository {
  FakeQuranRepository(this.quran);

  final Quran quran;

  @override
  Future<Quran> load() => Future.value(quran);
}

class FakeDuaBookRepository implements DuaBookRepository {
  FakeDuaBookRepository(this.book);

  final DuaBook book;

  @override
  Future<DuaBook> load() => Future.value(book);
}

/// Accounts kept in memory. The emailed code is always [code].
class FakeAuthService implements AuthService {
  FakeAuthService({Account? signedIn}) : _account = ValueNotifier(signedIn);

  static const code = '123456';
  static const defaultAccount = Account(id: 'user-1', email: 'reader@test.dev');

  final ValueNotifier<Account?> _account;

  /// Email to password, for the people who finished creating an account.
  final passwords = <String, String>{};
  final sentCodes = <(String, CodePurpose)>[];
  var deleted = false;

  /// Makes the next step fail with this problem.
  AuthProblem? failNext;

  @override
  bool get isAvailable => true;

  @override
  ValueListenable<Account?> get account => _account;

  /// Signs in to a known account without going through the screens.
  void signInAs(Account account) => _account.value = account;

  void _maybeFail() {
    if (failNext case final problem?) {
      failNext = null;
      throw AuthFailure(problem);
    }
  }

  @override
  Future<void> sendCode(String email, CodePurpose purpose) async {
    _maybeFail();
    sentCodes.add((email, purpose));
  }

  @override
  Future<void> verifyCode(
    String email,
    String code,
    CodePurpose purpose,
  ) async {
    _maybeFail();
    if (code != FakeAuthService.code) {
      throw const AuthFailure(AuthProblem.invalidCode);
    }
    _account.value = Account(id: 'user-$email', email: email);
  }

  @override
  Future<void> setPassword(String password) async {
    _maybeFail();
    passwords[_account.value!.email] = password;
  }

  @override
  Future<void> signIn(String email, String password) async {
    _maybeFail();
    if (passwords[email] != password) {
      throw const AuthFailure(AuthProblem.invalidCredentials);
    }
    _account.value = Account(id: 'user-$email', email: email);
  }

  @override
  Future<void> signOut() async => _account.value = null;

  @override
  Future<void> deleteAccount() async {
    _maybeFail();
    deleted = true;
    passwords.remove(_account.value?.email);
    _account.value = null;
  }
}

class FakeLinkOpener implements LinkOpener {
  final opened = <String>[];

  @override
  Future<bool> open(String url) async {
    opened.add(url);
    return true;
  }
}

/// Stands in for Flutter's licence registry, which reads real assets.
Stream<LicenseEntry> fakeLicences() => Stream.fromIterable(const [
  LicenseEntryWithLineBreaks(['provider'], 'MIT License\n\nProvider terms.'),
  LicenseEntryWithLineBreaks(['Lato'], 'SIL Open Font License\n\nFont terms.'),
  LicenseEntryWithLineBreaks(['async', 'provider'], 'BSD terms.'),
]);

class FakeFeatureAccess extends ChangeNotifier implements FeatureAccess {
  var _isUnlocked = false;

  set isUnlocked(bool value) {
    _isUnlocked = value;
    notifyListeners();
  }

  @override
  bool allows(ProFeature feature) => _isUnlocked;
}

class FakeHomeWidgetGateway implements HomeWidgetGateway {
  final updates = <({bool isUnlocked, int entries})>[];

  @override
  Future<void> update({
    required bool isUnlocked,
    required List<WidgetEntry> entries,
    DateTime? lockAt,
  }) async {
    updates.add((isUnlocked: isUnlocked, entries: entries.length));
  }

  @override
  Future<bool> pin() async => false;
}
