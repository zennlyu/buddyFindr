import 'package:fluttertoast/fluttertoast.dart';
import 'package:followcat/base_widget/f_appbar.dart';
import 'package:followcat/base_widget/f_image.dart';
import 'package:followcat/base_widget/f_tips.dart';
import 'package:followcat/common/f_color.dart';
import 'package:followcat/data/user_data.dart';
import 'package:followcat/model/collar_info.dart';
import 'package:followcat/page/find/find_logic.dart';
import 'package:followcat/util/event_bus_action.dart';
import 'package:followcat/util/f_util.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:followcat/compat/getx_shim.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:percent_indicator/percent_indicator.dart';
import 'package:followcat/core/event_bus.dart';
import '../../model/pet_info.dart';
import 'setting_logic.dart';
import 'package:followcat/page/setting_status_default/setting_status_default_logic.dart';

class SettingPage extends StatefulWidget {
  final Function openEndDrawer;
  SettingPage(this.openEndDrawer);

  @override
  _SettingPage createState() => new _SettingPage();
}

class _SettingPage extends State<SettingPage> {
  late Function openEndDrawer;
  late FToast fToast;
  late String toast;
  final logic = Get.put(SettingLogic());
  TapGestureRecognizer recognizerLogin = TapGestureRecognizer();
  Color c = Color(0xff6A6AAF);
  Color c2 = Color(0xffCCCCFF);
  Color c1 = Color(0xffE6E6E6);
  int petInfoListLength = FUtil.lengthOfList(UserData().petInfoList);

  @override
  void initState() {
    recognizerLogin.onTap = () {
      Get.back();
    };
    super.initState();
    fToast = FToast();
    fToast.init(context);
  }

  @override
  void dispose() {
    Get.delete<SettingLogic>();
    super.dispose();
  }

