import 'dart:convert';

import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter/services.dart';

import '../domain/notice.dart';
import '../domain/notices_repository.dart';
import '../../../core/storage/read_state_storage.dart';

const mockApiDelay = Duration(seconds: 5);

class MockNoticesRepository implements NoticesRepository {
  MockNoticesRepository(this._storage, {this.delay = mockApiDelay}) {
    _dio = Dio(BaseOptions(baseUrl: 'https://notice.local'))
      ..interceptors.add(
        InterceptorsWrapper(
          onRequest: (options, handler) async {
            try {
              await _delayRequest(options.path);
              final response = await _dispatch(options);
              handler.resolve(
                Response<dynamic>(
                  requestOptions: options,
                  statusCode: 200,
                  data: response,
                ),
              );
            } on MockApiFailure catch (failure) {
              handler.reject(
                DioException(
                  requestOptions: options,
                  error: failure,
                  type: DioExceptionType.unknown,
                ),
              );
            }
          },
        ),
      );
  }

  final ReadStateStorage _storage;
  final Duration delay;
  late final Dio _dio;
  Future<void>? _initializing;
  List<Notice> _notices = <Notice>[];
  bool _failLoad = false;
  bool _failSave = false;
  bool _emptyMode = false;

  Future<void> _ensureInitialized() => _initializing ??= _initialize();

  Future<void> _initialize() async {
    final json =
        jsonDecode(await rootBundle.loadString('assets/data/notices.json'))
            as List<dynamic>;
    final fixture = json
        .map((item) => Notice.fromJson(item as Map<String, dynamic>))
        .toList(growable: false);
    final saved = await _storage.readFlags();
    _notices = fixture
        .map(
          (notice) =>
              notice.copyWith(isRead: saved[notice.id] ?? notice.isRead),
        )
        .toList(growable: false);
  }

  Future<void> _delayRequest(String path) async {
    await _ensureInitialized();
    if (path == '/notices') await Future<void>.delayed(delay);
  }

  Future<Map<String, dynamic>> _dispatch(RequestOptions options) async {
    final path = options.path;
    if (path == '/notices' && options.method == 'GET') {
      if (_failLoad) {
        _failLoad = false;
        throw const MockApiFailure();
      }
      final unreadOnly = options.queryParameters['filter'] == 'unread';
      final result = _emptyMode
          ? <Notice>[]
          : unreadOnly
          ? _notices.where((notice) => !notice.isRead).toList()
          : _notices;
      return <String, dynamic>{
        'server_time': DateTime.now().toIso8601String(),
        'notices': result.map((notice) => notice.toJson()).toList(),
      };
    }
    if (path == '/notices/read-all' && options.method == 'POST') {
      _consumeSaveFailure();
      final old = _notices;
      _notices = _notices
          .map((notice) => notice.copyWith(isRead: true))
          .toList(growable: false);
      try {
        await _storage.writeFlags(_flags());
      } catch (_) {
        _notices = old;
        throw const MockApiFailure();
      }
      return <String, dynamic>{
        'updated': old.where((notice) => !notice.isRead).length,
      };
    }
    final match = RegExp(r'^/notices/([^/]+)/read$').firstMatch(path);
    if (match != null && options.method == 'POST') {
      _consumeSaveFailure();
      final id = match.group(1)!;
      final index = _notices.indexWhere((notice) => notice.id == id);
      if (index < 0) throw const MockApiFailure();
      final previous = _notices[index];
      _notices = List<Notice>.of(_notices)
        ..[index] = previous.copyWith(isRead: true);
      try {
        await _storage.writeFlags(_flags());
      } catch (_) {
        _notices = List<Notice>.of(_notices)..[index] = previous;
        throw const MockApiFailure();
      }
      return <String, dynamic>{'id': id, 'is_read': true};
    }
    throw const MockApiFailure();
  }

  Map<String, bool> _flags() => <String, bool>{
    for (final notice in _notices) notice.id: notice.isRead,
  };

  void _consumeSaveFailure() {
    if (_failSave) {
      _failSave = false;
      throw const MockApiFailure();
    }
  }

  @override
  Future<List<Notice>> fetchNotices() async {
    try {
      final response = await _dio.get<Map<String, dynamic>>('/notices');
      final rows = response.data!['notices'] as List<dynamic>;
      return rows
          .map((row) => Notice.fromJson(row as Map<String, dynamic>))
          .toList(growable: false);
    } on DioException {
      throw const RepositoryFailure();
    }
  }

  @override
  Future<void> markRead(String id) async {
    try {
      await _dio.post<dynamic>('/notices/$id/read');
    } on DioException {
      throw const RepositoryFailure();
    }
  }

  @override
  Future<void> markAllRead() async {
    try {
      await _dio.post<dynamic>('/notices/read-all');
    } on DioException {
      throw const RepositoryFailure();
    }
  }

  @override
  void failNextLoad() => _failLoad = true;

  @override
  void failNextSave() => _failSave = true;

  @override
  void setEmptyMode(bool enabled) => _emptyMode = enabled;
}

class MockApiFailure implements Exception {
  const MockApiFailure();
}

class RepositoryFailure implements Exception {
  const RepositoryFailure();
}
