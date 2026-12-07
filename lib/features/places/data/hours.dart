// Opening hours: the data rows and the "open now" calculation.

/// One opening period of one day. Times are minutes after midnight.
/// [day] follows the database: 0 = Sunday ... 6 = Saturday.
class DayHours {
  const DayHours({
    required this.day,
    required this.opens,
    required this.closes,
    required this.closed,
  });

  final int day;
  final int? opens;
  final int? closes;
  final bool closed;

  /// Closing after midnight is stored as closes <= opens.
  bool get overnight => !closed && opens != null && closes != null && closes! <= opens!;

  factory DayHours.fromJson(Map<String, dynamic> json) => DayHours(
        day: (json['day_of_week'] as num).toInt(),
        opens: _minutes(json['opens_at']),
        closes: _minutes(json['closes_at']),
        closed: (json['is_closed'] as bool?) ?? false,
      );

  /// "10:00:00" -> 600.
  static int? _minutes(Object? value) {
    if (value == null) return null;
    final parts = '$value'.split(':');
    if (parts.length < 2) return null;
    final h = int.tryParse(parts[0]);
    final m = int.tryParse(parts[1]);
    if (h == null || m == null) return null;
    return h * 60 + m;
  }
}

/// Whether a place is open, and when that changes.
class OpenStatus {
  const OpenStatus({required this.isOpen, this.closesAt});

  final bool isOpen;

  /// Minutes after midnight when it closes (only when open).
  final int? closesAt;
}

/// The time in Damascus now (UTC+3 all year), whatever the phone's zone is.
DateTime damascusNow() => DateTime.now().toUtc().add(const Duration(hours: 3));

/// Null when the place has no hours at all.
OpenStatus? openStatusOf(List<DayHours> hours, [DateTime? damascusTime]) {
  if (hours.isEmpty) return null;
  final now = damascusTime ?? damascusNow();
  final today = now.weekday % 7; // Dart: Mon=1..Sun=7 -> Sun=0
  final yesterday = (today + 6) % 7;
  final m = now.hour * 60 + now.minute;

  for (final h in hours) {
    if (h.closed || h.opens == null || h.closes == null) continue;
    if (h.day == today) {
      if (h.overnight) {
        if (m >= h.opens!) return OpenStatus(isOpen: true, closesAt: h.closes);
      } else if (m >= h.opens! && m < h.closes!) {
        return OpenStatus(isOpen: true, closesAt: h.closes);
      }
    }
    if (h.day == yesterday && h.overnight && m < h.closes!) {
      return OpenStatus(isOpen: true, closesAt: h.closes);
    }
  }
  return const OpenStatus(isOpen: false);
}

/// "10:00 AM" / "١٠:٠٠ ص" style text. [ar] picks the Arabic am/pm marks.
String formatMinutes(int minutes, {required bool ar}) {
  final h24 = (minutes ~/ 60) % 24;
  final min = minutes % 60;
  final pm = h24 >= 12;
  var h = h24 % 12;
  if (h == 0) h = 12;
  final mm = min.toString().padLeft(2, '0');
  final mark = ar ? (pm ? 'م' : 'ص') : (pm ? 'PM' : 'AM');
  return '$h:$mm $mark';
}
