import 'package:flutter_test/flutter_test.dart';
import 'package:noice_101/features/notices/domain/notice.dart';
import 'package:noice_101/features/notices/domain/notice_category.dart';
import 'package:noice_101/features/notices/domain/notice_filter.dart';

void main() {
  group('Notice Domain Model', () {
    final sampleNotice = Notice(
      id: 'n_001',
      category: NoticeCategory.exams,
      titleEn: 'Exam Title',
      titleBn: 'পরীক্ষার শিরোনাম',
      bodyEn: 'Exam Body',
      bodyBn: 'পরীক্ষার বিস্তারিত',
      publishedAt: DateTime(2025, 1, 1, 10, 0),
      isRead: false,
      link: 'https://example.com',
    );

    test('returns localized title and body correctly', () {
      expect(sampleNotice.title('en'), equals('Exam Title'));
      expect(sampleNotice.title('bn'), equals('পরীক্ষার শিরোনাম'));
      expect(sampleNotice.body('en'), equals('Exam Body'));
      expect(sampleNotice.body('bn'), equals('পরীক্ষার বিস্তারিত'));
    });

    test('hasAttachment reflects presence of link', () {
      expect(sampleNotice.hasAttachment, isTrue);

      final noLinkNotice = sampleNotice.copyWith(link: null);
      expect(noLinkNotice.hasAttachment, isFalse);
    });

    test('NoticeFilter matches notices correctly', () {
      final unreadExam = sampleNotice;
      final readClass = sampleNotice.copyWith(
        id: 'n_002',
        category: NoticeCategory.classes,
        isRead: true,
      );
      final readGeneral = sampleNotice.copyWith(
        id: 'n_003',
        category: NoticeCategory.general,
        isRead: true,
      );

      expect(NoticeFilter.all.matches(unreadExam), isTrue);
      expect(NoticeFilter.all.matches(readClass), isTrue);

      expect(NoticeFilter.unread.matches(unreadExam), isTrue);
      expect(NoticeFilter.unread.matches(readClass), isFalse);

      expect(NoticeFilter.exams.matches(unreadExam), isTrue);
      expect(NoticeFilter.exams.matches(readClass), isFalse);

      expect(NoticeFilter.classes.matches(readClass), isTrue);
      expect(NoticeFilter.classes.matches(unreadExam), isFalse);

      expect(NoticeFilter.general.matches(readGeneral), isTrue);
      expect(NoticeFilter.general.matches(unreadExam), isFalse);
    });
  });
}
