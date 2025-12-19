import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:CuentaMelo/models/item.dart';
import 'package:CuentaMelo/widgets/stats_summary_card.dart';
import 'package:CuentaMelo/theme/my_colors.dart';

void main() {
  testWidgets('StatsSummaryCard displays correct metrics', (
    WidgetTester tester,
  ) async {
    final date1 = DateTime(2023, 1, 1);
    final date2 = DateTime(2023, 1, 5); // 5 days span
    // 2 entries on day 1 (total 15), 1 entry on day 5 (quantity 5)
    // Total: 20
    // Max single day: 15
    // Avg: 20 / 5 = 4.0

    final item = Item(
      id: '1',
      name: 'Test Item',
      emoji: '🧪',
      entries: [
        TrackerEntry(quantity: 10, date: date1),
        TrackerEntry(quantity: 5, date: date1),
        TrackerEntry(quantity: 5, date: date2),
      ],
    );

    await tester.pumpWidget(
      MaterialApp(
        theme: ThemeData.light().copyWith(extensions: [MyColors.light]),
        home: Scaffold(body: StatsSummaryCard(item: item)),
      ),
    );

    expect(find.text('At a Glance'), findsOneWidget);
    expect(find.text('20'), findsOneWidget); // Total count
    expect(find.text('4.0'), findsOneWidget); // Average
    expect(find.text('15'), findsOneWidget); // Max in one day
    expect(
      find.text('Jan 1, 2023'),
      findsNWidgets(2),
    ); // First entry AND Max day date
    expect(find.text('Jan 5, 2023'), findsOneWidget); // Last entry
  });

  testWidgets('StatsSummaryCard displays empty state', (
    WidgetTester tester,
  ) async {
    final item = Item(id: '1', name: 'Empty', emoji: '🫥');

    await tester.pumpWidget(
      MaterialApp(
        theme: ThemeData.light().copyWith(extensions: [MyColors.light]),
        home: Scaffold(body: StatsSummaryCard(item: item)),
      ),
    );

    expect(find.text('No entries yet'), findsOneWidget);
  });
}
