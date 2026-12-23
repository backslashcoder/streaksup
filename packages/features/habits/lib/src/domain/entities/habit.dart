import 'dart:math';

import 'package:app_core/app_core.dart';
import 'package:meta/meta.dart';

extension type const HabitId(String value) {
  /// A new random UUID (version 4), the key type of the database.
  factory generate() {
    final random = Random.secure();
    final bytes = List.generate(16, (_) => random.nextInt(256));
    bytes[6] = bytes[6] & 0x0F | 0x40;
    bytes[8] = bytes[8] & 0x3F | 0x80;
    final hex = [
      for (final byte in bytes) byte.toRadixString(16).padLeft(2, '0'),
    ].join();
    return HabitId(
      [
        hex.substring(0, 8),
        hex.substring(8, 12),
        hex.substring(12, 16),
        hex.substring(16, 20),
        hex.substring(20),
      ].join('-'),
    );
  }
}

enum HabitCategory { mindfulness, learning, health, movement, personal }

enum HabitIcon { sun, book, drop, walk, moon, target, spark }

enum HabitTone { violet, mint, coral, blue, gold }

/// Something the user wants to do, and when.
@immutable
final class Habit {
  const new({
    required this.id,
    required this.name,
    required this.category,
    required this.icon,
    required this.tone,
    required this.days,
    required this.start,
    this.description = '',
    this.reminder,
    this.isArchived = false,
  });

  static const Set<Weekday> everyDay = {...Weekday.values};
  static const Set<Weekday> weekdays = {
    Weekday.monday,
    Weekday.tuesday,
    Weekday.wednesday,
    Weekday.thursday,
    Weekday.friday,
  };

  static const maxNameLength = 65;
  static const maxDescriptionLength = 220;

  final HabitId id;
  final String name;
  final String description;
  final HabitCategory category;
  final HabitIcon icon;
  final HabitTone tone;

  /// The days of the week it is scheduled on.
  final Set<Weekday> days;

  /// The first day it counts.
  final LocalDate start;

  final LocalTimeOfDay? reminder;
  final bool isArchived;

  bool isScheduledOn(LocalDate date) =>
      date >= start && days.contains(date.weekday);

  Habit withArchived({required bool isArchived}) => Habit(
    id: id,
    name: name,
    description: description,
    category: category,
    icon: icon,
    tone: tone,
    days: days,
    start: start,
    reminder: reminder,
    isArchived: isArchived,
  );
}
