/// Short, locale-free date text such as "1 Apr 2027".
extension DateLabel on DateTime {
  static const _months = [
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

  String get dayMonth => '$day ${_months[month - 1]}';

  String get dayMonthYear => '$dayMonth $year';

  String get timeLabel =>
      '${hour.toString().padLeft(2, '0')}:${minute.toString().padLeft(2, '0')}';
}
