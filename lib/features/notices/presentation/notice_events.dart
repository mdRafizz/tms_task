import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'notice_events.g.dart';

enum NoticeEventKind { markFailed, markAllFailed, refreshFailed }

class NoticeEvent {
  const NoticeEvent(this.kind, {this.noticeId});

  final NoticeEventKind kind;
  final String? noticeId;
}

@Riverpod(keepAlive: true)
class NoticeEvents extends _$NoticeEvents {
  @override
  NoticeEvent? build() => null;

  void emit(NoticeEvent event) => state = event;
}
