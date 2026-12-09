import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:plantpal/models/my_plant.dart';
import 'package:plantpal/widgets/reusable_widgets.dart';
import 'package:plantpal/widgets/watering.dart';

void main() {
  group('"water every" days boundaries', () {
    // returns the error message, or null when the value is accepted
    Future<String?> check(WidgetTester tester, String days) async {
      final formKey = GlobalKey<FormState>();
      final controller = TextEditingController();
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Form(
              key: formKey,
              child: WaterEveryDaysField(controller: controller),
            ),
          ),
        ),
      );
      await tester.enterText(find.byType(TextFormField), days);
      formKey.currentState!.validate();
      await tester.pump();
      final error = find.textContaining('Enter 1 to');
      return error.evaluate().isEmpty
          ? null
          : (error.evaluate().first.widget as Text).data;
    }

    testWidgets('0 days is rejected', (tester) async {
      expect(await check(tester, '0'), 'Enter 1 to 365 days');
    });

    testWidgets('1 day is accepted', (tester) async {
      expect(await check(tester, '1'), isNull);
    });

    testWidgets('365 days is accepted', (tester) async {
      expect(await check(tester, '365'), isNull);
    });

    testWidgets('366 days is rejected', (tester) async {
      expect(await check(tester, '366'), 'Enter 1 to 365 days');
    });

    testWidgets('blank is accepted and means no reminders', (tester) async {
      expect(await check(tester, ''), isNull);
      expect(parseWaterEveryDays('  '), isNull);
    });
  });

  group('watering colors', () {
    test('red when overdue, yellow today or tomorrow, blue later', () {
      expect(wateringColor(-1), wateringRed);
      expect(wateringColor(0), wateringYellow);
      expect(wateringColor(1), wateringYellow);
      expect(wateringColor(2), wateringBlue);
      expect(wateringColor(null), isNull);
    });
  });

  group('watering status', () {
    // a plant watered every 7 days that is due in [days]
    MyPlant dueIn(int days) => MyPlant(
          id: '1',
          commonName: 'Monstera',
          scientificName: 'Monstera deliciosa',
          waterEveryDays: 7,
          lastWateredAt: DateTime.now().subtract(Duration(days: 7 - days)),
        );

    test('says when the plant needs water', () {
      expect(wateringStatus(dueIn(-3)), 'Water 3 days overdue');
      expect(wateringStatus(dueIn(-1)), 'Water 1 day overdue');
      expect(wateringStatus(dueIn(0)), 'Water today');
      expect(wateringStatus(dueIn(1)), 'Water tomorrow');
      expect(wateringStatus(dueIn(5)), 'Water in 5 days');
      expect(
        wateringStatus(const MyPlant(
          id: '2',
          commonName: 'Fern',
          scientificName: 'Nephrolepis exaltata',
        )),
        'No watering schedule',
      );
    });

    testWidgets('reminder shows the status as a bold heading over the name',
        (tester) async {
      await tester.pumpWidget(const MaterialApp(
        home: Scaffold(
          body: ReminderCard(heading: 'Water today', message: 'Monstera'),
        ),
      ));

      final heading = tester.widget<Text>(find.text('Water today'));
      expect(heading.style?.fontWeight, FontWeight.bold);
      expect(find.text('Monstera'), findsOneWidget);
    });
  });

  group('watering color legend', () {
    Future<void> show(WidgetTester tester, Widget guide) =>
        tester.pumpWidget(MaterialApp(home: Scaffold(body: guide)));

    testWidgets('reminder lists hide "Not due yet"', (tester) async {
      await show(tester, const WateringColorGuide());
      expect(find.text('Not due yet'), findsNothing);
      expect(find.text('Due today or tomorrow'), findsOneWidget);
      expect(find.text('Overdue'), findsOneWidget);
    });

    testWidgets('My Plants shows all three colors', (tester) async {
      await show(tester, const WateringColorGuide(showOnTrack: true));
      expect(find.text('Not due yet'), findsOneWidget);
      expect(find.text('Due today or tomorrow'), findsOneWidget);
      expect(find.text('Overdue'), findsOneWidget);
    });
  });
}
