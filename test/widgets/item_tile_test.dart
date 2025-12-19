import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:CuentaMelo/models/item.dart';
import 'package:CuentaMelo/widgets/item_tile.dart';
import 'package:CuentaMelo/theme/my_colors.dart';

void main() {
  testWidgets('ItemTile displays name, emoji and count correctly', (
    WidgetTester tester,
  ) async {
    final item = Item(
      id: '1',
      name: 'Super Bananas',
      emoji: '🍌',
      entries: [TrackerEntry(quantity: 10, date: DateTime.now())],
    );

    await tester.pumpWidget(
      MaterialApp(
        theme: ThemeData.light().copyWith(extensions: [MyColors.light]),
        home: Scaffold(
          body: ItemTile(
            item: item,
            onAddEntry: () {},
            onDelete: () {},
            onEdit: () {},
            onEmojiTap: () {},
          ),
        ),
      ),
    );

    expect(find.text('Super Bananas'), findsOneWidget);
    expect(find.text('🍌'), findsOneWidget);
    expect(find.text('10'), findsOneWidget);
  });

  testWidgets('Clicking ADD button triggers callback', (
    WidgetTester tester,
  ) async {
    bool wasIncrementClicked = false;

    final item = Item(id: '1', name: 'Test', emoji: 'T');

    await tester.pumpWidget(
      MaterialApp(
        theme: ThemeData.light().copyWith(extensions: [MyColors.light]),
        home: Scaffold(
          body: ItemTile(
            item: item,
            onAddEntry: () {
              wasIncrementClicked = true;
            },
            onDelete: () {},
            onEdit: () {},
            onEmojiTap: () {},
          ),
        ),
      ),
    );

    await tester.tap(find.text('ADD'));

    await tester.pump();

    expect(wasIncrementClicked, true);
  });
}
