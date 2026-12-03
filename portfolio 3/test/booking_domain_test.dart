import 'package:flutter_test/flutter_test.dart';
import 'package:portfolio/features/booking/domain/availability.dart';
import 'package:portfolio/features/booking/domain/booking.dart';
import 'package:portfolio/features/booking/domain/booking_message.dart';

void main() {
  const availability = Availability();
  final now = DateTime.utc(2026, 11, 30, 8); // Monday 13:00 in Karachi

  test('slots respect notice, horizon, order and weekly day off', () {
    final slots = availability.openSlots(now);
    expect(slots.isNotEmpty, true);
    for (var i = 0; i < slots.length; i++) {
      final s = slots[i];
      expect(s.isBefore(now.add(const Duration(hours: 12))), false);
      expect(s.isAfter(now.add(const Duration(days: 30))), false);
      expect(s.add(const Duration(hours: 5)).weekday == DateTime.sunday, false);
      if (i > 0) expect(s.isAfter(slots[i - 1]), true);
    }
    // First slot is Tuesday 11:00 PKT = 06:00 UTC.
    expect(slots.first, DateTime.utc(2026, 12, 1, 6));
  });

  test('booked slots disappear', () {
    final first = availability.openSlots(now).first;
    final rest = availability.openSlots(now, booked: {first});
    expect(rest.contains(first), false);
  });

  test('grouping by day keeps every slot', () {
    final slots = availability.openSlots(now);
    final grouped = Availability.byLocalDay(slots);
    expect(grouped.values.expand((e) => e).length, slots.length);
  });

  test('validators', () {
    expect(Validators.email('a@b.com'), null);
    expect(Validators.email('a@b') == null, false);
    expect(Validators.email('a b@c.com') == null, false);
    expect(Validators.name(' a ') == null, false);
    expect(Validators.name('Ali'), null);
    expect(Validators.idea('short') == null, false);
    expect(Validators.idea('A marketplace app'), null);
    expect(Validators.choice(null) == null, false);
  });

  test('links are encoded safely', () {
    final mail = BookingMessage.mailto('me@x.com', 'a & b=c\nd');
    expect(mail.contains('a%20%26%20b%3Dc%0Ad'), true);
    final cal = BookingMessage.googleCalendar(
      'AH',
      DateTime.utc(2026, 12, 1, 6),
    );
    expect(
      Uri.parse(cal).queryParameters['dates'],
      '20261201T060000Z/20261201T063000Z',
    );
  });
}
