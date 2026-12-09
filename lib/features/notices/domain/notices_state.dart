import 'package:freezed_annotation/freezed_annotation.dart';

import 'notice.dart';

part 'notices_state.freezed.dart';

@freezed
abstract class NoticesState with _$NoticesState {
  const factory NoticesState({
    @Default(<Notice>[]) List<Notice> notices,
    @Default(NoticeFilter.all) NoticeFilter filter,
    String? expandedNoticeId,
    @Default(<String>{}) Set<String> savingIds,
    @Default(false) bool savingAll,
    @Default(false) bool refreshing,
  }) = _NoticesState;

  const NoticesState._();

  int get unreadCount => notices.where((notice) => !notice.isRead).length;

  List<Notice> get visibleNotices => notices
      .where((notice) {
        if (filter == NoticeFilter.unread) return !notice.isRead;
        if (filter == NoticeFilter.classes ||
            filter == NoticeFilter.exams ||
            filter == NoticeFilter.general) {
          return notice.category == filter.name;
        }
        return true;
      })
      .toList(growable: false);
}

enum NoticeFilter { all, unread, exams, classes, general }
