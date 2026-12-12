import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:noice_101/core/theme/app_theme.dart';
import 'package:noice_101/features/notices/presentation/widgets/status_view.dart';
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

  group('StatusView Widgets', () {
    testWidgets('EmptyView displays correct title and message', (WidgetTester tester) async {
      await tester.pumpWidget(buildTestWidget(const EmptyView()));
      await tester.pump();
      await tester.pumpAndSettle();

      expect(find.text('No notices yet'), findsOneWidget);
      expect(find.text('New notices from your school show up here'), findsOneWidget);
    });

    testWidgets('CaughtUpView displays correct title and message', (WidgetTester tester) async {
      await tester.pumpWidget(buildTestWidget(const CaughtUpView()));
      await tester.pump();
      await tester.pumpAndSettle();

      expect(find.text("You're all caught up"), findsOneWidget);
      expect(find.text('No unread notices right now.'), findsOneWidget);
    });

    testWidgets('CategoryEmptyView displays correct title and message', (WidgetTester tester) async {
      await tester.pumpWidget(buildTestWidget(const CategoryEmptyView()));
      await tester.pump();
      await tester.pumpAndSettle();

      expect(find.text('Nothing here'), findsOneWidget);
      expect(find.text('No notices in this category yet.'), findsOneWidget);
    });

    testWidgets('ErrorView displays error message and triggers retry on button tap', (WidgetTester tester) async {
      var retried = false;
      await tester.pumpWidget(buildTestWidget(ErrorView(onRetry: () => retried = true)));
      await tester.pump();
      await tester.pumpAndSettle();

      expect(find.text("Couldn't load notices"), findsOneWidget);
      expect(find.text('Check your connection and try again.'), findsOneWidget);

      await tester.tap(find.text('Retry'));
      expect(retried, isTrue);
    });
  });
}
