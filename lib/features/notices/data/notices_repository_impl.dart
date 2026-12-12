import 'package:dio/dio.dart';

import '../domain/notices_repository.dart';
import 'notices_api.dart';
import 'notices_local_store.dart';

class NoticesRepositoryImpl implements NoticesRepository {
  NoticesRepositoryImpl({
    required NoticesApi api,
    required NoticesLocalStore store,
  }) : _api = api,
       _store = store;

  final NoticesApi _api;
  final NoticesLocalStore _store;
  Set<String> _knownIds = {};

  @override
  Future<NoticesResult> fetchNotices() async {
    try {
      final res = await _api.getNotices();
      final localRead = _store.readIds();
      final notices = [
        for (final dto in res.notices)
          dto.toDomain(forceRead: localRead.contains(dto.id)),
      ]..sort((a, b) => b.publishedAt.compareTo(a.publishedAt));
      _knownIds = notices.map((n) => n.id).toSet();
      return NoticesResult(notices: notices, serverTime: res.serverTime);
    } on DioException {
      throw const NoticesFailure();
    }
  }

  @override
  Future<void> markRead(String id) async {
    try {
      await _api.markRead(id);
      await _store.addReadIds([id]);
    } on DioException {
      throw const NoticesFailure();
    }
  }

  @override
  Future<int> markAllRead() async {
    try {
      final updated = await _api.readAll();
      await _store.addReadIds(_knownIds);
      return updated;
    } on DioException {
      throw const NoticesFailure();
    }
  }
}
