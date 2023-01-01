import 'package:followcat/base_widget/collar_bottom/collar_bottom_sheet.dart';
import 'package:followcat/base_widget/f_appbar.dart';
import 'package:followcat/base_widget/f_image.dart';
import 'package:followcat/base_widget/f_tips.dart';
import 'package:followcat/base_widget/simple_confirm_dialog.dart';
import 'package:followcat/base_widget/toggle_bottom_sheet.dart';
import 'package:followcat/common/f_color.dart';
import 'package:followcat/data/user_data.dart';
import 'package:followcat/model/collar_info.dart';
import 'package:followcat/page/cat_info/cat_info_logic.dart';
import 'package:followcat/util/event_bus_action.dart';
import 'package:followcat/util/f_route.dart';
import 'package:followcat/util/f_util.dart';

import 'package:flutter/cupertino.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../main.dart';
import 'setting_new_logic.dart';

class SettingPage extends StatefulWidget {
  final Function openEndDrawer;
  SettingPage(this.openEndDrawer);
  @override
  _SettingPage createState() => new _SettingPage();
}

class _SettingPage extends State<SettingPage> {
  final logic = Get.put(SettingLogic());
  TapGestureRecognizer recognizerLogin = TapGestureRecognizer();
  Color c = Color(0xff6A6AAF);
  Color c2 = Color(0xffCCCCFF);

  Color c1 = Color(0xffE6E6E6);
  @override
  void initState() {
    recognizerLogin.onTap = () {
      Get.back();
    };
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return GetBuilder<SettingLogic>(
      init: SettingLogic(),
      builder: (ctrl) => Scaffold(
        appBar: FAppBar(
          title: 'Device'.tr,
          needLeading: false,
          actions: [
            Builder(builder: (context) {
              return GestureDetector(
                onTap: () {
                  widget.openEndDrawer?.call();
                },
                child: FImage('assets/icons/cat.png',
                    width: 36.w,
                    height: 36.w,
                    url: UserData().defaultPetInfo?.avt,
                    radius: 100),

              );
            }),
            SizedBox(width: 17.w)
          ],
        ),
        body: RefreshIndicator(
          onRefresh: () async {
            await UserData().userCollars();
            eventBus.fire(UpdateCollarListEvent());
          },
          child: ListView(children: [
            SizedBox(height: 100),
            ...List.generate(6, (index) => _item(index, ctrl)).toList()
          ]),

        ),
      ),
    );
  }

