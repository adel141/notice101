import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../domain/notice.dart';
import '../domain/notices_repository.dart';
import '../domain/notices_state.dart';

part 'notices_controller.g.dart';

@riverpod
class NoticesController extends _$NoticesController {
  NoticesRepository get _repository => ref.read(noticesRepositoryProvider);

  @override
  Future<NoticesState> build() async =>
      NoticesState(notices: await _repository.fetchNotices());

  void setFilter(NoticeFilter filter) {
    final current = state.value;
    if (current != null) state = AsyncData(current.copyWith(filter: filter));
  }

  Future<bool> toggleNotice(Notice notice) async {
    final current = state.value;
    if (current == null ||
        current.savingAll ||
        current.savingIds.contains(notice.id)) {
      return false;
    }
    final wasUnread = !notice.isRead;
    final expandedId = current.expandedNoticeId == notice.id ? null : notice.id;
    if (!wasUnread) {
      state = AsyncData(current.copyWith(expandedNoticeId: expandedId));
      return false;
    }
    state = AsyncData(
      current.copyWith(
        expandedNoticeId: expandedId,
        savingIds: <String>{...current.savingIds, notice.id},
        notices: current.notices
            .map(
              (item) =>
                  item.id == notice.id ? item.copyWith(isRead: true) : item,
            )
            .toList(growable: false),
      ),
    );
    return _persistRead(notice.id);
  }

  Future<bool> retryMarkRead(Notice notice) async {
    final current = state.value;
    if (current == null ||
        current.savingAll ||
        current.savingIds.contains(notice.id)) {
      return false;
    }
    state = AsyncData(
      current.copyWith(
        savingIds: <String>{...current.savingIds, notice.id},
        notices: current.notices
            .map(
              (item) =>
                  item.id == notice.id ? item.copyWith(isRead: true) : item,
            )
            .toList(growable: false),
      ),
    );
    return _persistRead(notice.id);
  }

  Future<bool> _persistRead(String id) async {
    try {
      await _repository.markRead(id);
      _finishSingleSave(id);
      return false;
    } catch (_) {
      final latest = state.value;
      if (latest != null) {
        state = AsyncData(
          latest.copyWith(
            savingIds: <String>{...latest.savingIds}..remove(id),
            notices: latest.notices
                .map(
                  (item) => item.id == id ? item.copyWith(isRead: false) : item,
                )
                .toList(growable: false),
          ),
        );
      }
      return true;
    }
  }

  void _finishSingleSave(String id) {
    final latest = state.value;
    if (latest == null) return;
    state = AsyncData(
      latest.copyWith(savingIds: <String>{...latest.savingIds}..remove(id)),
    );
  }

  Future<bool> markAllRead() async {
    final current = state.value;
    if (current == null || current.savingAll || current.savingIds.isNotEmpty) {
      return false;
    }
    final original = current.notices;
    state = AsyncData(
      current.copyWith(
        savingAll: true,
        notices: original
            .map((notice) => notice.copyWith(isRead: true))
            .toList(growable: false),
      ),
    );
    try {
      await _repository.markAllRead();
      final latest = state.value;
      if (latest != null) state = AsyncData(latest.copyWith(savingAll: false));
      return false;
    } catch (_) {
      final latest = state.value;
      if (latest != null) {
        state = AsyncData(latest.copyWith(savingAll: false, notices: original));
      }
      return true;
    }
  }

  Future<bool> refresh() async {
    final current = state.value;
    if (current == null || current.refreshing) return false;
    state = AsyncData(current.copyWith(refreshing: true));
    try {
      final notices = await _repository.fetchNotices();
      final latest = state.value;
      if (latest != null) {
        state = AsyncData(latest.copyWith(notices: notices, refreshing: false));
      }
      return false;
    } catch (_) {
      final latest = state.value;
      if (latest != null) state = AsyncData(latest.copyWith(refreshing: false));
      return true;
    }
  }

  Future<void> retryLoad() async {
    state = const AsyncLoading<NoticesState>();
    state = await AsyncValue.guard(build);
  }

  void failNextLoad() => _repository.failNextLoad();
  void failNextSave() => _repository.failNextSave();
  void setEmptyMode(bool enabled) => _repository.setEmptyMode(enabled);
}
