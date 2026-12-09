import 'dart:async';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/notice_theme.dart';
import '../domain/notice.dart';
import '../domain/notices_state.dart';
import 'notices_controller.dart';

class NoticeScreen extends ConsumerWidget {
  const NoticeScreen({
    required this.isDark,
    required this.onToggleTheme,
    super.key,
  });

  final bool isDark;
  final VoidCallback onToggleTheme;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final controller = ref.read(noticesControllerProvider.notifier);
    final noticeState = ref.watch(noticesControllerProvider);
    return Scaffold(
      body: SafeArea(
        child: noticeState.when(
          loading: () => const _LoadingView(),
          error: (error, stack) =>
              _ErrorView(onRetry: () => controller.retryLoad()),
          data: (data) => _NoticeListView(
            data: data,
            isDark: isDark,
            onToggleTheme: onToggleTheme,
          ),
        ),
      ),
    );
  }
}

class _NoticeListView extends ConsumerWidget {
  const _NoticeListView({
    required this.data,
    required this.isDark,
    required this.onToggleTheme,
  });

  final NoticesState data;
  final bool isDark;
  final VoidCallback onToggleTheme;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final controller = ref.read(noticesControllerProvider.notifier);
    final visible = data.visibleNotices;
    final colors = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 10),
      child: Column(
        children: <Widget>[
          Row(
            children: <Widget>[
              Flexible(
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    Flexible(
                      child: Text(
                        'notices'.tr(),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.headlineSmall
                            ?.copyWith(
                              fontWeight: FontWeight.w700,
                              color: isDark
                                  ? const Color(0xFFE6F6FA)
                                  : NoticeTheme.darkText,
                            ),
                      ),
                    ),
                    if (data.unreadCount > 0) ...<Widget>[
                      const SizedBox(width: 8),
                      Semantics(
                        label: '${data.unreadCount} ${'unread'.tr()}',
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: NoticeTheme.error,
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: Text(
                            '${data.unreadCount}',
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              TextButton(
                onPressed: data.unreadCount == 0 || data.savingAll
                    ? null
                    : () async {
                        final failed = await controller.markAllRead();
                        if (context.mounted && failed) {
                          _showRetry(
                            context,
                            'saveAllError'.tr(),
                            () => controller.markAllRead(),
                          );
                        }
                      },
                child: Text('markAllRead'.tr()),
              ),
              PopupMenuButton<_MenuAction>(
                tooltip: 'settings'.tr(),
                onSelected: (action) {
                  if (action == _MenuAction.dark) onToggleTheme();
                  if (action == _MenuAction.language) {
                    context.setLocale(
                      context.locale.languageCode == 'en'
                          ? const Locale('bn')
                          : const Locale('en'),
                    );
                  }
                  if (action == _MenuAction.failLoad) {
                    controller.failNextLoad();
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('failureArmed'.tr())),
                    );
                    unawaited(controller.retryLoad());
                  }
                  if (action == _MenuAction.failSave) {
                    controller.failNextSave();
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('failureArmed'.tr())),
                    );
                  }
                  if (action == _MenuAction.empty) {
                    controller.setEmptyMode(true);
                    unawaited(controller.retryLoad());
                  }
                  if (action == _MenuAction.restore) {
                    controller.setEmptyMode(false);
                    unawaited(controller.retryLoad());
                  }
                },
                itemBuilder: (context) => <PopupMenuEntry<_MenuAction>>[
                  PopupMenuItem(
                    value: _MenuAction.dark,
                    child: Text(isDark ? 'lightTheme'.tr() : 'darkTheme'.tr()),
                  ),
                  PopupMenuItem(
                    value: _MenuAction.language,
                    child: Text('language'.tr()),
                  ),
                  const PopupMenuDivider(),
                  PopupMenuItem(
                    value: _MenuAction.empty,
                    child: Text('showEmpty'.tr()),
                  ),
                  PopupMenuItem(
                    value: _MenuAction.restore,
                    child: Text('showNotices'.tr()),
                  ),
                  const PopupMenuDivider(),
                  PopupMenuItem(
                    value: _MenuAction.failLoad,
                    child: Text('failNextLoad'.tr()),
                  ),
                  PopupMenuItem(
                    value: _MenuAction.failSave,
                    child: Text('failNextSave'.tr()),
                  ),
                ],
                icon: const Icon(Icons.more_vert),
              ),
            ],
          ),
          const SizedBox(height: 8),
          SizedBox(
            height: 44,
            child: ListView(
              scrollDirection: Axis.horizontal,
              children:
                  <NoticeFilter>[
                    NoticeFilter.all,
                    NoticeFilter.unread,
                    NoticeFilter.exams,
                    NoticeFilter.classes,
                    NoticeFilter.general,
                  ].map((filter) {
                    final selected = data.filter == filter;
                    return Padding(
                      padding: const EdgeInsets.only(right: 6),
                      child: ChoiceChip(
                        label: Text(_filterLabel(filter)),
                        selected: selected,
                        onSelected: (_) => controller.setFilter(filter),
                        labelStyle: TextStyle(
                          color: selected ? Colors.white : colors.onSurface,
                          fontWeight: FontWeight.w600,
                        ),
                        selectedColor: isDark
                            ? const Color(0xFF4CC4DE)
                            : NoticeTheme.cyan,
                        backgroundColor: isDark
                            ? NoticeTheme.darkCard
                            : Colors.white,
                        side: BorderSide(
                          color: selected
                              ? Colors.transparent
                              : NoticeTheme.border,
                        ),
                        showCheckmark: false,
                        shape: const StadiumBorder(),
                      ),
                    );
                  }).toList(),
            ),
          ),
          const SizedBox(height: 10),
          Expanded(
            child: RefreshIndicator(
              onRefresh: () async {
                final failed = await controller.refresh();
                if (context.mounted && failed) {
                  _showRetry(
                    context,
                    'loadErrorTitle'.tr(),
                    () => controller.refresh(),
                  );
                }
              },
              child: visible.isEmpty
                  ? ListView(
                      physics: const AlwaysScrollableScrollPhysics(),
                      children: <Widget>[
                        SizedBox(
                          height: MediaQuery.sizeOf(context).height * .62,
                          child: _EmptyView(
                            isUnread: data.filter == NoticeFilter.unread,
                          ),
                        ),
                      ],
                    )
                  : ListView.separated(
                      physics: const AlwaysScrollableScrollPhysics(),
                      itemCount: visible.length,
                      separatorBuilder: (context, index) =>
                          const SizedBox(height: 8),
                      itemBuilder: (context, index) {
                        final notice = visible[index];
                        return _NoticeCard(
                          notice: notice,
                          expanded: data.expandedNoticeId == notice.id,
                          saving:
                              data.savingIds.contains(notice.id) ||
                              data.savingAll,
                          isDark: isDark,
                          onTap: () async {
                            final failed = await controller.toggleNotice(
                              notice,
                            );
                            if (context.mounted && failed) {
                              _showRetry(
                                context,
                                'saveError'.tr(),
                                () => controller.retryMarkRead(notice),
                              );
                            }
                          },
                        );
                      },
                    ),
            ),
          ),
          if (data.refreshing) const LinearProgressIndicator(minHeight: 2),
        ],
      ),
    );
  }

  String _filterLabel(NoticeFilter filter) => switch (filter) {
    NoticeFilter.all => 'all'.tr(),
    NoticeFilter.unread => 'unread'.tr(),
    NoticeFilter.exams => 'exams'.tr(),
    NoticeFilter.classes => 'classes'.tr(),
    NoticeFilter.general => 'general'.tr(),
  };
}

