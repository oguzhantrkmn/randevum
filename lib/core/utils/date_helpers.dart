import 'package:intl/intl.dart';

class DateHelpers {
  DateHelpers._();

  static final DateFormat _dateFormat = DateFormat('dd.MM.yyyy');
  static final DateFormat _timeFormat = DateFormat('HH:mm');
  static final DateFormat _dateTimeFormat = DateFormat('dd.MM.yyyy HH:mm');
  static final DateFormat _dayMonthFormat = DateFormat('dd MMMM', 'tr_TR');
  static final DateFormat _fullDateFormat = DateFormat('dd MMMM yyyy', 'tr_TR');
  static final DateFormat _apiDateFormat = DateFormat('yyyy-MM-dd');
  static final DateFormat _apiDateTimeFormat = DateFormat('yyyy-MM-dd HH:mm:ss');

  static String formatDate(DateTime date) => _dateFormat.format(date);
  static String formatTime(DateTime date) => _timeFormat.format(date);
  static String formatDateTime(DateTime date) => _dateTimeFormat.format(date);
  static String formatDayMonth(DateTime date) => _dayMonthFormat.format(date);
  static String formatFullDate(DateTime date) => _fullDateFormat.format(date);
  static String formatApiDate(DateTime date) => _apiDateFormat.format(date);
  static String formatApiDateTime(DateTime date) => _apiDateTimeFormat.format(date);

  static DateTime parseApiDate(String date) => _apiDateFormat.parse(date);
  static DateTime parseApiDateTime(String date) => _apiDateTimeFormat.parse(date);

  static String formatTimeFromString(String time) {
    final parts = time.split(':');
    return '${parts[0]}:${parts[1]}';
  }

  static bool isToday(DateTime date) {
    final now = DateTime.now();
    return date.year == now.year &&
        date.month == now.month &&
        date.day == now.day;
  }

  static bool isTomorrow(DateTime date) {
    final tomorrow = DateTime.now().add(const Duration(days: 1));
    return date.year == tomorrow.year &&
        date.month == tomorrow.month &&
        date.day == tomorrow.day;
  }

  static String getRelativeDay(DateTime date) {
    if (isToday(date)) return 'Bugün';
    if (isTomorrow(date)) return 'Yarın';
    return formatDayMonth(date);
  }

  static List<String> generateTimeSlots({
    required String startTime,
    required String endTime,
    required int intervalMinutes,
  }) {
    final slots = <String>[];
    final start = _parseTimeString(startTime);
    final end = _parseTimeString(endTime);

    var current = start;
    while (current.isBefore(end)) {
      slots.add(_timeFormat.format(current));
      current = current.add(Duration(minutes: intervalMinutes));
    }
    return slots;
  }

  static DateTime _parseTimeString(String time) {
    final parts = time.split(':');
    final now = DateTime.now();
    return DateTime(now.year, now.month, now.day,
        int.parse(parts[0]), int.parse(parts[1]));
  }

  static String getDayName(int weekday) {
    const days = [
      'Pazartesi',
      'Salı',
      'Çarşamba',
      'Perşembe',
      'Cuma',
      'Cumartesi',
      'Pazar',
    ];
    return days[weekday - 1];
  }

  static String getDayShortName(int weekday) {
    const days = ['Pzt', 'Sal', 'Çar', 'Per', 'Cum', 'Cmt', 'Paz'];
    return days[weekday - 1];
  }
}
