import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/foundation.dart' show kDebugMode;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/di/providers.dart';
import '../../../core/theme/app_theme.dart';
import '../domain/notice_filter.dart';
import 'notice_events.dart';
import 'notices_controller.dart';
import 'notices_state.dart';
import 'utils/formatters.dart';
import 'widgets/debug_sheet.dart';
import 'widgets/filter_bar.dart';
import 'widgets/notice_card.dart';
import 'widgets/notices_skeleton.dart';
import 'widgets/status_view.dart';

class NoticesScreen extends ConsumerWidget {
  const NoticesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final async = ref.watch(noticesControllerProvider);
    final controller = ref.read(noticesControllerProvider.notifier);
    final sp = context.spacing;
    final locale = context.locale;

    ref.listen(noticeEventsProvider, (previous, event) {
      if (event != null) _showEvent(context, event, controller);
    });

    final data = async.value;
    final unread = data?.unreadCount ?? 0;
    final canMarkAll = data != null && unread > 0 && !data.markingAll;

    return Scaffold(
      appBar: AppBar(
        title: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('notices.title'.tr()),
            if (unread > 0) ...[
              SizedBox(width: sp.sm),
              _UnreadBadge(label: formatNumber(unread, locale.toString())),
            ],
          ],
        ),
        actions: [
          TextButton(
            onPressed: canMarkAll ? controller.markAllRead : null,
            child: Text('notices.mark_all_read'.tr()),
          ),
          IconButton(
            tooltip: 'actions.switch_language'.tr(),
            icon: const Icon(Icons.translate),
            onPressed: () => context.setLocale(
              locale.languageCode == 'bn'
                  ? const Locale('en')
                  : const Locale('bn'),
            ),
          ),
          if (kDebugMode)
            IconButton(
              icon: const Icon(Icons.bug_report_outlined),
              onPressed: () =>
                  showDebugSheet(context, ref.read(debugSwitchProvider)),
            ),
        ],
      ),
      body: async.isLoading
          ? const NoticesSkeleton()
          : async.when(
        loading: () => const NoticesSkeleton(),
        error: (err, stack) => ErrorView(onRetry: controller.reload),
        data: (state) => _Body(state: state),
      ),
    );
  }

  void _showEvent(
    BuildContext context,
    NoticeEvent event,
    NoticesController controller,
  ) {
    final key = switch (event.kind) {
      NoticeEventKind.markFailed => 'snack.mark_failed',
      NoticeEventKind.markAllFailed => 'snack.mark_all_failed',
      NoticeEventKind.refreshFailed => 'snack.refresh_failed',
    };
    ScaffoldMessenger.of(context)
      ..clearSnackBars()
      ..showSnackBar(
        SnackBar(
          content: Text(key.tr()),
          action: SnackBarAction(
            label: 'actions.retry'.tr(),
            onPressed: () => controller.retry(event),
          ),
        ),
      );
  }
}

class _Body extends ConsumerWidget {
  const _Body({required this.state});

  final NoticesState state;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final controller = ref.read(noticesControllerProvider.notifier);
    final sp = context.spacing;
    final items = state.visible;

    Widget content;
    if (state.notices.isEmpty) {
      content = const _ScrollableCenter(child: EmptyView());
    } else if (items.isEmpty) {
      content = _ScrollableCenter(
        child: state.filter == NoticeFilter.unread
            ? const CaughtUpView()
            : const CategoryEmptyView(),
      );
    } else {
      content = ListView.separated(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: EdgeInsets.fromLTRB(sp.lg, sp.sm, sp.lg, sp.xl),
        itemCount: items.length,
        separatorBuilder: (context, index) => SizedBox(height: sp.md),
        itemBuilder: (context, index) {
          final n = items[index];
          return NoticeCard(
            key: ValueKey(n.id),
            notice: n,
            expanded: n.id == state.expandedId,
            now: state.serverTime.toLocal(),
            onTap: () => controller.toggle(n.id),
          );
        },
      );
    }

    return Column(
      children: [
        if (state.notices.isNotEmpty)
          FilterBar(
            selected: state.filter,
            unreadCount: state.unreadCount,
            onSelected: controller.setFilter,
          ),
        Expanded(
          child: RefreshIndicator(
            onRefresh: controller.refresh,
            child: content,
          ),
        ),
      ],
    );
  }
}

class _ScrollableCenter extends StatelessWidget {
  const _ScrollableCenter({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) => SingleChildScrollView(
      physics: const AlwaysScrollableScrollPhysics(),
      child: ConstrainedBox(
        constraints: BoxConstraints(minHeight: constraints.maxHeight),
        child: child,
      ),
    ),
  );
}

class _UnreadBadge extends StatelessWidget {
  const _UnreadBadge({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 2),
      decoration: BoxDecoration(
        color: scheme.error,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: scheme.onError,
          fontSize: 13,
          fontWeight: FontWeight.w800,
        ),
      ),
    );
  }
}
