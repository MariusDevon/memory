import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:memory/main.dart';

void main() {
  testWidgets('renders home screen with app title and input area', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const MemoryPalaceApp());
    await tester.pumpAndSettle();

    expect(find.text('Memory Palace'), findsAtLeastNWidgets(1));
    expect(find.byKey(const Key('paste_text_input')), findsOneWidget);
    expect(find.byKey(const Key('submit_text_button')), findsOneWidget);
  });

  testWidgets('shows empty state when no sessions exist', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const MemoryPalaceApp());
    await tester.pumpAndSettle();

    expect(
      find.textContaining('Paste text to create a memory palace'),
      findsOneWidget,
    );
  });

  testWidgets('drawer opens from menu button', (WidgetTester tester) async {
    await tester.pumpWidget(const MemoryPalaceApp());
    await tester.pumpAndSettle();

    await tester.tap(find.byIcon(Icons.menu));
    await tester.pumpAndSettle();

    // Drawer should show the Memory Palace title and Settings option.
    expect(find.text('Memory Palace'), findsAtLeastNWidgets(1));
    expect(find.text('Settings'), findsOneWidget);
  });

  testWidgets('settings screen opens from app bar', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const MemoryPalaceApp());
    await tester.pumpAndSettle();

    await tester.tap(find.byIcon(Icons.settings));
    await tester.pumpAndSettle();

    expect(find.text('Gemini API Key'), findsOneWidget);
  });

  testWidgets('handles orientation change without overflow', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(1920, 1080);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const MemoryPalaceApp());
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
  });
}
