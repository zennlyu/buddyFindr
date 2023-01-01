import 'dart:io';

import 'package:permission_handler/permission_handler.dart';

class RequestPermissionUtil{
  static Future<bool> requestPermission() async {
    // 申请权限
    bool hasLocationPermission = await requestLocationPermission();
    if (hasLocationPermission) {
      print("定位权限申请通过");
    } else {
      openAppSettings();
    }
    return hasLocationPermission;
  }

  static Future<bool> requestLocationPermission() async {
    //获取当前的权限
    PermissionStatus status = await Permission.location.request();
    if (status == PermissionStatus.granted) {
      //已经授权
      return true;
    } else {
      openAppSettings();
      return false;
    }
  }
}