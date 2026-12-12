import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:noice_101/features/notices/data/notice_dto.dart';
import 'package:noice_101/features/notices/data/notices_api.dart';
import 'package:noice_101/features/notices/data/notices_local_store.dart';
import 'package:noice_101/features/notices/data/notices_repository_impl.dart';
import 'package:noice_101/features/notices/domain/notices_repository.dart';
import 'package:shared_preferences/shared_preferences.dart';

class FakeNoticesApi implements NoticesApi {
  bool shouldFail = false;
  List<NoticeDto> mockNotices = [];
  Set<String> readOnServer = {};

  @override
  Future<NoticesResponseDto> getNotices({bool unreadOnly = false}) async {
    if (shouldFail) throw DioException(requestOptions: RequestOptions(path: '/notices'));
    return NoticesResponseDto(
      serverTime: DateTime(2025, 1, 1, 12, 0),
      notices: mockNotices,
    );
  }

  @override
  Future<void> markRead(String id) async {
    if (shouldFail) throw DioException(requestOptions: RequestOptions(path: '/notices/$id/read'));
    readOnServer.add(id);
  }

  @override
  Future<int> readAll() async {
    if (shouldFail) throw DioException(requestOptions: RequestOptions(path: '/notices/read-all'));
    final count = mockNotices.where((n) => !readOnServer.contains(n.id)).length;
    for (final n in mockNotices) {
      readOnServer.add(n.id);
    }
    return count;
  }
}

void main() {
  group('NoticesRepositoryImpl', () {
    late FakeNoticesApi api;
    late NoticesLocalStore store;
    late NoticesRepositoryImpl repository;

    setUp(() async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      store = NoticesLocalStore(prefs);
      api = FakeNoticesApi();
      repository = NoticesRepositoryImpl(api: api, store: store);
    });

    final dto1 = NoticeDto(
      id: 'n_001',
      category: 'exams',
      titleEn: 'Exam 1',
      titleBn: 'পরীক্ষা ১',
      bodyEn: 'Body 1',
      bodyBn: 'বিস্তারিত ১',
      publishedAt: DateTime(2025, 1, 1, 10, 0),
      isRead: false,
    );

    final dto2 = NoticeDto(
      id: 'n_002',
      category: 'classes',
      titleEn: 'Class 1',
      titleBn: 'ক্লাস ১',
      bodyEn: 'Body 2',
      bodyBn: 'বিস্তারিত ২',
      publishedAt: DateTime(2025, 1, 1, 11, 0),
      isRead: false,
    );

    test('fetchNotices maps DTOs to domain models sorted chronologically descending', () async {
      api.mockNotices = [dto1, dto2];

      final result = await repository.fetchNotices();

      expect(result.notices.length, equals(2));
      // dto2 was published later (11:00 vs 10:00), so it should be first
      expect(result.notices[0].id, equals('n_002'));
      expect(result.notices[1].id, equals('n_001'));
      expect(result.serverTime, equals(DateTime(2025, 1, 1, 12, 0)));
    });

    test('fetchNotices overrides isRead using local store read IDs', () async {
      await store.addReadIds(['n_001']);
      api.mockNotices = [dto1, dto2];

      final result = await repository.fetchNotices();

      final n001 = result.notices.firstWhere((n) => n.id == 'n_001');
      final n002 = result.notices.firstWhere((n) => n.id == 'n_002');
      expect(n001.isRead, isTrue);
      expect(n002.isRead, isFalse);
    });

    test('markRead updates API and local store', () async {
      await repository.markRead('n_001');

      expect(api.readOnServer.contains('n_001'), isTrue);
      expect(store.readIds().contains('n_001'), isTrue);
    });

    test('markAllRead updates known IDs in local store', () async {
      api.mockNotices = [dto1, dto2];
      await repository.fetchNotices();

      await repository.markAllRead();

      expect(store.readIds().contains('n_001'), isTrue);
      expect(store.readIds().contains('n_002'), isTrue);
    });

    test('throws NoticesFailure on DioException', () async {
      api.shouldFail = true;

      expect(() => repository.fetchNotices(), throwsA(isA<NoticesFailure>()));
      expect(() => repository.markRead('n_001'), throwsA(isA<NoticesFailure>()));
      expect(() => repository.markAllRead(), throwsA(isA<NoticesFailure>()));
    });
  });
}
