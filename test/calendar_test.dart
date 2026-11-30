import 'package:flutter_test/flutter_test.dart';
import 'package:reclaim/core/calendar.dart';
import 'package:timezone/data/latest.dart' as data;
import 'package:timezone/timezone.dart' as tz;

void main() {
  data.initializeTimeZones();
  final zone = tz.getLocation('America/New_York');
  test('spring gap advances to first valid minute', () {
    expect(
      wallTimeUtc(LocalDate.parse('2024-03-10'), 150, zone),
      DateTime.utc(2024, 3, 10, 7),
    );
  });
  test('autumn fold chooses first instant', () {
    expect(
      wallTimeUtc(LocalDate.parse('2024-11-03'), 90, zone),
      DateTime.utc(2024, 11, 3, 5, 30),
    );
  });
  test('today uses the injected zone and clock', () {
    expect(
      AppClock(zone, now: () => DateTime.utc(2024, 3, 1, 1)).today.toString(),
      '2024-02-29',
    );
    expect(() => LocalDate.parse('2024-02-30'), throwsFormatException);
  });
}
