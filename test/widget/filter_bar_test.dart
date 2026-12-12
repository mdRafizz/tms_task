import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:noice_101/core/theme/app_theme.dart';
import 'package:noice_101/features/notices/domain/notice_filter.dart';
import 'package:noice_101/features/notices/presentation/widgets/filter_bar.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'notice_card_test.dart';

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

  group('FilterBar Widget', () {
    testWidgets('renders all filter choice chips and unread count', (WidgetTester tester) async {
      await tester.pumpWidget(
        buildTestWidget(
          FilterBar(
            selected: NoticeFilter.all,
            unreadCount: 3,
            onSelected: (_) {},
          ),
        ),
      );
      await tester.pump();
      await tester.pumpAndSettle();

      expect(find.text('All'), findsOneWidget);
      expect(find.text('Unread (3)'), findsOneWidget);
      expect(find.text('Exams'), findsOneWidget);
      expect(find.text('Classes'), findsOneWidget);
      expect(find.text('General'), findsOneWidget);
    });

    testWidgets('triggers onSelected callback when chip is clicked', (WidgetTester tester) async {
      NoticeFilter? selectedFilter;
      await tester.pumpWidget(
        buildTestWidget(
          FilterBar(
            selected: NoticeFilter.all,
            unreadCount: 0,
            onSelected: (f) => selectedFilter = f,
          ),
        ),
      );
      await tester.pump();
      await tester.pumpAndSettle();

      await tester.tap(find.text('Exams'));
      expect(selectedFilter, equals(NoticeFilter.exams));
    });
  });
}
