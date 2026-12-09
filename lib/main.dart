import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app/notice_app.dart';
import 'core/storage/read_state_storage.dart';
import 'features/notices/data/mock_notices_repository.dart';
import 'features/notices/domain/notices_repository.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await EasyLocalization.ensureInitialized();
  final repository = MockNoticesRepository(PreferencesReadStateStorage());
  runApp(
    EasyLocalization(
      supportedLocales: const <Locale>[Locale('en'), Locale('bn')],
      path: 'assets/translations',
      fallbackLocale: const Locale('en'),
      child: ProviderScope(
        overrides: [noticesRepositoryProvider.overrideWithValue(repository)],
        child: const NoticeApp(),
      ),
    ),
  );
}
