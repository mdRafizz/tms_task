import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../core/di/providers.dart';
import '../domain/notice.dart';
import '../domain/notice_filter.dart';
import '../domain/notices_repository.dart';
import 'notice_events.dart';
import 'notices_state.dart';

part 'notices_controller.g.dart';

Duration? noRetry(int retryCount, Object error) => null;

@Riverpod(retry: noRetry)
class NoticesController extends _$NoticesController {
  NoticesRepository get _repo => ref.read(noticesRepositoryProvider);

  @override
  Future<NoticesState> build() async {
    final result = await _repo.fetchNotices();
    return NoticesState(notices: result.notices, serverTime: result.serverTime);
  }

  void _mutate(NoticesState Function(NoticesState) change) {
    final current = state.value;
    if (current != null) state = AsyncData(change(current));
  }

  List<Notice> _setRead(List<Notice> list, Set<String> ids, bool read) => [
    for (final n in list) ids.contains(n.id) ? n.copyWith(isRead: read) : n,
  ];

  void _emit(NoticeEvent event) =>
      ref.read(noticeEventsProvider.notifier).emit(event);

  void reload() => ref.invalidateSelf();

  Future<void> refresh() async {
    try {
      final result = await _repo.fetchNotices();
      if (!ref.mounted) return;
      final current = state.value;
      state = AsyncData(
        current == null
            ? NoticesState(
          notices: result.notices,
          serverTime: result.serverTime,
        )
            : current.copyWith(
          notices: result.notices,
          serverTime: result.serverTime,
        ),
      );
    } on NoticesFailure catch (e, st) {
      if (!ref.mounted) return;
      state = AsyncError(e, st);
    }
  }

  void setFilter(NoticeFilter filter) =>
      _mutate((s) => s.copyWith(filter: filter, expandedId: null));

  void toggle(String id) {
    final current = state.value;
    if (current == null) return;
    final opening = current.expandedId != id;
    _mutate((s) => s.copyWith(expandedId: opening ? id : null));
    if (opening) markRead(id);
  }

  Future<void> markRead(String id) async {
    final current = state.value;
    if (current == null || current.pendingIds.contains(id)) return;
    final target = current.notices.where((n) => n.id == id).firstOrNull;
    if (target == null || target.isRead) return;

    _mutate(
      (s) => s.copyWith(
        notices: _setRead(s.notices, {id}, true),
        pendingIds: {...s.pendingIds, id},
      ),
    );

    try {
      await _repo.markRead(id);
      if (!ref.mounted) return;
      _mutate((s) => s.copyWith(pendingIds: {...s.pendingIds}..remove(id)));
    } on NoticesFailure {
      if (!ref.mounted) return;
      _mutate(
        (s) => s.copyWith(
          notices: _setRead(s.notices, {id}, false),
          pendingIds: {...s.pendingIds}..remove(id),
        ),
      );
      _emit(NoticeEvent(NoticeEventKind.markFailed, noticeId: id));
    }
  }

  Future<void> markAllRead() async {
    final current = state.value;
    if (current == null || current.markingAll || current.unreadCount == 0) {
      return;
    }
    final ids = {
      for (final n in current.notices)
        if (!n.isRead) n.id,
    };

    _mutate(
      (s) =>
          s.copyWith(notices: _setRead(s.notices, ids, true), markingAll: true),
    );

    try {
      await _repo.markAllRead();
      if (!ref.mounted) return;
      _mutate((s) => s.copyWith(markingAll: false));
    } on NoticesFailure {
      if (!ref.mounted) return;
      _mutate(
        (s) => s.copyWith(
          notices: _setRead(s.notices, ids, false),
          markingAll: false,
        ),
      );
      _emit(const NoticeEvent(NoticeEventKind.markAllFailed));
    }
  }

  Future<void> retry(NoticeEvent event) => switch (event.kind) {
    NoticeEventKind.markFailed => markRead(event.noticeId!),
    NoticeEventKind.markAllFailed => markAllRead(),
    NoticeEventKind.refreshFailed => refresh(),
  };
}
