import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:CuentaMelo/models/item.dart';
import 'package:CuentaMelo/widgets/stats_popularity_card.dart';
import 'package:CuentaMelo/theme/my_colors.dart';

void main() {
  testWidgets('StatsPopularityCard displays correct popularity metrics', (
    WidgetTester tester,
  ) async {
    // 3 entries at 10 AM (Monday), 2 entries at 3 PM (Friday)
    final mon10am = DateTime(2023, 1, 2, 10, 0); // Jan 2, 2023 is a Monday
    final fri3pm = DateTime(2023, 1, 6, 15, 0); // Jan 6, 2023 is a Friday

    final item = Item(
      id: '1',
      name: 'Test Item',
      emoji: '⏱️',
      entries: [
        TrackerEntry(quantity: 1, date: mon10am),
        TrackerEntry(quantity: 1, date: mon10am),
        TrackerEntry(quantity: 1, date: mon10am),
        TrackerEntry(quantity: 1, date: fri3pm),
        TrackerEntry(quantity: 1, date: fri3pm),
      ],
    );

    await tester.pumpWidget(
      MaterialApp(
        theme: ThemeData.light().copyWith(extensions: [MyColors.light]),
        home: Scaffold(body: StatsPopularityCard(item: item)),
      ),
    );

    expect(find.text('Your most popular'), findsOneWidget);
    // 10 AM calculation
    expect(find.text('10 AM'), findsOneWidget);
    // Monday calculation
    expect(find.text('Monday'), findsOneWidget);
  });

  testWidgets('StatsPopularityCard displays empty state', (
    WidgetTester tester,
  ) async {
    final item = Item(id: '1', name: 'Empty', emoji: '🫥');

    await tester.pumpWidget(
      MaterialApp(
        theme: ThemeData.light().copyWith(extensions: [MyColors.light]),
        home: Scaffold(body: StatsPopularityCard(item: item)),
      ),
    );

    // Should return SizedBox.shrink() -> nothing found
    expect(find.text('Your most popular'), findsNothing);
  });
}
