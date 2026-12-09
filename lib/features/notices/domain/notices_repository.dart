import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'notice.dart';

abstract interface class NoticesRepository {
  Future<List<Notice>> fetchNotices();
  Future<void> markRead(String id);
  Future<void> markAllRead();
  void failNextLoad();
  void failNextSave();
  void setEmptyMode(bool enabled);
}

final noticesRepositoryProvider = Provider<NoticesRepository>(
  (ref) => throw StateError('NoticesRepository must be provided by the app.'),
);
