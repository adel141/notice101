import 'package:flutter_test/flutter_test.dart';
import 'package:notice101/core/storage/read_state_storage.dart';
import 'package:notice101/features/notices/data/mock_notices_repository.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() async => SharedPreferences.setMockInitialValues(<String, Object>{}));

  test('read state is saved and returned by the next load', () async {
    final storage = PreferencesReadStateStorage();
    final repository = MockNoticesRepository(storage, delay: Duration.zero);

    final first = await repository.fetchNotices();
    expect(first, hasLength(5));
    expect(first.where((notice) => !notice.isRead), hasLength(2));

    await repository.markRead('notice_003');
    final reloaded = await MockNoticesRepository(
      storage,
      delay: Duration.zero,
    ).fetchNotices();
    expect(
      reloaded.singleWhere((notice) => notice.id == 'notice_003').isRead,
      isTrue,
    );
  });

  test('empty mode is reversible and a load failure is one-shot', () async {
    final repository = MockNoticesRepository(
      PreferencesReadStateStorage(),
      delay: Duration.zero,
    );

    repository.setEmptyMode(true);
    expect(await repository.fetchNotices(), isEmpty);
    repository.setEmptyMode(false);
    repository.failNextLoad();
    await expectLater(
      repository.fetchNotices(),
      throwsA(isA<RepositoryFailure>()),
    );
    expect(await repository.fetchNotices(), hasLength(5));
  });

  test(
    'one-shot save failure is controlled and leaves read state unchanged',
    () async {
      final repository = MockNoticesRepository(
        PreferencesReadStateStorage(),
        delay: Duration.zero,
      );
      repository.failNextSave();

      await expectLater(
        repository.markRead('notice_003'),
        throwsA(isA<RepositoryFailure>()),
      );
      final notices = await repository.fetchNotices();
      expect(
        notices.singleWhere((notice) => notice.id == 'notice_003').isRead,
        isFalse,
      );

      await repository.markRead('notice_003');
      expect(
        (await repository.fetchNotices())
            .singleWhere((notice) => notice.id == 'notice_003')
            .isRead,
        isTrue,
      );
    },
  );
}
