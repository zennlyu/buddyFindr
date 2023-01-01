import 'package:flutter_datetime_picker/flutter_datetime_picker.dart';
import 'package:intl/intl.dart';

class DateTimeUtil {
  static String getFormatTime(DateTime dateTime, {format = "yyyy-MM-dd"}) {
    final f = new DateFormat(format);

    return f.format(dateTime);
  }

  static String getFormatNowTime({format = "yyyy-MM-dd"}) {
    final f = new DateFormat(format);
    return f.format(DateTime.now());
  }

  static String transforDateFormat(String intputdate,
      {intputformat = "yyyy-MM-dd HH:mm:ss", outputformat = "yyyy-MM-dd"}) {
    if (intputdate == null) {
      return "";
    }
    final input = new DateFormat(intputformat);
    DateTime date = input.parse(intputdate);

    final output = new DateFormat(outputformat);
    return output.format(date);
  }

  static bool isYesterday(String timeString) {
    DateTime now = DateTime.now();
    DateTime yesterdayTime = DateTime(
      now.year,
      now.month,
      now.day,
      0,
    );
    String startTimeString =
        yesterdayTime.subtract(Duration(days: 1)).toString().substring(0, 19);
    String endTimeString = yesterdayTime.toString().substring(0, 19);

    return timeString.compareTo(startTimeString) >=
        0 /*&& timeString.compareTo(endTimeString) <= 0*/;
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
    return "${month[date.month -1]}-${date.day}-${date.year}";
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
    // print('=====================>${month[date.month -1]}-${date.day}');
    return "${month[date.month -1]}-${date.day}";
  }


  static bool isToday(String timeString) {
    if (timeString == null) {
      return false;
    }

    DateTime now = DateTime.now();
    DateTime todayTime = DateTime(
      now.year,
      now.month,
      now.day,
      0,
    );
    String startTimeString = todayTime.toString().substring(0, 19);
    return timeString.compareTo(startTimeString) >= 0;
  }

  static bool isOverToday(String timeString) {
    if (timeString == null) {
      return false;
    }

    DateTime now = DateTime.now();
    DateTime todayTime = DateTime(
      now.year,
      now.month,
      now.day,
      0,
    );
    String startTimeString = todayTime.toString().substring(0, 19);
    return timeString.compareTo(startTimeString) <= 0;
  }
}
