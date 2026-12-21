import 'package:intl/intl.dart';

class EcoFormat {
  EcoFormat._();

  static String greeting(DateTime now) {
    final h = now.hour;
    if (h < 12) return 'Good morning';
    if (h < 18) return 'Good afternoon';
    return 'Good evening';
  }

  static String date(DateTime d) => DateFormat('d MMM yyyy').format(d);
  static String dateTime(DateTime d) => DateFormat('d MMM yyyy, h:mm a').format(d);
  static String time(DateTime d) => DateFormat('h:mm a').format(d);
  static String weekdayDate(DateTime d) => DateFormat('EEE, d MMM').format(d);

  static String distance(double km) {
    if (km < 1) return '${(km * 1000).round()} m';
    return '${km.toStringAsFixed(1)} km';
  }

  static DateTime dayOnly(DateTime d) => DateTime(d.year, d.month, d.day);

  /// "Today", "Tomorrow", "Yesterday" or a date.
  static String dayLabel(DateTime d, {DateTime? now}) {
    final today = dayOnly(now ?? DateTime.now());
    final diff = dayOnly(d).difference(today).inDays;
    if (diff == 0) return 'Today';
    if (diff == 1) return 'Tomorrow';
    if (diff == -1) return 'Yesterday';
    return weekdayDate(d);
  }

  /// Grouping label for notification history.
  static String pastGroup(DateTime d, {DateTime? now}) {
    final diff = dayOnly(now ?? DateTime.now()).difference(dayOnly(d)).inDays;
    if (diff <= 0) return 'Today';
    if (diff == 1) return 'Yesterday';
    if (diff < 7) return 'This week';
    return 'Earlier';
  }

  static String relative(DateTime d, {DateTime? now}) {
    final diff = (now ?? DateTime.now()).difference(d);
    if (diff.inMinutes < 1) return 'Just now';
    if (diff.inMinutes < 60) return '${diff.inMinutes} min ago';
    if (diff.inHours < 24) return '${diff.inHours} h ago';
    if (diff.inDays < 7) return '${diff.inDays} d ago';
    return date(d);
  }
}
