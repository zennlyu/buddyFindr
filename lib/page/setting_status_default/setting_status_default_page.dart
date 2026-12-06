import 'package:event_bus/event_bus.dart';
import 'package:followcat/base_widget/f_image.dart';
import 'package:followcat/common/f_color.dart';
import 'package:followcat/core/event_bus.dart';
import 'package:followcat/model/collar_info.dart';
import 'package:followcat/util/event_bus_action.dart';
import 'package:followcat/util/f_route.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:followcat/compat/getx_shim.dart';
import 'package:percent_indicator/percent_indicator.dart';
import 'setting_status_default_logic.dart';
import 'package:followcat/core/app_log.dart';
import 'package:followcat/data/pet_store.dart';

EventBus eventBusCollarIndex = new EventBus();

//自己的猫，可以编辑
class SettingStatusDefaultPage extends StatefulWidget {
  final Function openEndDrawer;
  const SettingStatusDefaultPage(this.openEndDrawer);
  @override
  State<SettingStatusDefaultPage> createState() =>
      _SettingStatusDefaultPageState();
}

class _SettingStatusDefaultPageState extends State<SettingStatusDefaultPage> {
  var eventDiscript;
  final logic = Get.put(SettingStatusDefaultLogic());

  int strength = 1;

  CollarInfo? item =
      PetStore().collarList.length == 0 ? null : PetStore().collarList[0];

