import 'package:flutter_test/flutter_test.dart';
import 'package:CuentaMelo/models/item.dart';

void main() {
  // 'group' helps organize multiple tests for the same class
  group('Item Model Tests', () {
    test('New item should have 0 count initially', () {
      final item = Item(id: '1', name: 'Test Item');

      expect(item.count, 0);
      expect(item.entries.isEmpty, true);
    });

    test('Item count should sum up all entry quantities', () {
      final item = Item(
        id: '1',
        name: 'Bananas',
        entries: [
          TrackerEntry(quantity: 2, date: DateTime.now()),
          TrackerEntry(quantity: 5, date: DateTime.now()),
        ],
      );

      expect(item.count, 7);
    });
  });

  group('Item Serialization Tests', () {
    test('toMap -> fromMap cycle returns identical Item', () {
      final originalDate = DateTime.now();

      final originalItem = Item(
        id: 'test_id_42',
        name: 'Hiking',
        emoji: '🥾',
        entries: [
          TrackerEntry(
            quantity: 5,
            date: originalDate,
            note: 'Mountain trail',
            latitude: 51.1739726374,
            longitude: -1.82237671048,
          ),
          TrackerEntry(
            quantity: 1,
            date: originalDate.add(const Duration(days: 1)),
            note: 'Quick walk',
          ),
        ],
      );

      final Map<String, dynamic> map = originalItem.toMap();
      final Item reconstructedItem = Item.fromMap(map);

      expect(reconstructedItem.id, originalItem.id);
      expect(reconstructedItem.name, originalItem.name);
      expect(reconstructedItem.emoji, originalItem.emoji);

      expect(reconstructedItem.entries.length, originalItem.entries.length);

      final originalEntry = originalItem.entries[0];
      final newEntry = reconstructedItem.entries[0];

      expect(newEntry.quantity, originalEntry.quantity);
      expect(newEntry.note, originalEntry.note);
      expect(newEntry.latitude, originalEntry.latitude);
      expect(newEntry.longitude, originalEntry.longitude);

      expect(
        newEntry.date.toIso8601String(),
        originalEntry.date.toIso8601String(),
      );
    });
  });

  group('TrackerEntry Serialization Tests', () {
    test('toMap -> fromMap cycle returns identical TrackerEntry', () {
      final originalDate = DateTime.now();
      final originalEntry = TrackerEntry(
        quantity: 42,
        date: originalDate,
        note: 'Testing improbability drive',
        latitude: 51.512,
        longitude: -0.11938,
      );

      final map = originalEntry.toMap();
      final newEntry = TrackerEntry.fromMap(map);

      expect(newEntry.quantity, 42);
      expect(newEntry.note, 'Testing improbability drive');
      expect(newEntry.latitude, 51.512);
      expect(newEntry.longitude, -0.11938);

      expect(newEntry.date.toIso8601String(), originalDate.toIso8601String());
    });

    test('TrackerEntry handles null location fields gracefully', () {
      final originalEntry = TrackerEntry(
        quantity: 1,
        date: DateTime.now(),
        note: 'Just a note',
      );

      final map = originalEntry.toMap();
      final newEntry = TrackerEntry.fromMap(map);

      expect(newEntry.note, 'Just a note');

      // Verify nulls are preserved and don't crash the app or become 0.0
      expect(newEntry.latitude, isNull);
      expect(newEntry.longitude, isNull);
    });
  });

  group('Item Metrics Tests', () {
    test('Metrics return appropriate defaults when no entries exist', () {
      final item = Item(id: '1', name: 'Empty');

      expect(item.firstEntryDate, isNull);
      expect(item.lastEntryDate, isNull);
      expect(item.averagePerDay, 0.0);
      expect(item.maxDay, isNull);
      expect(item.mostPopularHour, isNull);
      expect(item.mostPopularDayOfWeek, isNull);
    });

    test('Dates are correctly identified', () {
      final d1 = DateTime(2023, 1, 1);
      final d2 = DateTime(2023, 1, 5);
      final item = Item(
        id: '1',
        name: 'Dates',
        entries: [
          TrackerEntry(quantity: 1, date: d2),
          TrackerEntry(quantity: 1, date: d1),
        ],
      );

      expect(item.firstEntryDate, d1);
      expect(item.lastEntryDate, d2);
    });

    test('Average per day is calculated correctly', () {
      final d1 = DateTime(2023, 1, 1);
      final d2 = DateTime(2023, 1, 5); // 5 days span
      // total 10 over 5 days = 2.0
      final item = Item(
        id: '1',
        name: 'Avg',
        entries: [
          TrackerEntry(quantity: 5, date: d1),
          TrackerEntry(quantity: 5, date: d2),
        ],
      );

      expect(item.averagePerDay, 2.0);
    });

    test('Max day finds day with highest total quantity', () {
      final d1 = DateTime(2023, 1, 1);
      final d2 = DateTime(2023, 1, 2);

      final item = Item(
        id: '1',
        name: 'Max',
        entries: [
          TrackerEntry(quantity: 5, date: d1),
          TrackerEntry(quantity: 5, date: d1), // d1 total = 10
          TrackerEntry(quantity: 8, date: d2), // d2 total = 8
        ],
      );

      final max = item.maxDay!;
      expect(max.value, 10);
      expect(max.key, DateTime(2023, 1, 1));
    });

    test(
      'Most popular hour finds hour with most entry occurrences (by quantity)',
      () {
        final d1 = DateTime(2023, 1, 1, 10, 0); // 10 AM
        final d2 = DateTime(2023, 1, 1, 15, 0); // 3 PM

        final item = Item(
          id: '1',
          name: 'Hour',
          entries: [
            TrackerEntry(quantity: 1, date: d1),
            TrackerEntry(quantity: 1, date: d1), // 10 AM count = 2
            TrackerEntry(quantity: 5, date: d2), // 3 PM count = 5
          ],
        );

        // We implemented logic to sum quantity per hour, not just count of entries
        expect(item.mostPopularHour, 15);
      },
    );

    test('Most popular day of week finds weekday with most quantity', () {
      final mon = DateTime(2023, 1, 2); // Monday
      final wed = DateTime(2023, 1, 4); // Wednesday

      final item = Item(
        id: '1',
        name: 'Weekday',
        entries: [
          TrackerEntry(quantity: 10, date: mon),
          TrackerEntry(quantity: 5, date: wed),
        ],
      );

      // Monday = 1, Wednesday = 3
      expect(item.mostPopularDayOfWeek, 1);
    });
  });

  group('Distribution Metrics Tests', () {
    test('Distribution by day of week counts entries weighted by quantity', () {
      final mon = DateTime(2023, 1, 2); // Monday
      final sun = DateTime(2023, 1, 8); // Sunday

      final item = Item(
        id: '1',
        name: 'Dist Day',
        entries: [
          TrackerEntry(quantity: 2, date: mon),
          TrackerEntry(quantity: 3, date: mon), // Mon total = 5
          TrackerEntry(quantity: 1, date: sun), // Sun total = 1
        ],
      );

      final dist = item.distributionByDayOfWeek;
      expect(dist.length, 7);
      expect(dist[0], 5); // Monday
      expect(dist[6], 1); // Sunday
      expect(dist[1], 0); // Tuesday (empty)
    });

    test('Distribution by hour counts entries weighted by quantity', () {
      final d1 = DateTime(2023, 1, 1, 0, 0); // 12 AM
      final d2 = DateTime(2023, 1, 1, 23, 59); // 11 PM

      final item = Item(
        id: '1',
        name: 'Dist Hour',
        entries: [
          TrackerEntry(quantity: 10, date: d1), // 12 AM total = 10
          TrackerEntry(quantity: 5, date: d2), // 23 PM total = 5
        ],
      );

      final dist = item.distributionByHour;
      expect(dist.length, 24);
      expect(dist[0], 10); // 0th hour
      expect(dist[23], 5); // 23rd hour
      expect(dist[12], 0); // 12th hour (empty)
    });

    test('Distributions return zeros for empty item', () {
      final item = Item(id: '1', name: 'Empty');
      expect(item.distributionByDayOfWeek, List.filled(7, 0));
      expect(item.distributionByHour, List.filled(24, 0));
    });
  });
}
