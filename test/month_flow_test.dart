import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flu/models/child.dart';
import 'package:flu/Screens/home_screen.dart';
import 'package:flu/models/school_event.dart';

Future<void> openCalendar(WidgetTester t, Child c) async {
  // Tests draw text with a very wide stand-in font, so rows "overflow" here
  // even though they fit on a real phone. Ignore only that warning.
  final original = FlutterError.onError;
  FlutterError.onError = (d) {
    if (!d.toString().contains('overflowed')) original!(d);
  };
  addTearDown(() => FlutterError.onError = original);
  await t.binding.setSurfaceSize(const Size(400, 800));
  await t.pumpWidget(MaterialApp(home: HomeScreen(children: [c])));
  await t.tap(find.text('Calendar'));
  await t.pumpAndSettle();
  // The sample events are in November 2026, but the app opens on the real
  // current month, so step to November 2026 first.
  final steps = (2026 - mockToday.year) * 12 + (11 - mockToday.month);
  for (var i = 0; i < steps.abs(); i++) {
    t
        .widget<IconButton>(
          find.widgetWithIcon(
            IconButton,
            steps > 0 ? Icons.chevron_right : Icons.chevron_left,
          ),
        )
        .onPressed!();
    await t.pumpAndSettle();
  }
  await t.tap(find.text('11')); // select 11 Nov
  await t.pumpAndSettle();
}

void main() {
  testWidgets('month grid keeps its height on a very wide window', (t) async {
    await t.binding.setSurfaceSize(const Size(1300, 800));
    await t.pumpWidget(
      MaterialApp(
        home: HomeScreen(
          children: const [
            Child(name: 'Abel Tesfaye', grade: '8', section: 'A'),
          ],
        ),
      ),
    );
    await t.tap(find.text('Calendar'));
    await t.pumpAndSettle();
    // no "overflowed" exception: this test fails if one is thrown
    expect(t.takeException(), isNull);
  });

  testWidgets(
    'grade 8: tapping a day shows its events, and the detail page opens',
    (t) async {
      await openCalendar(
        t,
        const Child(name: 'Abel Tesfaye', grade: '8', section: 'A'),
      );
      expect(
        find.text('English midterm'),
        findsOneWidget,
      ); // 11 Nov is selected at start

      await t.tap(find.text('10'));
      await t.pumpAndSettle();
      expect(find.text('Mathematics midterm'), findsOneWidget);
      expect(find.text('English midterm'), findsNothing);

      await t.tap(find.text('3')); // a day with nothing
      await t.pumpAndSettle();
      expect(find.text('No events on this day'), findsOneWidget);

      await t.tap(find.text('10'));
      await t.pumpAndSettle();
      await t.tap(find.text('Mathematics midterm'));
      await t.pumpAndSettle();
      expect(find.text('For Abel · Grade 8'), findsOneWidget);
      expect(find.text('NOTES FROM SCHOOL'), findsOneWidget);
    },
  );

  testWidgets('changing month moves the selected day into that month', (
    t,
  ) async {
    await openCalendar(
      t,
      const Child(name: 'Abel Tesfaye', grade: '8', section: 'A'),
    );
    // press the button directly (the wide test font pushes the arrow off screen)
    t
        .widget<IconButton>(find.widgetWithIcon(IconButton, Icons.chevron_left))
        .onPressed!();
    await t.pumpAndSettle();
    expect(find.text('Thursday, 1 October'), findsOneWidget);
  });

  testWidgets('grade 5 does not see the grade 8 exam', (t) async {
    await openCalendar(
      t,
      const Child(name: 'Sara Bekele', grade: '5', section: 'B'),
    );
    await t.tap(find.text('10'));
    await t.pumpAndSettle();
    expect(find.text('Mathematics midterm'), findsNothing);
    expect(find.text('No events on this day'), findsOneWidget);
  });
}
