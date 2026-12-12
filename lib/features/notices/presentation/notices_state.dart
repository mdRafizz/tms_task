import 'package:freezed_annotation/freezed_annotation.dart';

import '../domain/notice.dart';
import '../domain/notice_filter.dart';

part 'notices_state.freezed.dart';

@freezed
abstract class NoticesState with _$NoticesState {
  const NoticesState._();

  const factory NoticesState({
    required List<Notice> notices,
    required DateTime serverTime,
    @Default(NoticeFilter.all) NoticeFilter filter,
    String? expandedId,
    @Default(<String>{}) Set<String> pendingIds,
    @Default(false) bool markingAll,
  }) = _NoticesState;

  int get unreadCount => notices.where((n) => !n.isRead).length;

  List<Notice> get visible => [
    for (final n in notices)
      if (filter.matches(n) ||
          (filter == NoticeFilter.unread && n.id == expandedId))
        n,
  ];
}
