import 'package:intl/intl.dart';

class DateTimeUtil {
  static String getFormatTime(DateTime dateTime, {format = "yyyy-MM-dd"}) {
    final f = new DateFormat(format);

    return f.format(dateTime);
  }

  static String timeShowEnStr(DateTime date) {
    var month = [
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
      'Dec'
    ];
    return "${month[date.month - 1]}-${date.day}-${date.year}";
  }

  static String timeShowLocationStr(DateTime date) {
    var month = [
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
      'Dec'
    ];
    // AppLog.d('=====================>${month[date.month -1]}-${date.day}');
    return "${month[date.month - 1]}-${date.day}";
  }
}