  _showToast(String _toast) {
    Widget toast = Container(
      padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 12.0),
      decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(50.0), color: FColor.borderBg
          // color: Colors.greenAccent,
          ),
      child: Container(
          margin: EdgeInsets.only(left: 10, right: 10),
          width: MediaQuery.of(context).size.width,
          height: 30,
          child: Row(
            children: [
              Text(
                "Switch to $_toast",
                style: FStyle.getBTS(15),
              ),
            ],
          )),
    );

    fToast.showToast(
      child: toast,
      gravity: ToastGravity.BOTTOM,
      toastDuration: Duration(milliseconds: 2000),
    );
  }

  @override
  Widget build(BuildContext context) {
    return GetBuilder<SettingLogic>(
      init: SettingLogic(),
      builder: (ctrl) => Scaffold(
        appBar: FAppBar(
          title: 'Device'.tr,
          needLeading: true,
          actions: [
            GestureDetector(
                onTap: () {
                  widget.openEndDrawer.call();
                },
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    FImage('assets/icons/cat.png',
                        width: 42.w,
                        height: 42.w,
                        url: UserData().defaultPetInfo.avt,
                        radius: 100),
                    CircularPercentIndicator(
                      radius: 28.0,
                      lineWidth: 5.0,
                      animation: true,
                      percent: UserData()
                              .isNotCollarPet(UserData().defaultPetInfo.petId)
                          ? 0
                          : UserData().defaultCollarInfo.online != false
                              ? (UserData().defaultCollarInfo.battery ?? 0) *
                                  0.01
                              : 0,
                      // percent: ctrl.percent*0.01,
                      circularStrokeCap: CircularStrokeCap.round,
                      progressColor: FColor.colorGreenBattery,
                    ),
                  ],
                )),
            Padding(padding: EdgeInsets.only(right: 20))
          ],
        ),
        body: RefreshIndicator(
          onRefresh: () async {
            await UserData().userCollars();
            eventBus.fire(UpdateCollarListEvent());
          },
          child: ListView(children: [
            SizedBox(height: 30),
            ...List.generate(petInfoListLength, (index) => _item(index, ctrl))
                .toList(),
          ]),
        ),
      ),
    );
  }

  _item(int index, SettingLogic ctrl) {
    //绑定项圈列表
    PetInfo petInfo = UserData().petInfoList[index];
    if (UserData().isNotCollarPet(petInfo.petId)) {
      // 未绑定项圈
      return Stack(
        alignment: Alignment.topRight,
        children: [
          Container(
            width: MediaQuery.of(context).size.width / 2,
            decoration: BoxDecoration(
                color: Colors.white, // 背景色
                borderRadius: BorderRadius.circular((30)),
                boxShadow: [
                  BoxShadow(
                      blurRadius: 10,
                      offset: Offset.zero,
                      color: Colors.grey.withValues(alpha: 0.2))
                ]),
            margin: EdgeInsets.only(
                left: 20.w, right: 190.w, bottom: 20.w, top: 1.w),
            padding: EdgeInsets.only(left: 10.w, right: 10.w, top: 10.w),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: EdgeInsets.only(left: 15),
                  child: Text(
                    "${UserData().petInfoList[index].name}",
                    style: FStyle.getHTS(13),
                  ),
                ),
                Container(
                    margin: EdgeInsets.only(
                      bottom: 10.w,
                    ),
                    child: InkWell(
                      onTap: () {
                        UserData().setDefaultPetInfo(
                          UserData().petInfoList[index],
                        );
                        eventBus.fire(UpdateBatteryPercent(0, false));
                        _showToast("${UserData().petInfoList[index].name}");
                        SettingStatusDefaultLogic().update();
                        FindLogic().update();
                        // print("EventBus = " + '$index');
                        Get.appUpdate();
                        Get.back();
                      },
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceAround,
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          _petWithoutCollar(
                            UserData().petInfoList[index].avt,
                            UserData().petInfoList[index].petId,
                            null,
                          ),
                          _settingLink(),
                        ],
                      ),
                    ))
              ],
            ),
          ),
          if (UserData().defaultPetInfo.petId ==
              UserData().petInfoList[index].petId)
            Container(
              margin: EdgeInsets.only(
                  left: 20.w, right: 20.w, bottom: 20.w, top: 1.w),
              child: FSvgImage("assets/icons/status_reminder.svg"),
            ),
        ],
      );
    } else {
      if (UserData()
          .CollarPetInfoList
          .contains(UserData().petInfoList[index])) {
        int collarIndex = UserData().collarList.indexWhere(
            (item) => item.petId == UserData().petInfoList[index].petId);
        print("collarIndex : $collarIndex");
        CollarInfo item = UserData().collarList[collarIndex];
        // 已绑定,显示离线
        if (item.online != true) {
          return Stack(
            alignment: Alignment.topRight,
            children: [
              Container(
                decoration: BoxDecoration(
                  color: Colors.grey.withValues(alpha: 0.4), // 背景色
                  borderRadius: BorderRadius.circular((30)),
                ),
                margin: EdgeInsets.only(
                    left: 20.w, right: 20.w, bottom: 20.w, top: 1.w),
                padding: EdgeInsets.only(left: 10.w, right: 10.w, top: 10.w),
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Padding(
                        padding: EdgeInsets.only(left: 15),
                        child: Text(
                          "${UserData().petInfoList[index].name}",
                          style: FStyle.getHTS(13),
                        ),
                      ),
                      Container(
                        margin: EdgeInsets.only(
                          bottom: 10.w,
                        ),
                        child: InkWell(
                          onTap: () {
                            UserData().setDefaultPetInfo(
                              UserData().petInfoList[index],
                            );
                            eventBus.fire(UpdateBatteryPercent(
                                UserData()
                                        .collarList[UserData()
                                            .collarList
                                            .indexWhere((item) =>
                                                item.petId ==
                                                UserData()
                                                    .petInfoList[index]
                                                    .petId)]
                                        .battery ??
                                    0,
                                false));
                            _showToast("${UserData().petInfoList[index].name}");
                            print("EventBus = " + '$index');
                            SettingStatusDefaultLogic().update();
                            FindLogic().update();
                            Get.appUpdate();
                            Get.back();
                          },
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceAround,
                            crossAxisAlignment: CrossAxisAlignment.center,
                            children: [
                              _petOffline(item.avt, item.petId, item.cid, item),
                              _spaceTaker(),
                              Container(
                                alignment: Alignment.center,
                                child: Text(
                                  "Offline",
                                  style: FStyle.getHTS(16),
                                  textAlign: TextAlign.center,
                                ),
                              ),
                              _spaceTaker(),
                            ],
                          ),
                        ),
                      )
                    ]),
              ),
              if (UserData().defaultPetInfo.petId ==
                  UserData().petInfoList[index].petId)
                Positioned(
                  top: 3,
                  right: 20,
                  child: FSvgImage("assets/icons/status_reminder.svg"),
                ),
            ],
          );
        }
        // 已绑定，已在线
        return Stack(
          alignment: Alignment.topRight,
          fit: StackFit.passthrough,
          children: [
            Container(
              decoration: BoxDecoration(
                  color: Colors.white, // 背景色
                  borderRadius: BorderRadius.circular((30)),
                  boxShadow: <BoxShadow>[
                    BoxShadow(
                        blurRadius: 10,
                        offset: Offset.zero,
                        color: Colors.grey.withValues(alpha: 0.2))
                  ]),
              margin: EdgeInsets.only(
                  left: 20.w, right: 20.w, bottom: 20.w, top: 1.w),
              padding: EdgeInsets.only(left: 10.w, right: 10.w, top: 10.w),
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: EdgeInsets.only(left: 15),
                      child: Text(
                        "${UserData().petInfoList[index].name}",
                        style: FStyle.getHTS(13),
                      ),
                    ),
                    Container(
                        margin: EdgeInsets.only(
                          bottom: 10.w,
                        ),
                        child: InkWell(
                          onTap: () {
                            UserData().setDefaultPetInfo(
                              UserData().petInfoList[index],
                            );
                            eventBus.fire(UpdateBatteryPercent(
                                UserData()
                                        .collarList[UserData()
                                            .collarList
                                            .indexWhere((item) =>
                                                item.petId ==
                                                UserData()
                                                    .petInfoList[index]
                                                    .petId)]
                                        .battery ??
                                    0,
                                false));
                            print("EventBus = " +
                                '$index' +
                                " and " +
                                "${UserData().collarList[UserData().collarList.indexWhere((item) => item.petId == UserData().petInfoList[index].petId)].battery}");
                            FLoading.show();
                            _showToast("${UserData().petInfoList[index].name}");
                            SettingStatusDefaultLogic().update();
                            FindLogic().update();
                            Get.appUpdate();
                            Get.back();
                          },
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceAround,
                            crossAxisAlignment: CrossAxisAlignment.center,
                            children: [
                              _petOnline(item.avt, item.petId, item.cid, item),
                              // _battery(item.petId, item.cid, item),
                              _signal(item),
                              _powerMode(item.petId, item.cid, item),
                              _cellulaData(),
                            ],
                          ),
                        ))
                  ]),
            ),
            if (UserData().defaultPetInfo.petId ==
                UserData().petInfoList[index].petId)
              Positioned(
                top: 3,
                right: 20,
                child: FSvgImage("assets/icons/status_reminder.svg"),
              ),
          ],
        );
      }
    }
  }

  Widget _pet(avt, petId, cId, item) {
    return GestureDetector(
        onTap: () {
          widget.openEndDrawer.call();
        },
        child: Stack(
          alignment: Alignment.center,
          children: [
            FImage('assets/icons/cat.png',
                width: 42.w,
                height: 42.w,
                url: UserData().defaultPetInfo.avt,
                radius: 100),
            CircularPercentIndicator(
              radius: 28.0,
              lineWidth: 5.0,
              animation: true,
              percent: item.online == true ? item.battery * 0.01 : 0,
              // percent: ctrl.percent*0.01,
              circularStrokeCap: CircularStrokeCap.round,
              progressColor: FColor.colorGreenBattery,
            ),
          ],
        ));
  }

  Widget _petOffline(avt, petId, cId, item) {
    return GestureDetector(
        onTap: () {},
        child: Stack(
          alignment: Alignment.center,
          children: [
            FImage('assets/icons/cat.png',
                width: 44, height: 44, url: avt, radius: 100),
            CircularPercentIndicator(
              radius: 28.0,
              lineWidth: 5.0,
              animation: true,
              percent: 0,
              // percent: ctrl.percent*0.01,
              circularStrokeCap: CircularStrokeCap.round,
              progressColor: FColor.colorGreenBattery,
            ),
          ],
        ));
    // return GestureDetector(
    //   child: FImage(null, width: 60, height: 60, url: avt, radius: 100),
    //   behavior: HitTestBehavior.opaque,
    // );
  }

  Widget _petOnline(avt, petId, cId, item) {
    return GestureDetector(
        onTap: () {},
        child: Stack(
          alignment: Alignment.center,
          children: [
            FImage('assets/icons/cat.png',
                width: 44, height: 44, url: avt, radius: 100),
            CircularPercentIndicator(
              radius: 28.0,
              lineWidth: 5.0,
              animation: true,
              percent: item.online == true ? item.battery * 0.01 : 0,
              // percent: ctrl.percent*0.01,
              circularStrokeCap: CircularStrokeCap.round,
              progressColor: FColor.colorGreenBattery,
            ),
          ],
        ));
  }

  Widget _petWithoutCollar(avt, petId, cId) {
    return Stack(
      alignment: Alignment.center,
      children: [
        FImage('', width: 44, height: 44, url: avt, radius: 100),
        CircularPercentIndicator(
          radius: 28.0,
          lineWidth: 5.0,
          animation: true,
          percent: 0,
          // percent: ctrl.percent*0.01,
          circularStrokeCap: CircularStrokeCap.round,
          progressColor: FColor.colorGreenBattery,
        ),
      ],
    );
  }

  Widget _spaceTaker() {
    return GestureDetector(child: Container(width: 60, height: 60));
  }

  Widget _cellulaData() {
    return Container(
      width: 60,
      height: 21,
      child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: () async {},
          child: FSvgImage('assets/icons/percenter.svg', width: 130)),
    );
  }

  Widget _signal(CollarInfo item) {
    int strength = 0;
    if (UserData().collarList.length != 0) {
      if (UserData().isNotCollarPet(UserData().defaultPetInfo.petId)) {
        if (UserData().defaultCollarInfo.online == true) {
          if (UserData().defaultCollarInfo.networkInfo?.type == 1) {
            if ((UserData()
                        .defaultCollarInfo
                        .networkInfo
                        ?.collarWifiInfo
                        ?.rssi ??
                    0) <
                70) {
              strength = 1;
            } else if ((UserData()
                            .defaultCollarInfo
                            .networkInfo
                            ?.collarWifiInfo
                            ?.rssi ??
                        0) >=
                    70 &&
                (UserData()
                            .defaultCollarInfo
                            .networkInfo
                            ?.collarWifiInfo
                            ?.rssi ??
                        0) <
                    85) {
              strength = 2;
            } else if ((UserData()
                        .defaultCollarInfo
                        .networkInfo
                        ?.collarWifiInfo
                        ?.rssi ??
                    0) >=
                85) {
              strength = 3;
            }
          } else {
            if ((UserData().defaultCollarInfo.networkInfo?.cellularInfo?.rsrp ??
                    0) <
                75) {
              strength = 4;
            } else if ((UserData()
                            .defaultCollarInfo
                            .networkInfo
                            ?.cellularInfo
                            ?.rsrp ??
                        0) >=
                    75 &&
                (UserData().defaultCollarInfo.networkInfo?.cellularInfo?.rsrp ??
                        0) <
                    90) {
              strength = 5;
            } else if ((UserData()
                        .defaultCollarInfo
                        .networkInfo
                        ?.cellularInfo
                        ?.rsrp ??
                    0) >=
                90) {
              strength = 6;
            }
          }
          ;
        }
      }
    }
    ;
    return Container(
      decoration: BoxDecoration(
          color: Color.fromRGBO(242, 242, 242, 0.5),
          borderRadius: BorderRadius.circular(100)),
      width: 60.w,
      height: 60.w,
      child: strength == 1
          ? FSvgImage('assets/icons/wifi_high.svg', width: 100)
          : strength == 2
              ? FSvgImage('assets/icons/setting_wifi.svg', width: 100)
              : strength == 3
                  ? FSvgImage('assets/icons/wifi_low.svg', width: 100)
                  : strength == 4
                      ? FSvgImage('assets/icons/cellular_high.svg', width: 100)
                      : strength == 5
                          ? FSvgImage('assets/icons/cellular_middle.svg',
                              width: 100)
                          : FSvgImage('assets/icons/cellular_low.svg',
                              width: 50),
    );
  }

  Widget _powerMode(petId, cId, CollarInfo collarInfo) {
    return Container(
      decoration: BoxDecoration(
          color: Color.fromRGBO(242, 242, 242, 0),
          borderRadius: BorderRadius.circular(100)),
      width: 60.w,
      height: 60.w,
      child: FImage(
        "assets/icons/watch_${collarInfo.mode == 0 ? 'light1' : collarInfo.mode == 1 ? 'middle' : 'high'}.png",
        width: 60.w,
        height: 60.w,
      ),
    );
  }

  Widget _settingLink() {
    return GestureDetector(
      child: Container(
          decoration: BoxDecoration(
              color: FColor.colorBlue6C8AF4Light,
              borderRadius: BorderRadius.circular(100)),
          width: 55.w,
          height: 55.w,
          child: _img(
            'setting_links',
            color: FColor.colorBlue6C8AF4Light,
          )),
      behavior: HitTestBehavior.opaque,
    );
  }

  Widget _img(String img, {Color? color}) {
    return Container(
      decoration: BoxDecoration(
          color: color ?? c1, borderRadius: BorderRadius.circular(100)),
      width: 60.w,
      height: 80.w,
      child: FSvgImage(
        'assets/icons/setting/$img.svg',
        width: 40.w,
        height: 40.w,
      ),
    );
  }

  Widget _imgSmall(String img, {Color? color}) {
    return Container(
      decoration: BoxDecoration(
          color: color ?? c1, borderRadius: BorderRadius.circular(100)),
      width: 36.w,
      height: 36.w,
      child: FSvgImage(
        'assets/icons/setting/$img.svg',
        width: 48.w,
        height: 48.w,
      ),
    );
  }

  Widget getVisibility(int type, Color? color) {
    if (type == 0) return _img('visibility_off_black', color: color);
    return _img('visibility_black', color: color);
  }

  Widget getToggle(int mode, Color? color) {
    print('mode  = $mode');
    switch (mode) {
      case 0:
        return _img('toggle_on_black_b', color: color);
      case 1:
        return _img('toggle_off_black', color: color);
      case 2:
        return _img('toggle_on_black_t', color: color);
      default:
        return _img('toggle_on_black_b', color: color);
    }
  }

  Widget getBattery(int size, Color? color) {
    Widget battery;
    if (size == 100) {
      battery = _img('battery_std_black', color: color);
    } else if (size <= 0) {
      battery = _img('battery_alert_black', color: color);
    } else {
      battery = _img('battery_charging_full_black', color: color);
    }
    return Column(
      children: [
        battery,
        Text('$size%', style: FStyle.getBTS(10.sp, color: c))
      ],
    );
  }
}
