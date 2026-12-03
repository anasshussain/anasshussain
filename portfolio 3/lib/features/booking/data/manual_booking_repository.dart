import '../domain/booking.dart';

class ManualBookingRepository implements BookingRepository {
  const ManualBookingRepository();

  @override
  Future<Set<DateTime>> bookedSlots() async => const {};

  @override
  Future<BookingStatus> book(ProjectBrief brief, DateTime slotUtc) async =>
      BookingStatus.needsSending;
}