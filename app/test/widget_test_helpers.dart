import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

/// Widget Testing Helpers
/// Utilities for testing UI components

class TestHelpers {
  /// Create a testable app wrapper
  static Widget createTestApp({required Widget child}) {
    return MaterialApp(
      home: Scaffold(
        body: child,
      ),
    );
  }

  /// Find widget by type
  static Finder findByType<T>() {
    return find.byType(T);
  }

  /// Find widget by text
  static Finder findByText(String text) {
    return find.text(text);
  }

  /// Find widget by key
  static Finder findByKey(Key key) {
    return find.byKey(key);
  }

  /// Tap on widget
  static Future<void> tapOn(WidgetTester tester, Finder finder) async {
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  /// Enter text in field
  static Future<void> enterText(
    WidgetTester tester,
    Finder finder,
    String text,
  ) async {
    await tester.enterText(finder, text);
    await tester.pumpAndSettle();
  }

  /// Scroll to widget
  static Future<void> scrollTo(
    WidgetTester tester,
    Finder finder, {
    double delta = 300,
  }) async {
    await tester.dragUntilVisible(
      finder,
      find.byType(ListView),
      Offset(0, -delta),
    );
    await tester.pumpAndSettle();
  }

  /// Wait for animation
  static Future<void> waitForAnimation(WidgetTester tester) async {
    await tester.pumpAndSettle(Duration(milliseconds: 500));
  }

  /// Verify widget exists
  static void verifyExists(Finder finder) {
    expect(finder, findsOneWidget);
  }

  /// Verify widget does not exist
  static void verifyNotExists(Finder finder) {
    expect(finder, findsNothing);
  }

  /// Verify text contains
  static void verifyTextContains(String text) {
    expect(find.textContaining(text), findsOneWidget);
  }
}

/// Example Test Structure
/*
void main() {
  group('HomeScreen Tests', () {
    testWidgets('displays greeting', (WidgetTester tester) async {
      await tester.pumpWidget(
        TestHelpers.createTestApp(
          child: HomeScreen(),
        ),
      );

      TestHelpers.verifyTextContains('صباح الخير');
    });

    testWidgets('navigates to tasks on tap', (WidgetTester tester) async {
      await tester.pumpWidget(
        TestHelpers.createTestApp(
          child: HomeScreen(),
        ),
      );

      await TestHelpers.tapOn(
        tester,
        TestHelpers.findByText('المهام'),
      );

      TestHelpers.verifyExists(
        TestHelpers.findByType<TasksScreen>(),
      );
    });
  });
}
*/