enum _MenuAction { dark, language, failLoad, failSave, empty, restore }

class _NoticeCard extends StatelessWidget {
  const _NoticeCard({
    required this.notice,
    required this.expanded,
    required this.saving,
    required this.isDark,
    required this.onTap,
  });

  final Notice notice;
  final bool expanded;
  final bool saving;
  final bool isDark;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final isBangla = context.locale.languageCode == 'bn';
    final isUnread = !notice.isRead;
    final title = isBangla ? notice.titleBn : notice.titleEn;
    final body = isBangla ? notice.bodyBn : notice.bodyEn;
    return Material(
      color: isUnread
          ? (isDark ? NoticeTheme.darkUnread : NoticeTheme.lightUnread)
          : (isDark ? NoticeTheme.darkBackground : Colors.transparent),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(
          color: isUnread
              ? (isDark ? const Color(0xFF4CC4DE) : NoticeTheme.cyan)
              : (isDark ? const Color(0xFF27434F) : NoticeTheme.border),
          width: isUnread ? 2 : 1.2,
        ),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: saving ? null : onTap,
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: <Widget>[
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: isDark
                          ? NoticeTheme.darkUnread
                          : NoticeTheme.lightUnread,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Icon(
                      _categoryIcon(notice.category),
                      color: isDark
                          ? const Color(0xFF9DB4BF)
                          : NoticeTheme.muted,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(
                          title,
                          style: Theme.of(context).textTheme.titleMedium
                              ?.copyWith(
                                color: isUnread
                                    ? (isDark
                                          ? const Color(0xFFE6F6FA)
                                          : NoticeTheme.darkText)
                                    : (isDark
                                          ? const Color(0xFF9DB4BF)
                                          : NoticeTheme.muted),
                                fontWeight: isUnread
                                    ? FontWeight.w700
                                    : FontWeight.w500,
                              ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '${_localizedTime(context, notice.publishedAt)}, ${_categoryLabel(notice.category)}',
                          style: TextStyle(
                            fontSize: 13,
                            color: isDark
                                ? const Color(0xFF9DB4BF)
                                : NoticeTheme.muted,
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (isUnread)
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: isDark
                            ? const Color(0xFF4CC4DE)
                            : NoticeTheme.cyan,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        'new'.tr(),
                        style: TextStyle(
                          color: isDark
                              ? const Color(0xFF08232D)
                              : Colors.white,
                          fontWeight: FontWeight.w700,
                          fontSize: 12,
                        ),
                      ),
                    )
                  else
                    Semantics(
                      label: 'read'.tr(),
                      child: Icon(
                        Icons.check_circle_outline,
                        size: 18,
                        color: isDark
                            ? const Color(0xFF78909C)
                            : const Color(0xFF83939A),
                      ),
                    ),
                ],
              ),
              if (expanded) ...<Widget>[
                const SizedBox(height: 12),
                Divider(
                  height: 1,
                  color: isDark ? const Color(0xFF27434F) : NoticeTheme.border,
                ),
                if (body.isNotEmpty) ...<Widget>[
                  const SizedBox(height: 12),
                  Text(body, style: Theme.of(context).textTheme.bodyMedium),
                ],
                if (saving)
                  const Padding(
                    padding: EdgeInsets.only(top: 10),
                    child: LinearProgressIndicator(minHeight: 2),
                  ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  IconData _categoryIcon(String category) => switch (category) {
    'classes' => Icons.ondemand_video_outlined,
    'exams' => Icons.campaign_outlined,
    _ => Icons.notifications_none_rounded,
  };

  String _categoryLabel(String category) => switch (category) {
    'classes' => 'classes'.tr(),
    'exams' => 'exams'.tr(),
    _ => 'general'.tr(),
  };
}

class _LoadingView extends StatelessWidget {
  const _LoadingView();

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(16, 18, 16, 16),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        const _SkeletonBox(width: 150, height: 38, radius: 10),
        const SizedBox(height: 20),
        Row(
          children: const <Widget>[
            _SkeletonBox(width: 65, height: 40, radius: 22),
            SizedBox(width: 8),
            _SkeletonBox(width: 90, height: 40, radius: 22),
          ],
        ),
        const SizedBox(height: 20),
        ...List<Widget>.generate(
          5,
          (index) => const Padding(
            padding: EdgeInsets.only(bottom: 10),
            child: _SkeletonBox(width: double.infinity, height: 82, radius: 14),
          ),
        ),
      ],
    ),
  );
}

class _SkeletonBox extends StatelessWidget {
  const _SkeletonBox({
    required this.width,
    required this.height,
    required this.radius,
  });
  final double width;
  final double height;
  final double radius;

