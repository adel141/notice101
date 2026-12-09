import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import '../core/routing/app_router.dart';
import '../core/theme/notice_theme.dart';
import '../features/notices/presentation/notices_screen.dart';

class NoticeApp extends StatefulWidget {
  const NoticeApp({super.key});

  @override
  State<NoticeApp> createState() => _NoticeAppState();
}

class _NoticeAppState extends State<NoticeApp> {
  ThemeMode _themeMode = ThemeMode.light;
  late final _router = buildAppRouter(
    homeBuilder: (context, state) => NoticeScreen(
      isDark: _themeMode == ThemeMode.dark,
      onToggleTheme: () => setState(() {
        _themeMode = _themeMode == ThemeMode.dark
            ? ThemeMode.light
            : ThemeMode.dark;
      }),
    ),
  );

  @override
  Widget build(BuildContext context) => MaterialApp.router(
    title: 'Notice 101',
    debugShowCheckedModeBanner: false,
    theme: NoticeTheme.light(),
    darkTheme: NoticeTheme.dark(),
    themeMode: _themeMode,
    locale: context.locale,
    supportedLocales: context.supportedLocales,
    localizationsDelegates: context.localizationDelegates,
    routerConfig: _router,
  );
}
