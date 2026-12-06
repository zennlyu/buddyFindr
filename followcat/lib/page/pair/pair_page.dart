import 'package:followcat/data/app_state.dart';
import 'dart:convert';

import 'package:flutter/gestures.dart';
import 'package:followcat/base_widget/button_widget.dart';
import 'package:followcat/base_widget/f_tips.dart';
import 'package:followcat/common/f_color.dart';
import 'package:followcat/model/blufi_result_info.dart';
import 'package:followcat/util/f_route.dart';
import 'package:blufi_plugin/blufi_plugin.dart';
import 'package:flutter/material.dart';
import 'package:followcat/compat/getx_shim.dart';
import 'package:followcat/util/nav.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../base_widget/f_appbar.dart';
import 'package:followcat/core/app_log.dart';

class PairPage extends StatefulWidget {
  const PairPage({super.key});

  @override
  State<PairPage> createState() => _PairPage();
}

class _PairPage extends State<PairPage> {
  late String petId;
  Map<String, dynamic> scanResult = <String, dynamic>{};
  String deviceId = '';
  String currentKey = BlufiKey.scanResult; // current step: scan result
  bool initStop = false;
  bool isCloseStop = false;
  TapGestureRecognizer recognizer = TapGestureRecognizer();

  bool initScan =
      true; // first scan: Android needs a second tap before results appear.
  bool haveBlufi = false; // bluetooth is on and a collar was found
  Object? pairInfo;

  @override
  void dispose() {
    _close();
    super.dispose();
  }

  _close() async {
    isCloseStop = true;
    await BlufiPlugin.instance.requestCloseConnection();
    await BlufiPlugin.instance.stopScan();
  }

  @override
  void initState() {
    petId = Nav.arguments is Map ? (Nav.arguments as Map)['petId'] ?? '' : '';
    recognizer.onTap = () {
      FRoute.offAndToNamed(FRoute.home);
    };
    BlufiPlugin.instance.onMessageReceived(
        successCallback: (String? data) {
          AppLog.d("success data: $data");
          Map<String, dynamic> mapData = json.decode(data ?? '');
          BlufiResultInfo info = BlufiResultInfo.fromJson(mapData);
          pairInfo = info.key;
          pairInfo = data;
          AppLog.d("pariInfo = $pairInfo");
          switch (info.key) {
            case BlufiKey.scanResult:
              if (initScan) {
                initScan = false;
                AppLog.d("initscan：$initScan");
              } else {
                haveBlufi =
                    true; // reaching here means bluetooth is on and a collar is visible
                Map<String, dynamic> peripheral = mapData['value'];
                String address = peripheral['address'];
                String name = peripheral['name'];
                scanResult[address] = name;
                // scan result received; stop scanning
                AppLog.d('Blufi scan success: name = $name');
                BlufiPlugin.instance.stopScan();
              }
              break;
            case BlufiKey.stopResult:
              if (isCloseStop) {
                return;
              }
              if (initStop) {
                BlufiPlugin.instance.scanDeviceInfo(filterString: 'BLUFI');
                Future.delayed(const Duration(seconds: 8), () {
                  if (haveBlufi) {
                    _fail(message: 'start_blufi_tip'.tr);
                    AppLog.d(
                        'ensure phone Bluetooth is on and the collar is ready');
                  }
                });
                initStop = false;
              } else {
                // after scanning, start connecting
                if (info.value?.toString() == '1') {
                  currentKey = BlufiKey.scanResult; // current step: stop scan
                  AppLog.d(
                      'Blufi stop scan success = ${scanResult.keys.first}');
                  BlufiPlugin.instance.connectPeripheral(
                      peripheralAddress: scanResult.keys.first);
                } else {
                  AppLog.d('Blufi stop scan failed');
                  _fail();
                }
              }
              break;
            case BlufiKey.peripheralConnect:
              if (info.value.toString() == '1') {
                // AppLog.d('Blufi connected');
                Future.delayed(const Duration(seconds: 3), () {
                  currentKey =
                      BlufiKey.peripheralConnect; // current step: connected
                  // send activation data after connecting
                  _sendData();
                });
              } else {
                _fail();
              }
              break;
            case BlufiKey.postCustomData: // hardware response to activation
              if (info.value.toString() == '1') {
                AppLog.d('Blufi send custom data success');
              } else {
                _fail(message: 'Failed to send Blufi custom data'.tr);
              }
              break;
            case BlufiKey.receiveDeviceCustomData:
              if (info.value != null && info.value.toString().length > 8) {
                String v = info.value.toString();
                String r = v.substring(6, 8);
                deviceId = v.substring(8, v.length);
                // AppLog.d('解析返回接口： $r');
                if (r == '00') {
                  currentKey = BlufiKey.receiveDeviceCustomData;
                  AppLog.d("if (r == '00') deviceId = $deviceId");
                  // logic.bindCollar(deviceId);
                } else if (r == '01') {
                  _fail(message: 'blufi_fail_again'.tr);
                } else {
                  _fail();
                }
              }
              break;
          }
        },
        errorCallback: (String? error) {});
    super.initState();
  }

