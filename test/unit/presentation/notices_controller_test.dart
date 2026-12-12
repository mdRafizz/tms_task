import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:noice_101/core/di/providers.dart';
import 'package:noice_101/features/notices/domain/notice.dart';
import 'package:noice_101/features/notices/domain/notice_category.dart';
import 'package:noice_101/features/notices/domain/notice_filter.dart';
import 'package:noice_101/features/notices/domain/notices_repository.dart';
import 'package:noice_101/features/notices/presentation/notice_events.dart';
import 'package:noice_101/features/notices/presentation/notices_controller.dart';

class MockNoticesRepository implements NoticesRepository {
  bool shouldFailMarkRead = false;
  bool shouldFailMarkAllRead = false;
  List<Notice> mockNotices = [];
  Set<String> markedReadIds = {};

  @override
  Future<NoticesResult> fetchNotices() async {
    return NoticesResult(
      notices: mockNotices,
      serverTime: DateTime(2025, 1, 1, 12, 0),
    );
  }

  @override
  Future<void> markRead(String id) async {
    if (shouldFailMarkRead) throw const NoticesFailure();
    markedReadIds.add(id);
  }

  @override
  Future<int> markAllRead() async {
    if (shouldFailMarkAllRead) throw const NoticesFailure();
    final unread = mockNotices.where((n) => !n.isRead).length;
    for (final n in mockNotices) {
      markedReadIds.add(n.id);
    }
    return unread;
  }
}

void main() {
  group('NoticesController', () {
    late MockNoticesRepository mockRepo;
    late ProviderContainer container;

    final n1 = Notice(
      id: 'n_001',
      category: NoticeCategory.exams,
      titleEn: 'Exam 1',
      titleBn: 'পরীক্ষা ১',
      bodyEn: 'Body 1',
      bodyBn: 'বিস্তারিত ১',
      publishedAt: DateTime(2025, 1, 1, 10, 0),
      isRead: false,
    );

    final n2 = Notice(
      id: 'n_002',
      category: NoticeCategory.classes,
      titleEn: 'Class 1',
      titleBn: 'ক্লাস ১',
      bodyEn: 'Body 2',
      bodyBn: 'বিস্তারিত ২',
      publishedAt: DateTime(2025, 1, 1, 11, 0),
      isRead: true,
    );

    setUp(() {
      mockRepo = MockNoticesRepository()..mockNotices = [n1, n2];
      container = ProviderContainer(
        overrides: [
          noticesRepositoryProvider.overrideWithValue(mockRepo),
        ],
      );
    });

    tearDown(() {
      container.dispose();
    });

    test('build loads notices from repository', () async {
      final stateAsync = await container.read(noticesControllerProvider.future);

      expect(stateAsync.notices.length, equals(2));
      expect(stateAsync.unreadCount, equals(1));
      expect(stateAsync.filter, equals(NoticeFilter.all));
    });

    test('setFilter updates active filter and clears expandedId', () async {
      await container.read(noticesControllerProvider.future);
      final controller = container.read(noticesControllerProvider.notifier);

      controller.toggle('n_001');
      expect(container.read(noticesControllerProvider).value?.expandedId, equals('n_001'));

      controller.setFilter(NoticeFilter.exams);
      final state = container.read(noticesControllerProvider).value;
      expect(state?.filter, equals(NoticeFilter.exams));
      expect(state?.expandedId, isNull);
    });

    test('toggle expands card and marks unread notice as read', () async {
      await container.read(noticesControllerProvider.future);
      final controller = container.read(noticesControllerProvider.notifier);

      controller.toggle('n_001');

      final state = container.read(noticesControllerProvider).value;
      expect(state?.expandedId, equals('n_001'));
      expect(state?.notices.firstWhere((n) => n.id == 'n_001').isRead, isTrue);
    });

    test('markRead failure rolls back state and emits NoticeEvent', () async {
      mockRepo.shouldFailMarkRead = true;
      await container.read(noticesControllerProvider.future);
      final controller = container.read(noticesControllerProvider.notifier);

      await controller.markRead('n_001');

      final state = container.read(noticesControllerProvider).value;
      // Should roll back isRead to false
      expect(state?.notices.firstWhere((n) => n.id == 'n_001').isRead, isFalse);

      final event = container.read(noticeEventsProvider);
      expect(event?.kind, equals(NoticeEventKind.markFailed));
      expect(event?.noticeId, equals('n_001'));
    });

    test('markAllRead marks all notices as read optimistically', () async {
      await container.read(noticesControllerProvider.future);
      final controller = container.read(noticesControllerProvider.notifier);

      await controller.markAllRead();

      final state = container.read(noticesControllerProvider).value;
      expect(state?.unreadCount, equals(0));
      expect(mockRepo.markedReadIds.contains('n_001'), isTrue);
    });

    test('markAllRead failure rolls back state and emits NoticeEvent', () async {
      mockRepo.shouldFailMarkAllRead = true;
      await container.read(noticesControllerProvider.future);
      final controller = container.read(noticesControllerProvider.notifier);

      await controller.markAllRead();

      final state = container.read(noticesControllerProvider).value;
      expect(state?.unreadCount, equals(1));

      final event = container.read(noticeEventsProvider);
      expect(event?.kind, equals(NoticeEventKind.markAllFailed));
    });
  });
}
