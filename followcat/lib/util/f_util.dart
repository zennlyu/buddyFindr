import 'dart:math';

import 'package:followcat/common/language.dart';

import 'package:common_utils/common_utils.dart';
import 'package:followcat/network/service/f_service_config.dart';
import 'package:geocoding/geocoding.dart';
import 'package:followcat/data/session_store.dart';

abstract class FUtil {
  static int lengthOfString(String string) => (string.length);

  static int lengthOfList(List list) => (list.length);

  static bool isEmptyString(String string) => lengthOfString(string) == 0;

  static bool isEmptyList(List list) => lengthOfList(list) == 0;

  static bool isNotEmptyList(List list) => lengthOfList(list) > 0;

  static bool isNotEmptyString(String string) => lengthOfString(string) > 0;

  static getUrl(String url) {
    if (FUtil.isEmptyString(url)) return url;
    if (url.contains(FServiceConfig().baseUrl)) {
      return url;
    }
    return '${FServiceConfig().baseUrl}$url';
  }

  static double getDistance(num lat1, num lng1, num lat2, num lng2) {
    /// 单位：米
    /// def ：地球半径
    num def = 6378137.0;
    num radLat1 = _rad(lat1.toDouble());
    num radLat2 = _rad(lat2.toDouble());
    num a = radLat1 - radLat2;
    num b = _rad(lng1.toDouble()) - _rad(lng2.toDouble());
    num s = 2 *
        asin(sqrt(pow(sin(a / 2), 2) +
            cos(radLat1) * cos(radLat2) * pow(sin(b / 2), 2)));
    num r = s * def;
    if (SessionStore().confInfo.measure == 0) r = r * 3.281;
    return r.roundToDouble();
  }

  //宠物重量带单位
  static String getDistanceUnit(num lat1, num lng1, num lat2, num lng2) {
    /// 单位：米
    /// def ：地球半径
    num def = 6378137.0;
    num radLat1 = _rad(lat1.toDouble());
    num radLat2 = _rad(lat2.toDouble());
    num a = radLat1 - radLat2;
    num b = _rad(lng1.toDouble()) - _rad(lng2.toDouble());
    num s = 2 *
        asin(sqrt(pow(sin(a / 2), 2) +
            cos(radLat1) * cos(radLat2) * pow(sin(b / 2), 2)));
    num r = s * def;
    if (SessionStore().confInfo.measure == 0) r = r * 3.281;
    double distance = r.roundToDouble();

    if (SessionStore().confInfo.measure == 0) {
      //英尺 英里
      if (distance < 5280) {
        return "${distance.toStringAsFixed(2)}foot";
      } else {
        return "${(distance / 5280).toStringAsFixed(1)}miles";
      }
    } else {
      if (distance < 1000) {
        return "${distance.toStringAsFixed(2)}m";
      } else {
        return "${(distance / 1000).toStringAsFixed(1)}km";
      }
    }
  }

  //宠物重量
  static String getPetWeight(String weight) {
    if (SessionStore().confInfo.measure == 0) {
      return weight;
    } else {
      // 0.45359237
      double num = double.parse(weight) * 0.5;
      double downNum = num.truncateToDouble();
      return (NumUtil.getNumByValueDouble(num, num - downNum == 0 ? 0 : 1))
          .toString();
    }
  }

  //宠物重量带单位
  static String getPetWeightUnit(double weight) {
    if (SessionStore().confInfo.measure == 0) {
      return '${weight}Lb';
    } else {
      double num = weight * 0.5;
      double downNum = num.truncateToDouble();
      return "${NumUtil.getNumByValueDouble(num, num - downNum == 0 ? 0 : 1)}Kg";
    }
  }

  static String rewardShow(Object num) {
    return TextUtil.formatComma3(num);
  }

  //提交转换
  static String uploadPetWeight(String weight) {
    if (SessionStore().confInfo.measure == 0) {
      return weight;
    } else {
      double num = double.parse(weight) / 0.5;
      double downNum = num.truncateToDouble();
      return (NumUtil.getNumByValueDouble(num, num - downNum == 0 ? 0 : 1))
          .toString();
    }
  }

  static String getPetGender(int index) {
    Map genderMap = {
      '1': 'Male',
      '2': 'Female',
      '3': 'Male Spayed',
      '4': 'Female Spayed',
    };
    return genderMap[index.toString()];
  }

  //日期转年龄
  static String getAgeByBri(DateTime brt) {
    int age = 0;
    DateTime dateTime = DateTime.now();
    if (dateTime.isBefore(brt)) {
      //出生日期晚于当前时间，无法计算
      return 'Invalid birthday'.tr;
    }
    int yearNow = dateTime.year; //当前年份
    int monthNow = dateTime.month; //当前月份
    int dayOfMonthNow = dateTime.day; //当前日期

    int yearBirth = brt.year;
    int monthBirth = brt.month;
    int dayOfMonthBirth = brt.day;
    age = yearNow - yearBirth; //计算整岁数
    if (monthNow <= monthBirth) {
      if (monthNow == monthBirth) {
        if (dayOfMonthNow < dayOfMonthBirth) age--; //当前日期在生日之前，年龄减一
      } else {
        age--; //当前月份在生日之前，年龄减一
      }
    }
    if (age > 0) {
      return age.toString();
    } else {
      if (monthBirth > 0) {
        return (NumUtil.getNumByValueDouble(monthBirth / 12, 1)).toString();
      }
    }
    return age.toString();
  }

  static Future<String> addressGeocoder(double la, double lo) async {
    List<Placemark> placemarks =
        await placemarkFromCoordinates(la, lo, localeIdentifier: "en");
    if (placemarks.isEmpty) {
      return "Unknown address";
    }
    return '${placemarks.first.name}, ${placemarks.first.administrativeArea}';
  }

  static double _rad(double d) => d * pi / 180;
}
