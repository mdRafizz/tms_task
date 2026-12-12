import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:noice_101/core/theme/app_theme.dart';
import 'package:noice_101/features/notices/domain/notice.dart';
import 'package:noice_101/features/notices/domain/notice_category.dart';
import 'package:noice_101/features/notices/presentation/widgets/notice_card.dart';
import 'package:shared_preferences/shared_preferences.dart';

class TestAssetLoader extends AssetLoader {
  const TestAssetLoader();

  @override
  Future<Map<String, dynamic>> load(String path, Locale locale) async {
    return {
      "notices": {
        "title": "Notices",
        "mark_all_read": "Mark all read",
        "new": "New",
        "attachment": "Attachment"
      },
      "filters": {
        "all": "All",
        "unread": "Unread",
        "exams": "Exams",
        "classes": "Classes",
        "general": "General"
      },
      "category": {
        "exams": "Exams",
        "classes": "Classes",
        "general": "General"
      },
      "time": {
        "just_now": "Just now",
        "min_ago": "{} min ago",
        "h_ago": "{} h ago",
        "yesterday": "Yesterday"
      },
      "states": {
        "loading": "Loading notices",
        "empty_title": "No notices yet",
        "empty_body": "New notices from your school show up here",
        "caught_up_title": "You're all caught up",
        "caught_up_body": "No unread notices right now.",
        "category_empty_title": "Nothing here",
        "category_empty_body": "No notices in this category yet.",
        "error_title": "Couldn't load notices",
        "error_body": "Check your connection and try again."
      },
      "actions": {
        "retry": "Retry",
        "switch_language": "Change language"
      },
      "snack": {
        "mark_failed": "Couldn't mark as read",
        "mark_all_failed": "Couldn't mark all as read",
        "refresh_failed": "Couldn't refresh notices"
      }
    };
  }
}

void main() {
  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    SharedPreferences.setMockInitialValues({});
    await EasyLocalization.ensureInitialized();
  });

  Widget buildTestWidget(Widget child) {
    return EasyLocalization(
      supportedLocales: const [Locale('en')],
      path: 'assets/translations',
      assetLoader: const TestAssetLoader(),
      fallbackLocale: const Locale('en'),
      child: Builder(
        builder: (context) {
          return MaterialApp(
            locale: context.locale,
            supportedLocales: context.supportedLocales,
            localizationsDelegates: context.localizationDelegates,
            theme: AppTheme.light(),
            home: Scaffold(body: SingleChildScrollView(child: child)),
          );
        },
      ),
    );
  }

  Future<void> pumpTestWidget(WidgetTester tester, Widget child) async {
    await tester.pumpWidget(buildTestWidget(child));
    await tester.pump();
    await tester.pumpAndSettle();
  }

  group('NoticeCard Widget', () {
    final notice = Notice(
      id: 'n_001',
      category: NoticeCategory.exams,
      titleEn: 'Math Exam Tomorrow',
      titleBn: 'পরীক্ষা',
      bodyEn: 'Calculus exam starts at 9 AM.',
      bodyBn: 'বিস্তারিত',
      publishedAt: DateTime.now().subtract(const Duration(minutes: 30)),
      isRead: false,
      link: 'https://example.com/attachment.pdf',
    );

    testWidgets('renders title and unread pill when collapsed', (WidgetTester tester) async {
      await pumpTestWidget(
        tester,
        NoticeCard(
          notice: notice,
          expanded: false,
          now: DateTime.now(),
          onTap: () {},
        ),
      );

      expect(find.text('Math Exam Tomorrow'), findsOneWidget);
      expect(find.text('New'), findsOneWidget);
      expect(find.text('Calculus exam starts at 9 AM.'), findsNothing);
    });

    testWidgets('renders body text and attachment chip when expanded', (WidgetTester tester) async {
      await pumpTestWidget(
        tester,
        NoticeCard(
          notice: notice,
          expanded: true,
          now: DateTime.now(),
          onTap: () {},
        ),
      );

      expect(find.text('Math Exam Tomorrow'), findsOneWidget);
      expect(find.text('Calculus exam starts at 9 AM.'), findsOneWidget);
      expect(find.text('Attachment'), findsOneWidget);
    });

    testWidgets('triggers onTap callback when clicked', (WidgetTester tester) async {
      var tapped = false;
      await pumpTestWidget(
        tester,
        NoticeCard(
          notice: notice,
          expanded: false,
          now: DateTime.now(),
          onTap: () => tapped = true,
        ),
      );

      await tester.tap(find.byType(NoticeCard));
      expect(tapped, isTrue);
    });
  });
}
