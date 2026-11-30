import 'package:timezone/timezone.dart' as tz;

/// A calendar label. UTC is used only for Gregorian arithmetic on its fields.
final class LocalDate implements Comparable<LocalDate> {
  const LocalDate._(this.value);
  factory LocalDate.fromFields(DateTime fields) =>
      LocalDate._(DateTime.utc(fields.year, fields.month, fields.day));
  factory LocalDate.parse(String text) {
    final date = LocalDate.fromFields(DateTime.parse(text));
    if (date.toString() != text) throw FormatException('Invalid calendar date');
    return date;
  }
  final DateTime value;
  LocalDate plusDays(int days) => LocalDate._(value.add(Duration(days: days)));
  @override
  int compareTo(LocalDate other) => value.compareTo(other.value);
  @override
  String toString() => value.toIso8601String().split('T').first;
  @override
  bool operator ==(Object other) => other is LocalDate && value == other.value;
  @override
  int get hashCode => value.hashCode;
}

class AppClock {
  AppClock(this.zone, {DateTime Function()? now}) : _now = now ?? DateTime.now;
  final tz.Location zone;
  final DateTime Function() _now;
  DateTime get nowUtc => _now().toUtc();
  LocalDate get today => LocalDate.fromFields(tz.TZDateTime.from(nowUtc, zone));
}

/// Validate candidate offsets against the actual zone. The earliest match wins
/// during a fold. Walk forward from a gap to the first representable minute.
DateTime wallTimeUtc(LocalDate date, int minute, tz.Location zone) {
  RangeError.checkValueInInterval(minute, 0, 1439);
  final offsets = {Duration.zero, ...zone.zones.map((z) => z.offset)}.toList()
    ..sort((a, b) => b.compareTo(a));
  var wall = date.value.add(Duration(minutes: minute));
  for (var i = 0; i <= 1440; i++, wall = wall.add(const Duration(minutes: 1))) {
    for (final offset in offsets) {
      final candidate = wall.subtract(offset);
      if (zone.timeZone(candidate.millisecondsSinceEpoch).offset == offset) {
        return candidate;
      }
    }
  }
  throw StateError('Unable to resolve calendar time');
}
