import 'dart:convert';

class TrackerEntry {
  final int quantity;
  final DateTime date;
  final String note;
  final double? latitude;
  final double? longitude;

  TrackerEntry({
    required this.quantity,
    required this.date,
    this.note = "",
    this.latitude,
    this.longitude,
  });

  Map<String, dynamic> toMap() {
    return {
      'quantity': quantity,
      'date': date.toIso8601String(),
      'note': note,
      'latitude': latitude,
      'longitude': longitude,
    };
  }

  factory TrackerEntry.fromMap(Map<String, dynamic> map) {
    return TrackerEntry(
      quantity: map['quantity'] ?? 1,
      date: DateTime.parse(map['date']),
      note: map['note'] ?? '',
      latitude: map['latitude'],
      longitude: map['longitude'],
    );
  }
}

class Item {
  final String id;
  String name;
  String emoji;
  List<TrackerEntry> entries;

  Item({
    required this.id,
    required this.name,
    this.emoji = '📝',
    List<TrackerEntry>? entries,
  }) : entries = entries ?? [];

  int get count {
    return entries.fold(0, (sum, entry) => sum + entry.quantity);
  }

  DateTime? get firstEntryDate {
    if (entries.isEmpty) return null;
    return entries.map((e) => e.date).reduce((a, b) => a.isBefore(b) ? a : b);
  }

  DateTime? get lastEntryDate {
    if (entries.isEmpty) return null;
    return entries.map((e) => e.date).reduce((a, b) => a.isAfter(b) ? a : b);
  }

  double get averagePerDay {
    if (entries.isEmpty) return 0.0;
    final first = firstEntryDate!;
    final last = lastEntryDate!;
    final days = last.difference(first).inDays + 1;
    return count / days;
  }

  MapEntry<DateTime, int>? get maxDay {
    if (entries.isEmpty) return null;

    final Map<DateTime, int> dailyTotals = {};
    for (var entry in entries) {
      // Key by YYYY-MM-DD (normalized DateTime)
      final date = DateTime(entry.date.year, entry.date.month, entry.date.day);
      dailyTotals[date] = (dailyTotals[date] ?? 0) + entry.quantity;
    }

    if (dailyTotals.isEmpty) return null;

    var maxEntry = dailyTotals.entries.first;
    for (var entry in dailyTotals.entries) {
      if (entry.value > maxEntry.value) {
        maxEntry = entry;
      }
    }
    return maxEntry;
  }

  int? get mostPopularHour {
    if (entries.isEmpty) return null;
    final Map<int, int> counts = {};
    for (var e in entries) {
      counts[e.date.hour] = (counts[e.date.hour] ?? 0) + e.quantity;
    }
    return counts.entries.reduce((a, b) => a.value >= b.value ? a : b).key;
  }

  int? get mostPopularDayOfWeek {
    if (entries.isEmpty) return null;
    final Map<int, int> counts = {};
    for (var e in entries) {
      counts[e.date.weekday] = (counts[e.date.weekday] ?? 0) + e.quantity;
    }
    return counts.entries.reduce((a, b) => a.value >= b.value ? a : b).key;
  }

  List<int> get distributionByDayOfWeek {
    final dist = List<int>.filled(7, 0);
    for (var e in entries) {
      if (e.date.weekday >= 1 && e.date.weekday <= 7) {
        dist[e.date.weekday - 1] += e.quantity;
      }
    }
    return dist;
  }

  List<int> get distributionByHour {
    final dist = List<int>.filled(24, 0);
    for (var e in entries) {
      if (e.date.hour >= 0 && e.date.hour < 24) {
        dist[e.date.hour] += e.quantity;
      }
    }
    return dist;
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'emoji': emoji,
      'entries': entries.map((x) => x.toMap()).toList(),
    };
  }

  factory Item.fromMap(Map<String, dynamic> map) {
    return Item(
      id: map['id'] as String,
      name: map['name'] as String,
      emoji: map['emoji'] as String,
      entries: map['entries'] != null
          ? List<TrackerEntry>.from(
              (map['entries'] as List).map((x) => TrackerEntry.fromMap(x)),
            )
          : [],
    );
  }

  String toJson() => json.encode(toMap());
  factory Item.fromJson(String source) => Item.fromMap(json.decode(source));
}
