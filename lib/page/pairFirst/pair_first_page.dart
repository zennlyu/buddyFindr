import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/gestures.dart';
import 'package:followcat/base_widget/button_widget.dart';
import 'package:followcat/base_widget/f_tips.dart';
import 'package:followcat/common/f_color.dart';
import 'package:followcat/model/blufi_result_info.dart';
import 'package:followcat/util/f_route.dart';
import 'package:blufi_plugin/blufi_plugin.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../base_widget/f_appbar.dart';
import 'pair_first_logic.dart';

class PairFirstPage extends StatefulWidget {
  @override
  _PairFirstPage createState() => new _PairFirstPage();
}

class _PairFirstPage extends State<PairFirstPage> {
  final logic = Get.put(PairFirstLogic());
  Map<String, dynamic> scanResult = Map<String, dynamic>();
  String deviceId = '';
  String currentKey = BlufiKey.scanResult; //当前进行到开始扫码；
  bool initStop = false;
  bool isCloseStop = false;
  TapGestureRecognizer recognizer = TapGestureRecognizer();

  bool initScan = true;//初次扫描，安卓要先点一次，第二点击才能开始扫到。
  bool haveBlufi = false;//判断是否打开蓝牙并且能扫到项圈
  var pairInfo;

  @override
  void dispose() {
    _close();
    super.dispose();
  }

  _close()async{
    isCloseStop = true;
    await BlufiPlugin.instance.requestCloseConnection();
    await BlufiPlugin.instance.stopScan();
  }

