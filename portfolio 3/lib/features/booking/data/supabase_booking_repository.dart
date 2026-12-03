import 'dart:convert';
import '../../../core/platform/web_bridge.dart';
import '../domain/booking.dart';

class SupabaseBookingRepository implements BookingRepository {
  const SupabaseBookingRepository(this.url, this.anonKey);

  final String url;
  final String anonKey;

  Future<String> _rpc(String name, Map<String, Object?> args) async {
    final HttpResult res;
    try {
      res = await WebBridge.postJson(
        '$url/rest/v1/rpc/$name',
        jsonEncode(args),
        {
          'apikey': anonKey,
          if (anonKey.startsWith('eyJ')) 'Authorization': 'Bearer $anonKey',
        },
      );
    } catch (_) {
      throw const BookingException(BookingError.network);
    }
    if (res.status >= 200 && res.status < 300) return res.body;
    throw BookingException(switch (res.body) {
      final b when b.contains('SLOT_TAKEN') => BookingError.slotTaken,
      final b when b.contains('RATE_LIMITED') => BookingError.rateLimited,
      final b when b.contains('INVALID') => BookingError.invalid,
      _ => BookingError.network,
    });
  }

  @override
  Future<Set<DateTime>> bookedSlots() async {
    final rows = jsonDecode(await _rpc('booked_slots', {})) as List<Object?>;
    return {for (final r in rows) DateTime.parse(r! as String).toUtc()};
  }

  @override
  Future<BookingStatus> book(ProjectBrief brief, DateTime slotUtc) async {
    await _rpc('create_booking', {
      'p_name': brief.name.trim(),
      'p_email': brief.email.trim(),
      'p_idea': brief.idea.trim(),
      'p_timeline': brief.timeline,
      'p_budget': brief.budget,
      'p_slot': slotUtc.toUtc().toIso8601String(),
    });
    return BookingStatus.confirmed;
  }
}