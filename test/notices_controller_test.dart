import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:notice101/features/notices/domain/notice.dart';
import 'package:notice101/features/notices/domain/notices_repository.dart';
import 'package:notice101/features/notices/presentation/notices_controller.dart';

void main() {
  test(
    'single read is optimistic and rolls back after a failed save',
    () async {
      final repository = _ControlledRepository();
      final container = ProviderContainer(
        overrides: [noticesRepositoryProvider.overrideWithValue(repository)],
      );
      addTearDown(container.dispose);
      await container.read(noticesControllerProvider.future);
      final notice = repository.notices.firstWhere((item) => item.id == '3');

      final action = container
          .read(noticesControllerProvider.notifier)
          .toggleNotice(notice);
      expect(container.read(noticesControllerProvider).value!.unreadCount, 1);
      repository.pendingSave!.completeError(StateError('failed'));

      expect(await action, isTrue);
      expect(container.read(noticesControllerProvider).value!.unreadCount, 2);
    },
  );

  test('mark all read rolls back the full collection on failure', () async {
    final repository = _ControlledRepository()..failAll = true;
    final container = ProviderContainer(
      overrides: [noticesRepositoryProvider.overrideWithValue(repository)],
    );
    addTearDown(container.dispose);
    await container.read(noticesControllerProvider.future);

    final failed = await container
        .read(noticesControllerProvider.notifier)
        .markAllRead();

    expect(failed, isTrue);
    expect(container.read(noticesControllerProvider).value!.unreadCount, 2);
  });
}

class _ControlledRepository implements NoticesRepository {
  final List<Notice> notices = <Notice>[
    _notice('1', true),
    _notice('2', false),
    _notice('3', false),
  ];
  Completer<void>? pendingSave;
  bool failAll = false;

  @override
  Future<List<Notice>> fetchNotices() async => notices;

  @override
  Future<void> markRead(String id) {
    pendingSave = Completer<void>();
    return pendingSave!.future;
  }

  @override
  Future<void> markAllRead() async {
    if (failAll) throw StateError('failed');
  }

  @override
  void failNextLoad() {}

  @override
  void failNextSave() {}

  @override
  void setEmptyMode(bool enabled) {}
}

Notice _notice(String id, bool isRead) => Notice(
  id: id,
  category: 'classes',
  titleEn: 'Notice $id',
  titleBn: 'নোটিশ $id',
  bodyEn: '',
  bodyBn: '',
  publishedAt: '9:00 AM',
  isRead: isRead,
);
