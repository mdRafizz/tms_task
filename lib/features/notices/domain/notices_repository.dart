import 'notice.dart';

class NoticesResult {
  const NoticesResult({required this.notices, required this.serverTime});

  final List<Notice> notices;
  final DateTime serverTime;
}

class NoticesFailure implements Exception {
  const NoticesFailure();
}

abstract interface class NoticesRepository {
  Future<NoticesResult> fetchNotices();
  Future<void> markRead(String id);
  Future<int> markAllRead();
}