  @override
  void initState() {
    initPlatformState();
    recognizer.onTap = (){
      FRoute.offAndToNamed(FRoute.home);
    };
    BlufiPlugin.instance.onMessageReceived(
        successCallback: (String data) {
          print("success data: $data");
          Map<String, dynamic> mapData = json.decode(data);
          BlufiResultInfo info = BlufiResultInfo.fromJson(mapData);
          pairInfo = info.key;
          pairInfo = data;
          print("pariInfo = $pairInfo");
          switch (info.key) {
            case BlufiKey.scanResult:
              if (initScan) {
                initScan = false;
                print("initscan：$initScan");
              } else {
                haveBlufi = true;//能进来说明蓝牙开启，并且能扫到项圈
                Map<String, dynamic> peripheral = mapData['value'];
                String address = peripheral['address'];
                String name = peripheral['name'];
                scanResult[address] = name;
                //扫码得到结果，停止扫码
                print('Blufi 扫描成功：name = $name');
                BlufiPlugin.instance.stopScan();
              }
              break;
            case BlufiKey.stopResult:
              if(isCloseStop){
                return;
              }
              if (initStop){
                BlufiPlugin.instance.scanDeviceInfo(filterString: 'BLUFI');
                Future.delayed(Duration(seconds: 8),(){
                  if(!haveBlufi){
                    _fail(message: 'start_blufi_tip'.tr);
                    print('请确保打开手机蓝牙和项圈准备好');
                  }
                });
                initStop = false;
              } else {
                //停止扫码后，开始链接
                if (info.value?.toString() == '1') {
                  currentKey = BlufiKey.scanResult; //当前进行到停止扫码；
                  print('Blufi 停止扫码成功 = ${scanResult.keys.first}');
                  BlufiPlugin.instance.connectPeripheral(peripheralAddress: scanResult.keys.first);
                } else {
                  print('Blufi 停止扫码失败');
                  _fail();
                }
              }
              break;
            case BlufiKey.peripheralConnect:
              if (info.value.toString() == '1') {
                // print('Blufi 链接成功');
                Future.delayed(Duration(seconds: 3),(){
                  currentKey = BlufiKey.peripheralConnect; // 当前进行到链接成功；
                  // 链接成功后 发送激活数据
                  _sendData();
                });
              } else {
                _fail();
              }
              break;
            case BlufiKey.postCustomData: // 发送激活后，硬件返回，解析返回结果
              if (info.value.toString() == '1') {
                print('Blufi 发送自定义数据成功');
              } else {
                _fail(message: 'Blufi 发送自定义数据失败');
              }
              break;
            case BlufiKey.receiveDeviceCustomData:
              if (info.value != null && info.value.toString().length > 8) {
                String v = info.value.toString();
                String r = v.substring(6, 8);
                deviceId = v.substring(8, v.length);
                // print('解析返回接口： $r');
                if (r == '00') {
                  currentKey = BlufiKey.receiveDeviceCustomData;
                  print("if (r == '00') deviceId = $deviceId");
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
        errorCallback: (String error) {});
    super.initState();
  }

  //发送激活命令
  _sendData(){
    String command = 'FC000100';
    print('Blufi 开始发送自定义');
    BlufiPlugin.instance.postCustomData(command);
  }

  _fail({message}){
    FTips.toast(message??'blufi_fail'.tr);
    FLoading.dismiss();
  }

  // Platform messages are asynchronous, so we initialize in an async method.
  Future<void> initPlatformState() async {
    String platformVersion;
    // Platform messages may fail, so we use a try/catch PlatformException.
    try {
      platformVersion = await BlufiPlugin.instance.platformVersion;
    } on PlatformException {
      platformVersion = 'Failed to get platform version.';
    }

    // If the widget was removed from the tree while the asynchronous platform
    // message was in flight, we want to discard the reply rather than calling
    // setState to update our non-existent appearance.
    if (!mounted) return;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
        body: SingleChildScrollView(
          child: Column(
            crossAxisAlignment:CrossAxisAlignment.start,
            children: [
              NavBackItem(),
              SizedBox(height: 20),
              Container(
                alignment: Alignment.centerLeft,
                padding: EdgeInsets.symmetric(horizontal: 30.w),
                child: Text('Link Followcat', style: FStyle.getBTS(36.sp), textAlign: TextAlign.center),
              ),
              SizedBox(height: 80.w),
              Container(child: Image.asset('assets/icons/pair.gif'),),
              SizedBox(height: 80),
              ButtonWidget(
                radius: 31.w,
                height: 40.w,
                margin: EdgeInsets.symmetric(horizontal: 26.w),
                title: 'Link',
                color: FColor.colorBlue6C8AF4,
                onTap: () async {
                  print("sd");
                  Get.appUpdate();
                  FLoading.show();
                  switch(currentKey) {
                    case BlufiKey.scanResult:
                      await BlufiPlugin.instance.scanDeviceInfo(filterString: 'BLUFI');
                      initStop = true;
                      await BlufiPlugin.instance.stopScan();
                      break;
                    case BlufiKey.peripheralConnect:
                      _sendData();
                      break;
                    case BlufiKey.receiveDeviceCustomData://激活成功接口失败
                      FLoading.show();
                      FRoute.push(FRoute.pairWifiFirst, arguments: {
                        "pet_id": logic.petId,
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
                  padding: EdgeInsets.only(left: 30,top: 15),
                  child: Text('I don’t see a light'.tr,
                      style: FStyle.getBTS(12.sp, color: FColor.textClick), textAlign: TextAlign.center),
                ),
              ),
              Container(
                margin: EdgeInsets.only(left: 15,right: 15,top: 7),
                height: 0.5,
                width: double.infinity,
                color: FColor.colorGrayE6E6E6,
              ),
              Container(
                  alignment: Alignment.centerLeft,
                  margin: EdgeInsets.only(left: 30,top: 7),
                  padding: EdgeInsets.only(
                    bottom: 45.w,
                  ),
                  child: RichText(
                    text: TextSpan(children: [
                      TextSpan(
                          text: 'I don’t have a Followcat,',
                          style: FStyle.getBTS(12,color: FColor.textHint)
                      ),
                      TextSpan(
                          text: 'Skip',
                          style: FStyle.getBTS(12,color: FColor.colorBlue4D5DFA),
                          recognizer:recognizer
                      ),
                    ]),
                  )
              ),
              Center(
                child: Text(
                  '配对状态：$pairInfo',
                  style: FStyle.getBTS(12),
                ),
              )
            ],
          ),
        ),
      );
  }
}
