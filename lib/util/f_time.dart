import 'dart:core';

import 'f_util.dart';
import 'package:followcat/common/language.dart';

class TimeUtil {
  //将 unix 时间戳转换为特定时间文本，如年月日
  static String convertTime(int timestamp) {
    DateTime msgTime = DateTime.fromMillisecondsSinceEpoch(timestamp);
    DateTime nowTime = DateTime.now();

    if (nowTime.year == msgTime.year) {
      //同一年
      if (nowTime.month == msgTime.month) {
        //同一月
        if (nowTime.day == msgTime.day) {
          //同一天 时:分
          String hour = msgTime.hour.toString(),
              minute = msgTime.minute.toString();
          if (FUtil.lengthOfString(hour) == 1) {
            hour = '0$hour';
          }
          if (FUtil.lengthOfString(minute) == 1) {
            minute = '0$minute';
          }

          return "$hour:$minute";
        } else {
          if (nowTime.day - msgTime.day == 1) {
            //昨天
            return 'Yesterday'.tr;
          } else if (nowTime.day - msgTime.day < 7) {
            return _getWeekday(msgTime.weekday);
          }
        }
      }
    }
    return "${msgTime.year}/${msgTime.month}/${msgTime.day}";
  }

  static String _getWeekday(int weekday) {
    switch (weekday) {
      case 1:
        return 'Monday'.tr;
      case 2:
        return 'Tuesday'.tr;
      case 3:
        return 'Wednesday'.tr;
      case 4:
        return 'Thursday'.tr;
      case 5:
        return 'Friday'.tr;
      case 6:
        return 'Saturday'.tr;
      default:
        return 'Sunday'.tr;
    }
  }
}