  // send activation command
  _sendData() {
    String command = 'FC000100';
    AppLog.d('Blufi start sending custom data');
    BlufiPlugin.instance.postCustomData(command);
  }

  _fail({message}) {
    FTips.toast(message ?? 'blufi_fail'.tr);
    FLoading.dismiss();
  }

  // Platform messages are asynchronous, so we initialize in an async method.
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const NavBackItem(),
            const SizedBox(height: 20),
            Container(
              alignment: Alignment.centerLeft,
              padding: EdgeInsets.symmetric(horizontal: 30.w),
              child: Text('Link Followcat',
                  style: FStyle.getBTS(36.sp), textAlign: TextAlign.center),
            ),
            SizedBox(height: 80.w),
            Image.asset('assets/icons/pair.gif'),
            const SizedBox(height: 80),
            ButtonWidget(
              radius: 31.w,
              height: 40.w,
              margin: EdgeInsets.symmetric(horizontal: 26.w),
              title: 'Link',
              color: FColor.colorBlue6C8AF4,
              onTap: () async {
                AppLog.d("sd");
                AppState().notifyAppChanged();
                FLoading.show();
                switch (currentKey) {
                  case BlufiKey.scanResult:
                    await BlufiPlugin.instance
                        .scanDeviceInfo(filterString: 'BLUFI');
                    initStop = true;
                    await BlufiPlugin.instance.stopScan();
                    break;
                  case BlufiKey.peripheralConnect:
                    _sendData();
                    break;
                  case BlufiKey.receiveDeviceCustomData: // activation result
                    FLoading.show();
                    final args = Nav.arguments;
                    final nextRoute = args is Map && args['nextRoute'] != null
                        ? args['nextRoute'] as String
                        : FRoute.pairWifi;
                    FRoute.push(nextRoute, arguments: {
                      "pet_id": petId,
                      "device_id": deviceId,
                    });
                }
              },
            ),
            GestureDetector(
              onTap: () {
                FRoute.push(FRoute.light);
              },
              behavior: HitTestBehavior.opaque,
              child: Container(
                alignment: Alignment.centerLeft,
                padding: const EdgeInsets.only(left: 30, top: 15),
                child: Text('I don’t see a light'.tr,
                    style: FStyle.getBTS(12.sp, color: FColor.textClick),
                    textAlign: TextAlign.center),
              ),
            ),
            Container(
              margin: const EdgeInsets.only(left: 15, right: 15, top: 7),
              height: 0.5,
              width: double.infinity,
              color: FColor.colorGrayE6E6E6,
            ),
            Container(
                alignment: Alignment.centerLeft,
                margin: const EdgeInsets.only(left: 30, top: 7),
                padding: EdgeInsets.only(
                  bottom: 45.w,
                ),
                child: RichText(
                  text: TextSpan(children: [
                    TextSpan(
                        text: 'I don’t have a Followcat,',
                        style: FStyle.getBTS(12, color: FColor.textHint)),
                    TextSpan(
                        text: 'Skip',
                        style: FStyle.getBTS(12, color: FColor.colorBlue4D5DFA),
                        recognizer: recognizer),
                  ]),
                )),
            Center(
              child: Text(
                '${'Pairing status'.tr}: $pairInfo',
                style: FStyle.getBTS(12),
              ),
            )
          ],
        ),
      ),
    );
  }
}
