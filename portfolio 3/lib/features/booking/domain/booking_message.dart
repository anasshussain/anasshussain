import 'availability.dart';
import 'booking.dart';

abstract final class BookingMessage {
  static String text(ProjectBrief b, DateTime slotUtc) => [
    'Discovery call request',
    'Name: ${b.name.trim()}',
    'Email: ${b.email.trim()}',
    'Time (UTC): ${slotUtc.toUtc().toIso8601String()}',
    'Timeline: ${b.timeline}',
    'Budget: ${b.budget}',
    '',
    'Project: ${b.idea.trim()}',
  ].join('\n');

  static String mailto(String to, String body) =>
      'mailto:$to?subject=${Uri.encodeComponent('Discovery call request')}'
      '&body=${Uri.encodeComponent(body)}';

  static String whatsapp(String number, String body) =>
      'https://wa.me/$number?text=${Uri.encodeComponent(body)}';

  static String googleCalendar(String host, DateTime slotUtc) {
    String stamp(DateTime d) =>
        '${d.toUtc().toIso8601String().split('.').first.replaceAll(RegExp('[-:]'), '').replaceAll('Z', '')}Z';
    return Uri.https('calendar.google.com', '/calendar/render', {
      'action': 'TEMPLATE',
      'text': 'Project discovery call with $host',
      'dates':
          '${stamp(slotUtc)}/${stamp(slotUtc.add(Availability.callLength))}',
    }).toString();
  }
}