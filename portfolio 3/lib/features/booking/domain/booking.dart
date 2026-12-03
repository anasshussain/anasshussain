class ProjectBrief {
  const ProjectBrief({
    this.name = '',
    this.email = '',
    this.idea = '',
    this.timeline,
    this.budget,
  });

  final String name;
  final String email;
  final String idea;
  final String? timeline;
  final String? budget;

  static const timelines = [
    'As soon as possible',
    'Within a month',
    'In 1–3 months',
    'Just exploring',
  ];

  static const budgets = [
    'Under \$1K',
    '\$1K–\$5K',
    '\$5K–\$10K',
    '\$10K+',
    'Not sure yet',
  ];
}

abstract final class Validators {
  static final _email = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]{2,}$');

  static String? name(String? v) {
    final t = (v ?? '').trim();
    if (t.length < 2) return 'Please enter your name';
    return t.length > 80 ? 'Name is too long' : null;
  }

  static String? email(String? v) {
    final t = (v ?? '').trim();
    return t.length <= 254 && _email.hasMatch(t) ? null : 'Enter a valid email';
  }

  static String? idea(String? v) {
    final t = (v ?? '').trim();
    if (t.length < 10) return 'A sentence or two helps (10+ characters)';
    return t.length > 1500 ? 'Please keep it under 1500 characters' : null;
  }

  static String? choice(String? v) => v == null ? 'Please select one' : null;
}

enum BookingStatus {
  confirmed,
  needsSending,
}

enum BookingError { slotTaken, rateLimited, invalid, network }

class BookingException implements Exception {
  const BookingException(this.error);
  final BookingError error;
}

abstract interface class BookingRepository {
  Future<Set<DateTime>> bookedSlots();

  Future<BookingStatus> book(ProjectBrief brief, DateTime slotUtc);
}