  @override
  initState() {
    eventBus.fire(UpdateCollarListEvent());
    eventBus.fire(UpdateCollarEvent());
    AppLog.d("默认猫是：${PetStore().defaultPetInfo.petId}");
    AppLog.d(
        "默认猫没有绑定项圈: ${PetStore().notCollarPetInfoList.contains(PetStore().defaultPetInfo)}");
    AppLog.d("未绑定项圈的数量: ${PetStore().notCollarPetInfoList.length}");
    eventBus.on<SwitchPetChatEvent>().listen((event) async {
      if (PetStore().collarList.length != 0) {
        if (PetStore()
            .notCollarPetInfoList
            .contains(PetStore().defaultPetInfo)) {
          if (PetStore().defaultCollarInfo.online == true) {
            if (PetStore().defaultCollarInfo.networkInfo?.type == 1) {
              if ((PetStore()
                          .defaultCollarInfo
                          .networkInfo
                          ?.collarWifiInfo
                          ?.rssi ??
                      0) <
                  70) {
                strength = 1;
              } else if ((PetStore()
                              .defaultCollarInfo
                              .networkInfo
                              ?.collarWifiInfo
                              ?.rssi ??
                          0) >=
                      70 &&
                  (PetStore()
                              .defaultCollarInfo
                              .networkInfo
                              ?.collarWifiInfo
                              ?.rssi ??
                          0) <
                      85) {
                strength = 2;
              } else if ((PetStore()
                          .defaultCollarInfo
                          .networkInfo
                          ?.collarWifiInfo
                          ?.rssi ??
                      0) >=
                  85) {
                strength = 3;
              }
            } else {
              if ((PetStore()
                          .defaultCollarInfo
                          .networkInfo
                          ?.cellularInfo
                          ?.rsrp ??
                      0) <
                  75) {
                strength = 4;
              } else if ((PetStore()
                              .defaultCollarInfo
                              .networkInfo
                              ?.cellularInfo
                              ?.rsrp ??
                          0) >=
                      75 &&
                  (PetStore()
                              .defaultCollarInfo
                              .networkInfo
                              ?.cellularInfo
                              ?.rsrp ??
                          0) <
                      90) {
                strength = 5;
              } else if ((PetStore()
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
          } else {}
        }
      }
    });
    if (PetStore().collarList.length != 0) {
      if (PetStore().notCollarPetInfoList.contains(PetStore().defaultPetInfo)) {
        strength = 0;
        AppLog.d(
            " if (PetStore().notCollarPetInfoList.contains(PetStore().defaultPetInfo)) $strength");
      } else {
        if (PetStore().defaultCollarInfo.online == true) {
          if (PetStore().defaultCollarInfo.networkInfo?.type == 1) {
            if ((PetStore()
                        .defaultCollarInfo
                        .networkInfo
                        ?.collarWifiInfo
                        ?.rssi ??
                    0) <
                70) {
              strength = 1;
            } else if ((PetStore()
                            .defaultCollarInfo
                            .networkInfo
                            ?.collarWifiInfo
                            ?.rssi ??
                        0) >=
                    70 &&
                (PetStore()
                            .defaultCollarInfo
                            .networkInfo
                            ?.collarWifiInfo
                            ?.rssi ??
                        0) <
                    85) {
              strength = 2;
            } else if ((PetStore()
                        .defaultCollarInfo
                        .networkInfo
                        ?.collarWifiInfo
                        ?.rssi ??
                    0) >=
                85) {
              strength = 3;
            }
          } else {
            if ((PetStore().defaultCollarInfo.networkInfo?.cellularInfo?.rsrp ??
                    0) <
                75) {
              strength = 4;
            } else if ((PetStore()
                            .defaultCollarInfo
                            .networkInfo
                            ?.cellularInfo
                            ?.rsrp ??
                        0) >=
                    75 &&
                (PetStore().defaultCollarInfo.networkInfo?.cellularInfo?.rsrp ??
                        0) <
                    90) {
              strength = 5;
            } else if ((PetStore()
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
        } else {}
      }
    }
    logic.getBatteryPercentage(PetStore().defaultCollarInfo).then((percent) {
      percent = logic.percent;
      super.initState();
    });
    // eventBus.on<UpdateFrequencyEvent>().listen((event) async {
    //   AppLog.d("UpdateFrequencyEvent called");
    //   FTips.toast("UpdateFrequencyEvent called");
    //   logic.update();
    // });
    eventBus.on<UpdateBatteryPercent>().listen((event) async {
      setState(() {
        logic.percent = event.battery;
        AppLog.d("Place Page: ${logic.percent}");
      });
      Get.appUpdate();
    });
  }

  @override
  dispose() {
    eventDiscript.cancel(); // State销毁时，清理注册
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GetBuilder<SettingStatusDefaultLogic>(
      init: SettingStatusDefaultLogic(),
      builder: (ctrl) => Scaffold(
          backgroundColor: FColor.white,
          body: RefreshIndicator(
            onRefresh: () async {
              Get.appUpdate();
            },
            child: PetStore().collarList.length == 0
                ? SingleChildScrollView(
                    child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                          margin:
                              EdgeInsets.only(left: 28.w, top: 56, right: 28.w),
                          child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  "Status",
                                  style: FStyle.getBTS(32),
                                ),
                                Container(
                                  child: Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    crossAxisAlignment:
                                        CrossAxisAlignment.center,
                                    children: [
                                      Container(
                                        width: 35.w,
                                        height: 35.w,
                                        decoration: BoxDecoration(
                                          color: FColor.colorGrayD9D9D9, // 背景色
                                          borderRadius:
                                              BorderRadius.circular((18)),
                                        ),
                                        child: GestureDetector(
                                          onTap: () {
                                            FRoute.push(FRoute.setting,
                                                arguments:
                                                    widget.openEndDrawer);
                                          },
                                          child: FSvgImage(
                                              'assets/icons/setting_list.svg',
                                              width: 21.w,
                                              height: 21.w,
                                              radius: 100),
                                        ),
                                      ),
                                      const SizedBox(
                                        width: 20,
                                      ),
                                      Stack(
                                        alignment: Alignment.center,
                                        children: [
                                          CircularPercentIndicator(
                                            radius: 28.0,
                                            lineWidth: 5.0,
                                            animation: true,
                                            percent: 0,
                                            circularStrokeCap:
                                                CircularStrokeCap.round,
                                            progressColor:
                                                FColor.colorGreenBattery,
                                          ),
                                          GestureDetector(
                                            onTap: () {
                                              widget.openEndDrawer.call();
                                            },
                                            child: FImage(
                                                'assets/icons/cat.png',
                                                width: 42.w,
                                                height: 42.w,
                                                url: PetStore()
                                                    .defaultPetInfo
                                                    .avt,
                                                radius: 100),
                                          ),
                                        ],
                                      )
                                    ],
                                  ),
                                ),
                              ])),
                      SizedBox(height: 70.w),
                      Container(
                        padding: const EdgeInsets.only(left: 12, right: 12),
                        child: Row(
                          children: [
                            Container(
                                margin: const EdgeInsets.only(left: 35),
                                padding: const EdgeInsets.all(8),
                                width: 150,
                                height: 150,
                                decoration: BoxDecoration(
                                    color: FColor.white, // 背景色
                                    borderRadius: BorderRadius.circular((18)),
                                    boxShadow: <BoxShadow>[
                                      BoxShadow(
                                          blurRadius: 10,
                                          offset: Offset.zero,
                                          color: Colors.grey
                                              .withValues(alpha: 0.3))
                                    ]),
                                child: GestureDetector(
                                  behavior: HitTestBehavior.opaque,
                                  onTap: () {
                                    FRoute.push(FRoute.pair, arguments: {
                                      'form': FRoute.pairWifi,
                                      'petId': PetStore().defaultPetInfo.petId
                                    }, result: (v) {
                                      ctrl.update();
                                    });
                                  },
                                  child: Container(
                                    padding: const EdgeInsets.all(10),
                                    child: Column(
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceEvenly,
                                      children: [
                                        const FSvgImage(
                                            'assets/icons/setting_link_single.svg',
                                            width: 60),
                                        Text(
                                          "Link followcat Device for more",
                                          style: FStyle.getHTS(13),
                                          textAlign: TextAlign.center,
                                        ),
                                      ],
                                    ),
                                  ),
                                )),
                          ],
                        ),
                      ),
                      const SizedBox(
                        height: 30,
                      ),
                    ],
                  ))
                : PetStore().isNotCollarPet(PetStore().defaultPetInfo.petId)
                    // 未绑定
                    ? SingleChildScrollView(
                        child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                              margin: EdgeInsets.only(
                                  left: 28.w, top: 56, right: 28.w),
                              child: Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text(
                                      "Status",
                                      style: FStyle.getBTS(32),
                                    ),
                                    Container(
                                      child: Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.spaceBetween,
                                        crossAxisAlignment:
                                            CrossAxisAlignment.center,
                                        children: [
                                          Container(
                                            width: 35.w,
                                            height: 35.w,
                                            decoration: BoxDecoration(
                                              color:
                                                  FColor.colorGrayD9D9D9, // 背景色
                                              borderRadius:
                                                  BorderRadius.circular((18)),
                                            ),
                                            child: GestureDetector(
                                              onTap: () {
                                                FRoute.push(FRoute.setting,
                                                    arguments:
                                                        widget.openEndDrawer);
                                              },
                                              child: FSvgImage(
                                                  'assets/icons/setting_list.svg',
                                                  width: 21.w,
                                                  height: 21.w,
                                                  radius: 100),
                                            ),
                                          ),
                                          const SizedBox(
                                            width: 20,
                                          ),
                                          Stack(
                                            alignment: Alignment.center,
                                            children: [
                                              CircularPercentIndicator(
                                                radius: 28.0,
                                                lineWidth: 5.0,
                                                animation: true,
                                                percent: 0,
                                                circularStrokeCap:
                                                    CircularStrokeCap.round,
                                                progressColor:
                                                    FColor.colorGreenBattery,
                                              ),
                                              GestureDetector(
                                                onTap: () {
                                                  widget.openEndDrawer.call();
                                                },
                                                child: FImage(
                                                    'assets/icons/cat.png',
                                                    width: 42.w,
                                                    height: 42.w,
                                                    url: PetStore()
                                                        .defaultPetInfo
                                                        .avt,
                                                    radius: 100),
                                              ),
                                            ],
                                          )
                                        ],
                                      ),
                                    ),
                                  ])),
                          SizedBox(height: 70.w),
                          Container(
                            padding: const EdgeInsets.only(left: 12, right: 12),
                            child: Row(
                              children: [
                                Container(
                                    margin: const EdgeInsets.only(left: 35),
                                    padding: const EdgeInsets.all(8),
                                    width: 150,
                                    height: 150,
                                    decoration: BoxDecoration(
                                        color: FColor.white, // 背景色
                                        borderRadius:
                                            BorderRadius.circular((18)),
                                        boxShadow: <BoxShadow>[
                                          BoxShadow(
                                              blurRadius: 10,
                                              offset: Offset.zero,
                                              color: Colors.grey
                                                  .withValues(alpha: 0.3))
                                        ]),
                                    child: GestureDetector(
                                      behavior: HitTestBehavior.opaque,
                                      onTap: () {
                                        FRoute.push(FRoute.pair, arguments: {
                                          'form': FRoute.pairWifi,
                                          'petId':
                                              PetStore().defaultPetInfo.petId
                                        }, result: (v) {
                                          ctrl.update();
                                        });
                                      },
                                      child: Container(
                                        padding: const EdgeInsets.all(10),
                                        child: Column(
                                          mainAxisAlignment:
                                              MainAxisAlignment.spaceEvenly,
                                          children: [
                                            const FSvgImage(
                                                'assets/icons/setting_link_single.svg',
                                                width: 60),
                                            Text(
                                              "Link followcat Device for more",
                                              style: FStyle.getHTS(13),
                                              textAlign: TextAlign.center,
                                            ),
                                          ],
                                        ),
                                      ),
                                    )),
                              ],
                            ),
                          ),
                          const SizedBox(
                            height: 30,
                          ),
                        ],
                      ))
                    : PetStore().defaultCollarInfo.online == false
                        // 离线
                        ? SingleChildScrollView(
                            child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Container(
                                  margin: EdgeInsets.only(
                                      left: 28.w, top: 56, right: 28.w),
                                  child: Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceBetween,
                                      children: [
                                        Text(
                                          "Status",
                                          style: FStyle.getBTS(32),
                                        ),
                                        Container(
                                          child: Row(
                                            mainAxisAlignment:
                                                MainAxisAlignment.spaceBetween,
                                            crossAxisAlignment:
                                                CrossAxisAlignment.center,
                                            children: [
                                              Container(
                                                width: 35.w,
                                                height: 35.w,
                                                decoration: BoxDecoration(
                                                  color: FColor
                                                      .colorGrayD9D9D9, // 背景色
                                                  borderRadius:
                                                      BorderRadius.circular(
                                                          (18)),
                                                ),
                                                child: GestureDetector(
                                                  onTap: () {
                                                    FRoute.push(FRoute.setting,
                                                        arguments: widget
                                                            .openEndDrawer);
                                                  },
                                                  child: FSvgImage(
                                                      'assets/icons/setting_list.svg',
                                                      width: 21.w,
                                                      height: 21.w,
                                                      radius: 100),
                                                ),
                                              ),
                                              const SizedBox(
                                                width: 20,
                                              ),
                                              Stack(
                                                alignment: Alignment.center,
                                                children: [
                                                  CircularPercentIndicator(
                                                    radius: 28.0,
                                                    lineWidth: 5.0,
                                                    animation: true,
                                                    percent: 0,
                                                    circularStrokeCap:
                                                        CircularStrokeCap.round,
                                                    progressColor: FColor
                                                        .colorGreenBattery,
                                                  ),
                                                  GestureDetector(
                                                    onTap: () {
                                                      widget.openEndDrawer
                                                          .call();
                                                    },
                                                    child: FImage(
                                                        'assets/icons/cat.png',
                                                        width: 42.w,
                                                        height: 42.w,
                                                        url: PetStore()
                                                            .defaultPetInfo
                                                            .avt,
                                                        radius: 100),
                                                  ),
                                                ],
                                              )
                                            ],
                                          ),
                                        ),
                                      ])),
                              SizedBox(height: 70.w),
                              Container(
                                padding:
                                    const EdgeInsets.only(left: 12, right: 12),
                                child: Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceEvenly,
                                  children: [
                                    Container(
                                      padding: const EdgeInsets.all(8),
                                      width: 150,
                                      height: 150,
                                      decoration: BoxDecoration(
                                          color: FColor.white, // 背景色
                                          borderRadius:
                                              BorderRadius.circular((18)),
                                          boxShadow: <BoxShadow>[
                                            BoxShadow(
                                                blurRadius: 10,
                                                offset: Offset.zero,
                                                color: Colors.grey
                                                    .withValues(alpha: 0.3))
                                          ]),
                                      child: Column(
                                        mainAxisAlignment:
                                            MainAxisAlignment.spaceAround,
                                        children: [
                                          Row(
                                            mainAxisAlignment:
                                                MainAxisAlignment.spaceBetween,
                                            crossAxisAlignment:
                                                CrossAxisAlignment.center,
                                            children: [
                                              Text(
                                                "Device",
                                                style: FStyle.getPTS(12),
                                              ),
                                            ],
                                          ),
                                          const SizedBox(
                                            height: 1,
                                          ),
                                          GestureDetector(
                                              behavior: HitTestBehavior.opaque,
                                              onTap: () async {
                                                FRoute.push(
                                                    FRoute.settingCollar,
                                                    arguments: PetStore()
                                                        .defaultCollarInfo);
                                              },
                                              child: const FImage(
                                                  "assets/icons/product_demo.png")),
                                          const SizedBox(
                                            height: 1,
                                          ),
                                          Center(
                                            child: Text(
                                              "KolaCollar",
                                              style: FStyle.getHTS(12),
                                            ),
                                          )
                                        ],
                                      ),
                                    ),
                                    Container(
                                        padding: const EdgeInsets.all(8),
                                        width: 150,
                                        height: 150,
                                        decoration: BoxDecoration(
                                            color: FColor.white, // 背景色
                                            borderRadius:
                                                BorderRadius.circular((18)),
                                            boxShadow: <BoxShadow>[
                                              BoxShadow(
                                                  blurRadius: 10,
                                                  offset: Offset.zero,
                                                  color: Colors.grey
                                                      .withValues(alpha: 0.3))
                                            ]),
                                        child: GestureDetector(
                                          behavior: HitTestBehavior.opaque,
                                          onTap: () {
                                            FRoute.push(FRoute.changeWifi,
                                                arguments: PetStore()
                                                    .defaultCollarInfo);
                                          },
                                          child: Container(
                                            padding: const EdgeInsets.all(10),
                                            child: Column(
                                              mainAxisAlignment:
                                                  MainAxisAlignment.spaceEvenly,
                                              children: [
                                                const FSvgImage(
                                                    'assets/icons/device_offline.svg',
                                                    width: 60),
                                                Text(
                                                  "Device Offline",
                                                  style: FStyle.getHTS(12),
                                                ),
                                                Text(
                                                  "Check the network",
                                                  style: FStyle.getHTS(12,
                                                      color: FColor
                                                          .colorBlue4D5DFA),
                                                ),
                                              ],
                                            ),
                                          ),
                                        )),
                                  ],
                                ),
                              ),
                              const SizedBox(
                                height: 30,
                              ),
                            ],
                          ))
                        // 在线
                        : SingleChildScrollView(
                            child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Container(
                                  margin: EdgeInsets.only(
                                      left: 28.w, top: 56, right: 28.w),
                                  child: Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceBetween,
                                      children: [
                                        Text(
                                          "Status",
                                          style: FStyle.getBTS(32),
                                        ),
                                        Container(
                                          child: Row(
                                            mainAxisAlignment:
                                                MainAxisAlignment.start,
                                            crossAxisAlignment:
                                                CrossAxisAlignment.center,
                                            children: [
                                              Container(
                                                width: 35.w,
                                                height: 35.w,
                                                decoration: BoxDecoration(
                                                  color: FColor
                                                      .colorGrayD9D9D9, // 背景色
                                                  borderRadius:
                                                      BorderRadius.circular(
                                                          (18)),
                                                ),
                                                child: GestureDetector(
                                                  onTap: () {
                                                    FRoute.push(FRoute.setting,
                                                        arguments: widget
                                                            .openEndDrawer);
                                                  },
                                                  child: FSvgImage(
                                                      'assets/icons/setting_list.svg',
                                                      width: 21.w,
                                                      height: 21.w,
                                                      radius: 100),
                                                ),
                                              ),
                                              const SizedBox(
                                                width: 20,
                                              ),
                                              Stack(
                                                alignment: Alignment.center,
                                                children: [
                                                  CircularPercentIndicator(
                                                    radius: 28.0,
                                                    lineWidth: 5.0,
                                                    animation: true,
                                                    percent: PetStore()
                                                                .defaultCollarInfo
                                                                .online !=
                                                            false
                                                        ? (PetStore()
                                                                    .defaultCollarInfo
                                                                    .battery ??
                                                                0) *
                                                            0.01
                                                        : 0,
                                                    circularStrokeCap:
                                                        CircularStrokeCap.round,
                                                    progressColor: FColor
                                                        .colorGreenBattery,
                                                  ),
                                                  GestureDetector(
                                                    onTap: () {
                                                      widget.openEndDrawer
                                                          .call();
                                                    },
                                                    child: FImage(
                                                        'assets/icons/cat.png',
                                                        width: 42.w,
                                                        height: 42.w,
                                                        url: PetStore()
                                                            .defaultPetInfo
                                                            .avt,
                                                        radius: 100),
                                                  ),
                                                ],
                                              )
                                            ],
                                          ),
                                        ),
                                      ])),
                              SizedBox(height: 120.w),
                              Container(
                                padding:
                                    const EdgeInsets.only(left: 12, right: 12),
                                child: Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceEvenly,
                                  children: [
                                    Container(
                                      padding: const EdgeInsets.all(8),
                                      width: 150,
                                      height: 150,
                                      decoration: BoxDecoration(
                                          color: FColor.white, // 背景色
                                          borderRadius:
                                              BorderRadius.circular((18)),
                                          boxShadow: <BoxShadow>[
                                            BoxShadow(
                                                blurRadius: 10,
                                                offset: Offset.zero,
                                                color: Colors.grey
                                                    .withValues(alpha: 0.3))
                                          ]),
                                      child: Column(
                                        mainAxisAlignment:
                                            MainAxisAlignment.spaceAround,
                                        children: [
                                          Row(
                                            mainAxisAlignment:
                                                MainAxisAlignment.spaceBetween,
                                            crossAxisAlignment:
                                                CrossAxisAlignment.center,
                                            children: [
                                              Text(
                                                "Device",
                                                style: FStyle.getPTS(12),
                                              ),
                                            ],
                                          ),
                                          const SizedBox(
                                            height: 1,
                                          ),
                                          GestureDetector(
                                              behavior: HitTestBehavior.opaque,
                                              onTap: () async {
                                                FRoute.push(
                                                    FRoute.settingCollar,
                                                    arguments: PetStore()
                                                        .defaultCollarInfo);
                                              },
                                              child: const FImage(
                                                  "assets/icons/product_demo.png")),
                                          const SizedBox(
                                            height: 1,
                                          ),
                                          Center(
                                            child: Text(
                                              "KolaCollar",
                                              style: FStyle.getHTS(12),
                                            ),
                                          )
                                        ],
                                      ),
                                    ),
                                    Container(
                                      padding: const EdgeInsets.all(8),
                                      width: 150,
                                      height: 150,
                                      decoration: BoxDecoration(
                                          color: FColor.white, // 背景色
                                          borderRadius:
                                              BorderRadius.circular((18)),
                                          boxShadow: <BoxShadow>[
                                            BoxShadow(
                                                blurRadius: 10,
                                                offset: Offset.zero,
                                                color: Colors.grey
                                                    .withValues(alpha: 0.3))
                                          ]),
                                      child: Column(
                                        mainAxisAlignment:
                                            MainAxisAlignment.spaceEvenly,
                                        children: [
                                          Row(
                                            mainAxisAlignment:
                                                MainAxisAlignment.spaceBetween,
                                            crossAxisAlignment:
                                                CrossAxisAlignment.center,
                                            children: [
                                              Text(
                                                "Network",
                                                style: FStyle.getPTS(12),
                                              ),
                                            ],
                                          ),
                                          const SizedBox(
                                            height: 1,
                                          ),
                                          GestureDetector(
                                              behavior: HitTestBehavior.opaque,
                                              onTap: () async {
                                                FRoute.push(FRoute.changeWifi,
                                                    arguments: PetStore()
                                                        .defaultCollarInfo);
                                              },
                                              child: strength == 1
                                                  ? const FSvgImage(
                                                      'assets/icons/wifi_high.svg',
                                                      width: 100)
                                                  : strength == 2
                                                      ? const FSvgImage(
                                                          'assets/icons/setting_wifi.svg',
                                                          width: 100)
                                                      : strength == 3
                                                          ? const FSvgImage(
                                                              'assets/icons/wifi_low.svg',
                                                              width: 100)
                                                          : strength == 4
                                                              ? const FSvgImage(
                                                                  'assets/icons/cellular_high.svg',
                                                                  width: 100)
                                                              : strength == 5
                                                                  ? const FSvgImage(
                                                                      'assets/icons/cellular_middle.svg',
                                                                      width:
                                                                          100)
                                                                  : const FSvgImage(
                                                                      'assets/icons/cellular_low.svg',
                                                                      width:
                                                                          100)),
                                          const SizedBox(
                                            height: 2,
                                          ),
                                          PetStore()
                                                      .defaultCollarInfo
                                                      .networkInfo
                                                      ?.type ==
                                                  1
                                              ? Text(
                                                  "${PetStore().defaultCollarInfo.networkInfo?.collarWifiInfo?.ssid}",
                                                  style: FStyle.getHTS(12),
                                                )
                                              : PetStore()
                                                          .defaultCollarInfo
                                                          .networkInfo
                                                          ?.type ==
                                                      2
                                                  ? Text(
                                                      "${PetStore().defaultCollarInfo.networkInfo?.cellularInfo?.cell_id}",
                                                      style: FStyle.getHTS(12),
                                                    )
                                                  : Text(
                                                      "No Network",
                                                      style: FStyle.getHTS(12),
                                                    ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              Container(
                                padding:
                                    const EdgeInsets.only(left: 12, right: 12),
                              ),
                              const SizedBox(
                                height: 30,
                              ),
                              Container(
                                padding:
                                    const EdgeInsets.only(left: 12, right: 12),
                                child: Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceEvenly,
                                  children: [
                                    Container(
                                      padding: const EdgeInsets.all(8),
                                      width: 150,
                                      height: 150,
                                      decoration: BoxDecoration(
                                          color: FColor.white, // 背景色
                                          borderRadius:
                                              BorderRadius.circular((18)),
                                          boxShadow: <BoxShadow>[
                                            BoxShadow(
                                                blurRadius: 10,
                                                offset: Offset.zero,
                                                color: Colors.grey
                                                    .withValues(alpha: 0.3))
                                          ]),
                                      child: Column(
                                        mainAxisAlignment:
                                            MainAxisAlignment.spaceEvenly,
                                        children: [
                                          Row(
                                            mainAxisAlignment:
                                                MainAxisAlignment.spaceBetween,
                                            crossAxisAlignment:
                                                CrossAxisAlignment.center,
                                            children: [
                                              Text(
                                                "Tracking",
                                                style: FStyle.getPTS(12),
                                              ),
                                            ],
                                          ),
                                          const SizedBox(
                                            height: 10.5,
                                          ),
                                          GestureDetector(
                                            behavior: HitTestBehavior.opaque,
                                            onTap: () async {
                                              FRoute.push(FRoute.dashBoard);
                                            },
                                            child: PetStore()
                                                        .defaultCollarInfo
                                                        .mode ==
                                                    0
                                                ? const FImage(
                                                    "assets/icons/watch_light1.png",
                                                    width: 100,
                                                  )
                                                : PetStore()
                                                            .defaultCollarInfo
                                                            .mode ==
                                                        1
                                                    ? const FImage(
                                                        "assets/icons/watch_middle.png",
                                                        width: 100,
                                                      )
                                                    : const FImage(
                                                        "assets/icons/watch_high.png",
                                                        width: 100,
                                                      ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    Container(
                                      padding: const EdgeInsets.all(8),
                                      width: 150,
                                      height: 150,
                                      decoration: BoxDecoration(
                                          color: FColor.white, // 背景色
                                          borderRadius:
                                              BorderRadius.circular((18)),
                                          boxShadow: <BoxShadow>[
                                            BoxShadow(
                                                blurRadius: 10,
                                                offset: Offset.zero,
                                                color: Colors.grey
                                                    .withValues(alpha: 0.3))
                                          ]),
                                      child: Column(
                                        mainAxisAlignment:
                                            MainAxisAlignment.spaceAround,
                                        children: [
                                          Row(
                                            mainAxisAlignment:
                                                MainAxisAlignment.spaceBetween,
                                            crossAxisAlignment:
                                                CrossAxisAlignment.center,
                                            children: [
                                              Text(
                                                "Cellular Data",
                                                style: FStyle.getPTS(12),
                                              ),
                                            ],
                                          ),
                                          const SizedBox(
                                            height: 12,
                                          ),
                                          GestureDetector(
                                              behavior: HitTestBehavior.opaque,
                                              onTap: () async {
                                                FRoute.push(
                                                    FRoute.settingCellular);
                                              },
                                              child: const FSvgImage(
                                                  'assets/icons/percenter.svg',
                                                  width: 130)),
                                          const SizedBox(
                                            height: 10,
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(
                                height: 60,
                              ),
                            ],
                          )),
          )),
    );
  }
}