  _item(int index, SettingLogic ctrl) {
    //绑定项圈列表
    if (FUtil.lengthOfList(UserData().collarList) > index) {
      CollarInfo item = UserData().collarList[index];
      if (item.online != true) {

        //未注册 只能更新是否注册
        return Container(
          padding: EdgeInsets.only(left: 20.w, right: 20.w, bottom: 40.w),
          child: Wrap(
            spacing: 15.w,
            children: [
              GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () {
                    CollarBottomSheet.show(context, item);
                  },
                  child: _img('app_icon', color: c2)),
              _img('signal_cellular_alt_black'),
              _img('wifi_black'),
              _img('toggle_off_black'),
              _img('battery_std_black'),
              _img('visibility_off_black'),
              _pet(item.avt, item.petId)
            ],
          ),
        );
      }
      //已注册
      return Container(
        padding: EdgeInsets.only(left: 20.w, right: 20.w, bottom: 40.w),
        child: Wrap(
          spacing: 15.w,
          children: [
            GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () {
                  CollarBottomSheet.show(context, item);
                },
                child: _img('app_icon', color: c)),
            _img('signal_cellular_alt_black',
                color: item.networkInfo.type == 2 ? c : c2),

            GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () {
                SimpleConfirmDialog.show(
                    context: context,
                    content: '',
                    title: 'Change wifi or hotspot'.tr,
                    cancelButtonString: 'Wifi',
                    okButtonString: 'HotSpot',
                    onOK: () {
                      FRoute.push(FRoute.changeHotspot, arguments: item);
                    },
                    onCancel: () {
                      FRoute.push(FRoute.changeWifi, arguments: item);

                    });
              },
              child: _img('wifi_black', color: item.networkInfo.type == 1 ? c : c2),
            ),
            GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () {
                ToggleBottomSheet.show(context, item, (int mode) {
                  if (mode != item.mode) {
                    ctrl.setMode(item, mode);
                  }
                });
              },
              child: getToggle(item.mode, c),
            ),
            GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () async {
                ctrl.updateBattery(item);

              },
              child: getBattery(item.battery, c),
            ),
            GestureDetector(
              behavior: HitTestBehavior.opaque,
              child: getVisibility(item.visible, c),
              onTap: () {
                ctrl.setVisible(item, item.visible == 1 ? 0 : 1);
              },
            ),
            _pet(item.avt, item.petId)
          ],
        ),
      );
    }
    //没绑定项圈列表
    if (FUtil.lengthOfList(UserData().notCollarPetInfoList) >
        (index - FUtil.lengthOfList(UserData().collarList))) {

      return Container(
        padding: EdgeInsets.only(left: 20.w, right: 20.w, bottom: 40.w),
        child: Wrap(
          spacing: 15.w,
          children: [
            GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () {
                  FRoute.push(FRoute.pair, arguments: {
                    'form': FRoute.pairWifi,
                    'petId': UserData()
                        .notCollarPetInfoList[
                            index - FUtil.lengthOfList(UserData().collarList)]
                        .petId
                  }, result: (v) {

                    ctrl.update();
                  });
                },
                child: _img('app_icon')),
            _img('signal_cellular_alt_black'),
            _img('wifi_black'),
            _img('toggle_off_black'),
            _img('battery_std_black'),
            _img('visibility_off_black'),
            _pet(
                UserData()
                    .notCollarPetInfoList[
                        index - FUtil.lengthOfList(UserData().collarList)]
                    .avt,
                UserData()
                    .notCollarPetInfoList[
                        index - FUtil.lengthOfList(UserData().collarList)]
                    .petId)

          ],
        ),
      );
    }
    return Container(
      padding: EdgeInsets.only(left: 20.w, right: 20.w, bottom: 40.w),
      child: Wrap(
        spacing: 15.w,
        children: [
          _img('app_icon'),
          _img('signal_cellular_alt_black'),
          _img('wifi_black'),
          _img('toggle_off_black'),
          _img('battery_std_black'),
          _img('visibility_off_black'),
          GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () {
              SimpleConfirmDialog.show(
                  context: context,
                  content: '',
                  title: 'Add a pet'.tr,
                  cancelButtonString: 'Cat'.tr,
                  okButtonString: 'Dog'.tr,
                  onOK: () {
                    FRoute.push(FRoute.catInfo, arguments: {
                      'form': FRoute.home,
                      'petType': PetType.dog
                    });
                  },
                  onCancel: () {
                    FRoute.push(FRoute.catInfo, arguments: {
                      'form': FRoute.home,
                      'petType': PetType.cat
                    });

                  });
            },
            child: _img('add_circle_black'),
          ),
        ],
      ),
    );
  }

  Widget _pet(avt, petId) {
    return GestureDetector(
      child: FImage(null, width: 36, height: 36, url: avt, radius: 100),
      behavior: HitTestBehavior.opaque,
      onTap: () {
        FRoute.push(FRoute.catDetail, arguments: petId);
      },
    );
  }

  Widget _img(String img, {Color color}) {
    return Container(
      decoration: BoxDecoration(color: color ?? c1, borderRadius: BorderRadius.circular(100)),
      width: 36.w,
      height: 36.w,
      child: FSvgImage(
        'assets/icons/setting/$img.svg',
        width: 24.w,
        height: 24.w,
      ),
    );
  }

  Widget getVisibility(int type, Color color) {
    if (type == 0) return _img('visibility_off_black', color: color);
    return _img('visibility_black', color: color);
  }

  Widget getToggle(int mode, Color color) {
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

  Widget getBattery(int size, Color color) {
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

