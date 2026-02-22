import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:memory/main.dart';

void main() {
  testWidgets('renders first page and overlay image', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const TimelineApp());
    await tester.pumpAndSettle();

    expect(
      find.textContaining('The Technological Acceleration Phase'),
      findsAtLeastNWidgets(1),
    );
    // Overlay state shows the hide (close) button and maximise button.
    expect(find.byKey(const Key('hero_handle_collapse')), findsOneWidget);
    expect(find.byKey(const Key('hero_handle_maximise')), findsOneWidget);
    expect(find.byKey(const Key('timeline_scroll')), findsOneWidget);
  });

  testWidgets('hide and restore image overlay works', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const TimelineApp());
    await tester.pumpAndSettle();

    // Hide the image.
    await tester.tap(find.byKey(const Key('hero_handle_collapse')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('hero_handle_restore')), findsOneWidget);

    // Restore to overlay.
    await tester.tap(find.byKey(const Key('hero_handle_restore')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('hero_handle_collapse')), findsOneWidget);
    expect(find.byKey(const Key('hero_handle_maximise')), findsOneWidget);
  });

  testWidgets('maximise and restore image works', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const TimelineApp());
    await tester.pumpAndSettle();

    // Maximise.
    await tester.tap(find.byKey(const Key('hero_handle_maximise')));
    await tester.pumpAndSettle();
    expect(
      find.byKey(const Key('hero_handle_restore_from_max')),
      findsOneWidget,
    );

    // Restore back to overlay.
    await tester.tap(find.byKey(const Key('hero_handle_restore_from_max')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('hero_handle_collapse')), findsOneWidget);
  });

  testWidgets('scrolling to next section updates hero image/title', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const TimelineApp());
    await tester.pumpAndSettle();

    final Finder timeline = find.byKey(const Key('timeline_scroll'));
    for (int i = 0; i < 20; i++) {
      await tester.drag(timeline, const Offset(0, -700), warnIfMissed: false);
      await tester.pump(const Duration(milliseconds: 16));
    }
    await tester.pumpAndSettle();

    expect(
      find.textContaining('1997 - Deep Blue Defeats Kasparov'),
      findsAtLeastNWidgets(1),
    );
    expect(find.text('Foundations Before 1998'), findsAtLeastNWidgets(1));
  });

  testWidgets('overlay shows drag resize handle', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const TimelineApp());
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('hero_resize_handle')), findsOneWidget);
  });

  testWidgets('handles orientation change without overflow', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(1920, 1080);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const TimelineApp());
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });
}
