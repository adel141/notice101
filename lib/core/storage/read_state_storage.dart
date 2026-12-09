import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

abstract interface class ReadStateStorage {
  Future<Map<String, bool>> readFlags();
  Future<void> writeFlags(Map<String, bool> flags);
}

class PreferencesReadStateStorage implements ReadStateStorage {
  static const _key = 'notice_read_flags_v1';

  @override
  Future<Map<String, bool>> readFlags() async {
    final preferences = await SharedPreferences.getInstance();
    final raw = preferences.getString(_key);
    if (raw == null) return <String, bool>{};
    try {
      return (jsonDecode(raw) as Map<String, dynamic>).map(
        (key, value) => MapEntry(key, value == true),
      );
    } on FormatException {
      return <String, bool>{};
    }
  }

  @override
  Future<void> writeFlags(Map<String, bool> flags) async {
    final preferences = await SharedPreferences.getInstance();
    final saved = await preferences.setString(_key, jsonEncode(flags));
    if (!saved) throw const StorageFailure();
  }
}

class StorageFailure implements Exception {
  const StorageFailure();
}
