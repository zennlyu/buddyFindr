import 'package:followcat/page/Rescue/rescue_logic.dart';
import 'package:flutter/material.dart';
import 'package:followcat/util/f_route.dart';

import '../../base_widget/f_appbar.dart';
import '../../base_widget/f_image.dart';
import '../../base_widget/remove_item.dart';
import '../../base_widget/simple_confirm_dialog.dart';
import '../../common/f_color.dart';
import '../../model/lost_pet_gps_info.dart';
import '../../util/date_time_util.dart';
import '../../util/f_util.dart';

class RescuePage extends StatefulWidget {
  const RescuePage({super.key});

  @override
  State<RescuePage> createState() => _RescuePageState();
}

class _RescuePageState extends State<RescuePage> {
  final RescueLogic logic = RescueLogic();
  @override
  void initState() {
    super.initState();
    logic.start();
  }

  @override
  void dispose() {
    logic.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
        animation: logic,
        builder: (context, _) => AnimatedBuilder(
            animation: logic,
            builder: (context, _) => Scaffold(
                appBar: const FAppBar(
                  title: "Rescue",
                ),
                backgroundColor: FColor.white,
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
                                logic.setType(RescueType.mine);
                              },
                              child: Container(
                                width: 80,
                                height: 26,
                                margin: const EdgeInsets.only(right: 5),
                                alignment: Alignment.center,
                                decoration: BoxDecoration(
                                  color:
                                      logic.currentType.value == RescueType.mine
                                          ? FColor.colorYellowFFB40C
                                          : Colors.transparent,
                                  borderRadius: BorderRadius.circular(16),
                                ),
                                child: Text(
                                  "${logic.mineList.value.length} Mine",
                                  style: FStyle.getHTS(
                                    12,
                                    color: logic.currentType.value ==
                                            RescueType.mine
                                        ? FColor.white
                                        : FColor.colorGrayB2B2B2,
                                  ),
                                ),
                              ),
                            ),
                            InkWell(
                              onTap: () {
                                logic.setType(RescueType.saved);
                              },
                              child: Container(
                                width: 80,
                                height: 26,
                                alignment: Alignment.center,
                                decoration: BoxDecoration(
                                    color: logic.currentType.value ==
                                            RescueType.saved
                                        ? FColor.colorYellowFFB40C
                                        : Colors.transparent,
                                    borderRadius: BorderRadius.circular(16)),
                                child: Text(
                                  "${logic.saveList.value.length}  Rescuing ",
                                  style: FStyle.getHTS(12,
                                      color: logic.currentType.value ==
                                              RescueType.saved
                                          ? FColor.white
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
                                itemCount: FUtil.lengthOfList(logic.petList),
                                itemBuilder: (context, index) {
                                  return RemoveItem(
                                    logic.currentType.value == RescueType.mine
                                        ? _mineItem(logic.petList[index], logic)
                                        : _saveItem(
                                            logic.petList[index], logic),
                                    index,
                                    remove: (v) {
                                      LostPetGpsInfo info = logic.petList[v];
                                      logic.deletedLostInfo(info.petId);
                                    },
                                  );
                                })))
                  ],
                ))));
  }

  Widget _mineItem(LostPetGpsInfo info, RescueLogic logic) {
    return GestureDetector(
      onTap: () {
        FRoute.push(FRoute.catLostMain, arguments: {"petId": info.petId});
      },
      child: Container(
        margin: const EdgeInsets.all(20),
        padding: const EdgeInsets.all(15),
        height: 100,
        decoration: BoxDecoration(
            color: FColor.white,
            borderRadius: BorderRadius.circular(20),
            boxShadow: <BoxShadow>[
              BoxShadow(
                  blurRadius: 10,
                  offset: Offset.zero,
                  color: FColor.black.withValues(alpha: 0.2))
            ]),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.start,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Container(
              margin: const EdgeInsets.only(right: 20),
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
                info.name!,
                style: FStyle.getHTS(18,
                    fontWeight: FontWeight.bold, color: FColor.black),
              ),
            ),
            Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                GestureDetector(
                  onTap: () {
                    logic.changeItemStatus(
                        info.petId!, info.isLost == 1 ? 0 : 1);
                  },
                  child: SizedBox(
                    width: 57,
                    height: 43,
                    child: info.isLost == 1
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
                  info.isLost == 1 ? "Lost" : "Safe",
                  style: FStyle.getHTS(10),
                )
              ],
            )
          ],
        ),
      ),
    );
  }

  Widget _saveItem(LostPetGpsInfo info, RescueLogic logic) {
    return GestureDetector(
      onTap: () {
        FRoute.push(FRoute.catLostMain, arguments: {"petId": info.petId});
      },
      child: Container(
          margin: const EdgeInsets.all(20),
          padding: const EdgeInsets.only(left: 15, top: 15, bottom: 15),
          height: 100,
          decoration: BoxDecoration(
              color: FColor.white,
              borderRadius: BorderRadius.circular(20),
              boxShadow: <BoxShadow>[
                BoxShadow(
                    blurRadius: 10,
                    offset: Offset.zero,
                    color: FColor.black.withValues(alpha: 0.2))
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
              const SizedBox(
                width: 20,
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    constraints: const BoxConstraints(
                      maxWidth: 170,
                    ),
                    child: Text(
                      info.name!,
                      overflow: TextOverflow.ellipsis,
                      maxLines: 1,
                      style: FStyle.getHTS(18,
                          color: FColor.black, fontWeight: FontWeight.bold),
                    ),
                  ),
                  const SizedBox(
                    height: 5,
                  ),
                  Row(
                    children: [
                      Text("Lost", style: FStyle.getHTS(11)),
                      const FSvgImage(
                        'assets/icons_v2.1/colcok.svg',
                        width: 13,
                        height: 12,
                      ),
                      Text(
                          DateTimeUtil.timeShowEnStr(
                              DateTime.fromMicrosecondsSinceEpoch(
                                  int.parse(info.lostTs!) * 1000)),
                          style: FStyle.getHTS(11)),
                      const FSvgImage(
                        'assets/icons_v2.1/location_d.svg',
                        width: 13,
                        height: 12,
                      ),
                      Container(
                        constraints: const BoxConstraints(
                          maxWidth: 60,
                        ),
                        child: Text(
                            "${logic.getDistance(info.la!, info.lo!)} away",
                            overflow: TextOverflow.ellipsis,
                            maxLines: 1,
                            style: FStyle.getHTS(11)),
                      )
                    ],
                  ),
                  const SizedBox(
                    height: 5,
                  ),
                  Text(
                    "\$ ${FUtil.rewardShow(info.reward!)}",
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
                        logic.focusLostInfo(info.petId!);
                      },
                      title: 'Unfollow?');
                },
                child: Container(
                  alignment: Alignment.center,
                  color: FColor.white,
                  padding: const EdgeInsets.only(right: 10),
                  // height: 50,
                  child: const FSvgImage(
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