  @override
  Widget build(BuildContext context) => TweenAnimationBuilder<double>(
    tween: Tween(begin: .45, end: 1),
    duration: const Duration(milliseconds: 850),
    curve: Curves.easeInOut,
    builder: (context, opacity, child) =>
        Opacity(opacity: opacity, child: child),
    child: Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: Theme.of(context).brightness == Brightness.dark
            ? const Color(0xFF19333F)
            : const Color(0xFFE1EDF0),
        borderRadius: BorderRadius.circular(radius),
      ),
    ),
  );
}

class _EmptyView extends StatelessWidget {
  const _EmptyView({required this.isUnread});
  final bool isUnread;

  @override
  Widget build(BuildContext context) => Center(
    child: Padding(
      padding: const EdgeInsets.all(30),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Container(
            width: 88,
            height: 88,
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.surface,
              shape: BoxShape.circle,
            ),
            child: Icon(
              isUnread ? Icons.done_all_rounded : Icons.inbox_outlined,
              size: 42,
              color: NoticeTheme.cyanBright,
            ),
          ),
          const SizedBox(height: 18),
          Text(
            isUnread ? 'emptyUnreadTitle'.tr() : 'emptyAllTitle'.tr(),
            textAlign: TextAlign.center,
            style: Theme.of(
              context,
            ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 8),
          Text(
            isUnread ? 'emptyUnreadBody'.tr() : 'emptyAllBody'.tr(),
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodyMedium,
          ),
        ],
      ),
    ),
  );
}

class _ErrorView extends StatelessWidget {
  const _ErrorView({required this.onRetry});
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) => Center(
    child: Padding(
      padding: const EdgeInsets.all(32),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          const Icon(
            Icons.cloud_off_outlined,
            size: 56,
            color: NoticeTheme.error,
          ),
          const SizedBox(height: 18),
          Text(
            'loadErrorTitle'.tr(),
            textAlign: TextAlign.center,
            style: Theme.of(
              context,
            ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 8),
          Text('loadErrorBody'.tr(), textAlign: TextAlign.center),
          const SizedBox(height: 18),
          FilledButton.icon(
            onPressed: onRetry,
            icon: const Icon(Icons.refresh),
            label: Text('retry'.tr()),
          ),
        ],
      ),
    ),
  );
}

void _showRetry(
  BuildContext context,
  String message,
  Future<bool> Function() retry,
) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        content: Text(message),
        action: SnackBarAction(
          label: 'retry'.tr(),
          onPressed: () async {
            final failed = await retry();
            if (context.mounted && failed) {
              _showRetry(context, message, retry);
            }
          },
        ),
      ),
    );
}

String _localizedTime(BuildContext context, String time) {
  final key = switch (time) {
    '7:00 PM' => 'time_7_pm',
    '5:30 PM' => 'time_5_30_pm',
    '4:00 PM' => 'time_4_pm',
    '11:59 AM' => 'time_11_59_am',
    '9:45 AM' => 'time_9_45_am',
    _ => null,
  };
  return key == null ? time : key.tr();
}
