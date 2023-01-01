// 是否需要 显示/设置  对应的选项
import 'package:flutter_pickers/time_picker/model/date_mode.dart';

class DateItemModel {
  late bool year;
  late bool month;
  late bool day;
  late bool hour;
  late bool minute;
  late bool second;

  DateItemModel(
      this.year, this.month, this.day, this.hour, this.minute, this.second);

  DateItemModel.parse(DateMode dateMode) {
    this.year = DateModeMap[dateMode]!.contains('Year');
    this.month = DateModeMap[dateMode]!.contains('Month');
    this.day = DateModeMap[dateMode]!.contains('Day');
    this.hour = DateModeMap[dateMode]!.contains('时');
    this.minute = DateModeMap[dateMode]!.contains('分');
    this.second = DateModeMap[dateMode]!.contains('秒');
  }

  // 返回需要显示多少个picker
  int get length {
    int i = 0;
    if (this.year) ++i;
    if (this.month) ++i;
    if (this.day) ++i;
    if (this.hour) ++i;
    if (this.minute) ++i;
    if (this.second) ++i;

    return i;
  }
}

const DateModeMap = {
  DateMode.YMDHMS: "YearMonthDay时分秒",
  DateMode.YMDHM: 'YearMonthDay时分',
  DateMode.YMDH: 'YearMonthDay时',
  DateMode.YMD: 'YearMonthDay',
  DateMode.YM: 'YearMonth',
  DateMode.Y: 'Year',
  DateMode.MDHMS: 'MonthDay时分秒',
  DateMode.MDHM: 'MonthDay时分',
  DateMode.MDH: 'MonthDay时',
  DateMode.MD: 'MonthDay',
  DateMode.HMS: '时分秒',
  DateMode.HM: '时分',
  DateMode.MS: '分秒',
  DateMode.S: '秒',
  DateMode.M: 'Month',
  DateMode.H: '时'
};
