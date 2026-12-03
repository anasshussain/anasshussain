class Availability {
  const Availability({
    this.hostOffset = const Duration(hours: 5), // Pakistan, no DST
    this.times = const [(11, 0), (12, 0), (18, 0), (18, 30), (21, 0)],
    this.weekdays = const {1, 2, 3, 4, 5, 6}, // Monday..Saturday
    this.minNotice = const Duration(hours: 12),
    this.horizonDays = 30,
  });

  static const callLength = Duration(minutes: 30);

  final Duration hostOffset;
  final List<(int, int)> times;
  final Set<int> weekdays;
  final Duration minNotice;
  final int horizonDays;

  List<DateTime> openSlots(DateTime now, {Set<DateTime> booked = const {}}) {
    final nowUtc = now.toUtc();
    final earliest = nowUtc.add(minNotice);
    final latest = nowUtc.add(Duration(days: horizonDays));
    final hostNow = nowUtc.add(hostOffset);
    final taken = {for (final b in booked) b.toUtc().millisecondsSinceEpoch};

    return [
          for (var d = 0; d <= horizonDays; d++)
            for (final (h, m) in times)
              if (weekdays.contains(
                DateTime.utc(
                  hostNow.year,
                  hostNow.month,
                  hostNow.day + d,
                ).weekday,
              ))
                DateTime.utc(
                  hostNow.year,
                  hostNow.month,
                  hostNow.day + d,
                  h,
                  m,
                ).subtract(hostOffset),
        ]
        .where(
          (s) =>
              !s.isBefore(earliest) &&
              !s.isAfter(latest) &&
              !taken.contains(s.millisecondsSinceEpoch),
        )
        .toList()
      ..sort();
  }

  static Map<DateTime, List<DateTime>> byLocalDay(List<DateTime> slots) {
    final days = <DateTime, List<DateTime>>{};
    for (final slot in slots) {
      final l = slot.toLocal();
      days.putIfAbsent(DateTime(l.year, l.month, l.day), () => []).add(slot);
    }
    return days;
  }
}