import 'package:date_format/date_format.dart';
import 'package:followcat/page/Rescue/rescue_logic.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:followcat/util/f_route.dart';
import 'package:get/get_state_manager/src/simple/get_state.dart';

import '../../base_widget/f_appbar.dart';
import '../../base_widget/f_image.dart';
import '../../base_widget/remove_item.dart';
import '../../base_widget/simple_confirm_dialog.dart';
import '../../common/f_color.dart';
import '../../model/lost_pet_gps_info.dart';
import '../../util/date_time_util.dart';
import '../../util/f_util.dart';

class RescuePage extends StatefulWidget {
  const RescuePage({Key key}) : super(key: key);

  @override
  State<RescuePage> createState() => _RescuePageState();
}

class _RescuePageState extends State<RescuePage> {
  @override
  Widget build(BuildContext context) {
    return GetBuilder<RescueLogic>(
        tag: DateTime.now().millisecondsSinceEpoch.toString() + "RescueLogic",
        init: RescueLogic(),
        builder: (ctrl) => Obx(() => Scaffold(
            appBar: FAppBar(
              title: "Rescue",
            ),
            backgroundColor: Colors.white,
            body: Column(
              children: [
                Container(
                    width: 170,
                    height: 30,
                    decoration: BoxDecoration(
                      color: FColor.colorGrayF2F2F2,
                      borderRadius: BorderRadius.circular(34),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        InkWell(
                          onTap: () {
                            ctrl.setType(RescueType.Mine);
                          },
                          child: Container(
                            width: 80,
                            height: 26,
                            margin: EdgeInsets.only(right: 5),
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              color: ctrl.currentType.value == RescueType.Mine
                                  ? FColor.colorYellowFFB40C
                                  : Colors.transparent,
                              borderRadius: BorderRadius.circular(16),
                            ),
                            child: Text(
                              "${ctrl.mineList.length} Mine",
                              style: FStyle.getHTS(
                                12,
                                color: ctrl.currentType.value == RescueType.Mine
                                    ? Colors.white
                                    : FColor.colorGrayB2B2B2,
                              ),
                            ),
                          ),
                        ),
                        InkWell(
                          onTap: () {
                            ctrl.setType(RescueType.Saved);
                          },
                          child: Container(
                            width: 80,
                            height: 26,
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                                color:
                                    ctrl.currentType.value == RescueType.Saved
                                        ? FColor.colorYellowFFB40C
                                        : Colors.transparent,
                                borderRadius: BorderRadius.circular(16)),
                            child: Text(
                              "${ctrl.saveList.length}  Rescuing ",
                              style: FStyle.getHTS(12,
                                  color:
                                      ctrl.currentType.value == RescueType.Saved
                                          ? Colors.white
                                          : FColor.colorGrayB2B2B2),
                            ),
                          ),
                        ),
                      ],
                    )),
                Expanded(
                    child: MediaQuery.removePadding(
                        context: context,
                        removeTop: true,
                        child: ListView.builder(
                            itemCount: FUtil.lengthOfList(ctrl.petList),
                            itemBuilder: (context, index) {
                              return RemoveItem(
                                ctrl.currentType.value == RescueType.Mine
                                    ? _mineItem(ctrl.petList[index], ctrl)
                                    : _saveItem(ctrl.petList[index], ctrl),
                                index,
                                remove: (v) {
                                  LostPetGpsInfo info = ctrl.petList[v];
                                  ctrl.deletedLostInfo(info.petId);
                                },
                              );
                            })))
              ],
            ))));
  }

  Widget _mineItem(LostPetGpsInfo info, RescueLogic ctrl) {
    return GestureDetector(
      onTap: () {
        FRoute.push(FRoute.catLostMain, arguments: {"petId": info.petId});
      },
      child: Container(
        margin: EdgeInsets.all(20),
        padding: EdgeInsets.all(15),
        height: 100,
        decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
            boxShadow: <BoxShadow>[
              BoxShadow(
                  blurRadius: 10,
                  offset: Offset.zero,
                  color: Colors.black.withOpacity(0.2))
            ]),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.start,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Container(
              margin: EdgeInsets.only(right: 20),
              alignment: Alignment.centerRight,
              height: 70,
              width: 70,
              child: FImage(
                'assets/icons_v2.1/cat_icon.png',
                url: info.avt,
                width: 70,
                height: 70,
                radius: 70,
              ),
            ),
            Expanded(
              child: Text(
                info.name,
                style: FStyle.getHTS(18,
                    fontWeight: FontWeight.bold, color: Colors.black),
              ),
            ),
            Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                GestureDetector(
                  onTap: () {
                    ctrl.changeItemStatus(
                        info.petId, info.is_lost == 1 ? 0 : 1);
                  },
                  child: SizedBox(
                    width: 57,
                    height: 43,
                    child: info.is_lost == 1
                        ? Image.asset(
                            'assets/icons_v2.1/switch_no.png',
                          )
                        : Image.asset(
                            'assets/icons_v2.1/switch_off.png',
                          ),
                  ),

                  // switch_off
                ),
                Text(
                  info.is_lost == 1 ? "Lost" : "Safe",
                  style: FStyle.getHTS(10),
                )
              ],
            )
          ],
        ),
      ),
    );
  }

  Widget _saveItem(LostPetGpsInfo info, RescueLogic ctrl) {
    return GestureDetector(
      onTap: () {
        FRoute.push(FRoute.catLostMain, arguments: {"petId": info.petId});
      },
      child: Container(
          margin: EdgeInsets.all(20),
          padding: EdgeInsets.only(left: 15, top: 15, bottom: 15),
          height: 100,
          decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
              boxShadow: <BoxShadow>[
                BoxShadow(
                    blurRadius: 10,
                    offset: Offset.zero,
                    color: Colors.black.withOpacity(0.2))
              ]),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              FImage(
                'assets/icons_v2.1/cat_icon.png',
                url: info.avt,
                width: 70,
                height: 70,
                radius: 35,
              ),
              SizedBox(
                width: 20,
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    constraints: BoxConstraints(
                      maxWidth: 170,
                    ),
                    child: Text(
                      info.name,
                      overflow: TextOverflow.ellipsis,
                      maxLines: 1,
                      style: FStyle.getHTS(18,
                          color: Colors.black, fontWeight: FontWeight.bold),
                    ),
                  ),
                  SizedBox(
                    height: 5,
                  ),
                  Row(
                    children: [
                      Text("Lost", style: FStyle.getHTS(11)),
                      FSvgImage(
                        'assets/icons_v2.1/colcok.svg',
                        width: 13,
                        height: 12,
                      ),
                      Text(DateTimeUtil.timeShowEnStr(
                              DateTime.fromMicrosecondsSinceEpoch(
                                  int.parse(info.lostTs)*1000)),
                          style: FStyle.getHTS(11)),
                      FSvgImage(
                        'assets/icons_v2.1/location_d.svg',
                        width: 13,
                        height: 12,
                      ),
                      Container(
                        constraints: BoxConstraints(
                          maxWidth: 60,
                        ),
                        child: Text(
                            "${ctrl.getDistance(info.la, info.lo)} away",
                            overflow: TextOverflow.ellipsis,
                            maxLines: 1,
                            style: FStyle.getHTS(11)),
                      )
                    ],
                  ),
                  SizedBox(
                    height: 5,
                  ),
                  Text(
                    "\$ ${FUtil.rewardShow(info.reward)}",
                    style: FStyle.getHTS(18,
                        color: FColor.colorYellowFFB40C,
                        fontWeight: FontWeight.bold),
                  ),
                ],
              ),
              Expanded(
                  child: GestureDetector(
                onTap: () {
                  SimpleConfirmDialog.show(
                      context: context,
                      content: 'Your Saved will disappear from the list',
                      onOK: () {
                        // logic.following(item.petId);
                        ctrl.focusLostInfo(info.petId);
                      },
                      title: 'Unfollow?');
                },
                child: Container(
                  alignment: Alignment.center,
                  color: Colors.white,
                  padding: EdgeInsets.only(right: 10),
                  // height: 50,
                  child: FSvgImage(
                    'assets/icons_v2.1/start.svg',
                    width: 15,
                    height: 15,
                  ),
                ),
              )),
            ],
          )),
    );
  }
}
