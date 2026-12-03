import 'package:flutter/foundation.dart';

import '../domain/availability.dart';
import '../domain/booking.dart';

enum BookingStep { details, schedule, review, done }

class BookingController extends ChangeNotifier {
  BookingController(this._repo, {this.availability = const Availability()});

  final BookingRepository _repo;
  final Availability availability;

  BookingStep step = BookingStep.details;
  ProjectBrief brief = const ProjectBrief();
  Map<DateTime, List<DateTime>> days = const {};
  DateTime? day;
  DateTime? slot;
  BookingStatus? status;
  String? error;
  bool busy = false;
  bool loadFailed = false;
  bool _disposed = false;

  Future<void> submitDetails(ProjectBrief value) async {
    brief = value;
    error = null;
    _go(BookingStep.schedule);
    await loadSlots();
  }

  Future<void> loadSlots() async {
    busy = true;
    loadFailed = false;
    _notify();
    try {
      final booked = await _repo.bookedSlots();
      days = Availability.byLocalDay(
        availability.openSlots(DateTime.now(), booked: booked),
      );
      if (!days.containsKey(day)) day = days.keys.firstOrNull;
      if (!(days[day]?.contains(slot) ?? false)) slot = null;
    } catch (_) {
      loadFailed = true;
      days = const {};
    }
    busy = false;
    _notify();
  }

  void selectDay(DateTime value) {
    day = value;
    slot = null;
    _notify();
  }

  void selectSlot(DateTime value) {
    slot = value;
    error = null;
    _go(BookingStep.review);
  }

  void back(BookingStep to) {
    error = null;
    _go(to);
  }

  Future<void> confirm() async {
    final chosen = slot;
    if (busy || chosen == null) return; // blocks double submits
    busy = true;
    error = null;
    _notify();
    try {
      status = await _repo.book(brief, chosen);
      busy = false;
      _go(BookingStep.done);
    } on BookingException catch (e) {
      busy = false;
      error = switch (e.error) {
        BookingError.slotTaken =>
          'That time was just booked. Please pick another one.',
        BookingError.rateLimited =>
          'Too many requests right now. Please try again later.',
        BookingError.invalid =>
          'The server rejected these details. Please check them and retry.',
        BookingError.network =>
          'Could not reach the server. Check your connection and retry.',
      };
      if (e.error == BookingError.slotTaken) {
        slot = null;
        step = BookingStep.schedule;
        await loadSlots();
      } else {
        _notify();
      }
    }
  }

  void _go(BookingStep next) {
    step = next;
    _notify();
  }

  void _notify() {
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
