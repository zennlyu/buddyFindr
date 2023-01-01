import 'dart:math';

import 'package:common_utils/common_utils.dart';
import 'package:followcat/data/user_data.dart';
import 'package:followcat/network/service/f_service_config.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:followcat/network/service/f_service_config.dart';
import 'package:geocoding/geocoding.dart';

import '../data/user_data.dart';

abstract class FUtil {
  static RegExp _ipRegExp = RegExp(
      r"^((25[0-5]|2[0-4]\d|[01]?\d\d?)\.){3}(25[0-5]|2[0-4]\d|[01]?\d\d?)$");
  static RegExp _containsPhoneNumberExp = RegExp(r"\D1\d{10}\D");
  static RegExp _phoneNumberExp = RegExp(r"^1\d{10}$");

  static String extractPhoneNumber(String string) {
    if (!containsPhoneNumber(string)) {
      return null;
    } else {
      String matchString = _containsPhoneNumberExp.stringMatch(string);
      if (matchString?.length != 13) {
        return null;
      } else {
        return matchString.substring(1, matchString.length - 1);
      }
    }
  }

  static bool isValidPhoneNumber(String string) =>
      lengthOfString(string) == 11 && _phoneNumberExp.hasMatch(string);

  static bool containsPhoneNumber(String string) =>
      isNotEmptyString(string) && _containsPhoneNumberExp.hasMatch(string);

  static int lengthOfString(String string) => (string?.length ?? 0);

  static int lengthOfList(List list) => (list?.length ?? 0);

  static bool isEmptyString(String string) => lengthOfString(string) == 0;

  static bool isEmptyList(List list) => lengthOfList(list) == 0;

  static bool isNotEmptyList(List list) => lengthOfList(list) > 0;

  static bool isNotEmptyString(String string) => lengthOfString(string) > 0;

  static bool isValidIpAddress(String ipAddress) =>
      isNotEmptyString(ipAddress) && _ipRegExp.hasMatch(ipAddress);

  static bool isValidPrinterAddress(String address) =>
      isNotEmptyString(address) &&
      (_ipRegExp.hasMatch(address) || address.toLowerCase().startsWith("usb"));

  static bool isValidEmail(String email) {
     if (email == null || email.isEmpty) return false;
     // 邮箱正则
     String regexEmail = "^\\w+([-+.]\\w+)*@\\w+([-.]\\w+)*\\.\\w+([-.]\\w+)*\$";
     return RegExp(regexEmail).hasMatch(email);
  }


  /// null or valid error message
  static String getErrorMessage(Response response) {
    if (response == null ||
        response.data == null ||
        [200, 0].contains(response.data['code']) &&
            (isEmptyString(response.data['message']) &&
                isEmptyString(response.data['msg']))) {
      return null;
    }
    return isNotEmptyString(response.data['message'])
        ? response.data['message']
        : response.data['msg'];
  }

  static String listToFriendlyString(List<dynamic> list,
      {String divider = ", "}) {
    StringBuffer buffer = StringBuffer("");
    if (isNotEmptyList(list)) {
      for (int i = 0; i < list.length; i++) {
        buffer.write(list[i].toString());
        if (i < list.length - 1) {
          buffer.write(divider);
        }
      }
    }
    return buffer.toString();
  }

  static String getPhoneSuffix(String phone) {
    return isEmptyString(phone)
        ? "-"
        : phone.substring(phone.length - 4, phone.length);
  }

  static bool isValidPassword(String password) {
    if (lengthOfString(password) < 8 || lengthOfString(password) > 16) {
      return false;
    }

    int matcher1 = _containsDigit(password) ? 1 : 0;
    int matcher2 = _containsCapitalLetter(password) ? 1 : 0;
    int matcher3 = _containsLetter(password) ? 1 : 0;
    int matcher4 = _isLetterDigit(password) ? 0 : 1;

    int sum = 0;
    sum = matcher1 + matcher2 + matcher3 + matcher4;

    return sum >= 2;
  }

