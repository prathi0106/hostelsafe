import 'package:material_ui/material_ui.dart';

/// Simple formatting helpers for dates and times shown in the UI.
class DateFormatter {
  DateFormatter._();

  static String formatTimeOfDay(TimeOfDay time) {
    final hour24 = time.hour;
    final period = hour24 >= 12 ? 'PM' : 'AM';
    final hour12 = hour24 % 12 == 0 ? 12 : hour24 % 12;
    final minute = time.minute.toString().padLeft(2, '0');
    return '$hour12:$minute $period';
  }

  static String formatDateTime(DateTime dateTime) {
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    final month = months[dateTime.month - 1];
    final day = dateTime.day;
    final timeText = formatTimeOfDay(
      TimeOfDay(hour: dateTime.hour, minute: dateTime.minute),
    );
    return '$month $day, $timeText';
  }
}