  static void hideKeyboard(BuildContext context) {
    FocusScope.of(context).requestFocus(FocusNode());
  }

  static bool _isLetterDigit(String str) {
    RegExp regex = RegExp(r"^[a-z0-9A-Z]+$");
    return regex.hasMatch(str);
  }

  static bool _containsCapitalLetter(String str) {
    return RegExp(r"[A-Z]+").hasMatch(str);
  }

  static bool _containsLetter(String str) {
    return RegExp(r"[a-z]+").hasMatch(str);
  }

  static bool _containsDigit(String str) {
    return RegExp(r"[0-9]+").hasMatch(str);
  }

  static bool containsOnlyDigits(String str) {
    return RegExp(r"^[0-9]+$").hasMatch(str);
  }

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
    num radLat1 = _rad(lat1);
    num radLat2 = _rad(lat2);
    num a = radLat1 - radLat2;
    num b = _rad(lng1) - _rad(lng2);
    num s = 2 *
        asin(sqrt(pow(sin(a / 2), 2) +
            cos(radLat1) * cos(radLat2) * pow(sin(b / 2), 2)));
    num r = s * def;
    if (UserData().confInfo.measure == 0) r = r * 3.281;
    return r.roundToDouble();
  }

  //宠物重量带单位
  static String getDistanceUnit(num lat1, num lng1, num lat2, num lng2) {
    /// 单位：米
    /// def ：地球半径
    num def = 6378137.0;
    num radLat1 = _rad(lat1);
    num radLat2 = _rad(lat2);
    num a = radLat1 - radLat2;
    num b = _rad(lng1) - _rad(lng2);
    num s = 2 *
        asin(sqrt(pow(sin(a / 2), 2) +
            cos(radLat1) * cos(radLat2) * pow(sin(b / 2), 2)));
    num r = s * def;
    if (UserData().confInfo.measure == 0) r = r * 3.281;
    double distance = r.roundToDouble();

    if (UserData().confInfo.measure == 0) {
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
  static String getPetWeight(String Weight) {
    if (UserData().confInfo.measure == 0) {
      return Weight;
    } else {
      // 0.45359237
      double num = double.parse(Weight) * 0.5;
      double downNum = num.truncateToDouble();
      return (NumUtil.getNumByValueDouble(num, num - downNum == 0 ? 0 : 1))
          .toString();
    }
  }

  //宠物重量带单位
  static String getPetWeightUnit(double Weight) {
    if (Weight == null) return "";
    if (UserData().confInfo.measure == 0) {
      return "$Weight" + "Lb";
    } else {
      double num = Weight * 0.5;
      double downNum = num.truncateToDouble();
      return (NumUtil.getNumByValueDouble(num, num - downNum == 0 ? 0 : 1))
              .toString() +
          "Kg";
    }
  }

  static String rewardShow(Object num) {
    return TextUtil.formatComma3(num);
  }

  //提交转换
  static String uploadPetWeight(String Weight) {
    if (UserData().confInfo.measure == 0) {
      return Weight;
    } else {
      double num = double.parse(Weight) / 0.5;
      double downNum = num.truncateToDouble();
      return (NumUtil.getNumByValueDouble(num, num - downNum == 0 ? 0 : 1))
          .toString();
    }
  }

  static double _rad(double d) {
    return d * pi / 180.0;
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
      return '出生日期不正確';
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
  }

  static Future<String> addressGeocoder(double la, double lo) async {
    List<Placemark> placemarks =
        await placemarkFromCoordinates(la, lo, localeIdentifier: "en");
    if(placemarks==null){
      return "Unknown address";
    }
    if (placemarks.isEmpty) {
      return "Unknown address";
    }
    return '${placemarks.first.name}, ${placemarks.first.administrativeArea}';
  }
}
