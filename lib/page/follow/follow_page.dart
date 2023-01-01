import 'package:followcat/base_widget/f_appbar.dart';
import 'package:followcat/base_widget/f_image.dart';
import 'package:followcat/base_widget/remove_item.dart';
import 'package:followcat/base_widget/simple_confirm_dialog.dart';
import 'package:followcat/common/f_color.dart';
import 'package:followcat/data/user_data.dart';
import 'package:followcat/model/user_pet.dart';
import 'package:followcat/util/f_route.dart';
import 'package:followcat/util/f_util.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import 'follow_logic.dart';

class FollowPage extends StatefulWidget {
  @override
  _FollowPage createState() => new _FollowPage();
}

class _FollowPage extends State<FollowPage> {
  final logic = Get.put(FollowLogic());

  @override
  void initState() {
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return GetBuilder<FollowLogic>(
      init: FollowLogic(),
      builder: (ctrl) => Obx(() => Scaffold(
            appBar: FAppBar(
              title: 'Inbox'.tr,
              actions: [
                FImage('',
                    width: 36.w,
                    height: 36.w,
                    url: UserData().defaultPetInfo.avt,
                    radius: 100),
                SizedBox(width: 17.w)
              ],
            ),
            body: Container(
              margin: EdgeInsets.only(left: 20, right: 18),
              child: Column(
                children: [
                  _type(ctrl),
                  Container(
                    height: 0.2.w,
                    width: Get.width,
                    color: FColor.textHint,
                  ),
                  Expanded(
                      child: MediaQuery.removePadding(
                          context: context,
                          removeTop: true,
                          child: ListView.builder(
                              itemCount: FUtil.lengthOfList(ctrl.petList),
                              itemBuilder: (context, index) =>
                                  _item(ctrl.petList[index], ctrl))))
                ],
              ),
            ),
          )),

    );
  }

  _item(UserPet item, FollowLogic ctrl) {
    return Container(
      decoration: BoxDecoration(
          border: Border(
        bottom: BorderSide(width: 0.2, color: FColor.textHint),
      )),
      height: 60,
      alignment: Alignment.centerLeft,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        mainAxisSize: MainAxisSize.min,
        children: [
          GestureDetector(
            onTap: () {
              FRoute.push(FRoute.otherCatDetail,
                  arguments: {'petId': item.petId, 'userId': item.userid});
            },
            behavior: HitTestBehavior.opaque,
            child: Container(
              padding: EdgeInsets.only(right: 32.w, left: 23),
              alignment: Alignment.centerRight,
              child: FImage('',
                  width: 36.w, height: 36.w, radius: 100, url: item.avt),
            ),
          ),
          Expanded(
              child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(item.name ?? '', style: FStyle.getBTS(16.sp)),
              Text(item.userName ?? '', style: FStyle.getPTS(12.sp)),
            ],
          )),
          if (ctrl.currentType.value == FollowType.following)
            GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () {
                SimpleConfirmDialog.show(
                    context: context,
                    content: 'Your friend will disappear from the list',
                    onOK: () {
                      logic.following(item.petId);
                    },
                    title: 'Unfollow?');
              },
              child: Container(
                margin: EdgeInsets.only(right: 15.w),
                decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(4.w),
                    border: Border.all(color: FColor.color9, width: 1.w)),
                width: 97.w,
                height: 24.w,
                alignment: Alignment.center,
                child: Text('Following'.tr),
              ),
            )

        ],
      ),
    );
  }

  _type(FollowLogic ctrl) {
    return Obx(() => Container(
          height: 45.w,
          child: Row(
            children: [
              /* Expanded(child: GestureDetector(

            onTap: ()=>ctrl.setType(FollowType.recommended),
            behavior: HitTestBehavior.opaque,
            child: Container(
              alignment: Alignment.center,
              child: Text('Recommended'.tr,style: ctrl.currentType.value == FollowType.recommended ? FStyle.getBTS(14.sp) : FStyle.getHTS(14.sp)),
            ),
          )),*/
              Expanded(
                  child: GestureDetector(
                onTap: () => ctrl.setType(FollowType.follower),
                behavior: HitTestBehavior.opaque,
                child: Container(
                  alignment: Alignment.center,
                  child: Text('Follower'.tr,
                      style: ctrl.currentType.value == FollowType.follower
                          ? FStyle.getBTS(14.sp)
                          : FStyle.getHTS(14.sp)),
                ),
              )),
              Expanded(
                  child: GestureDetector(
                onTap: () => ctrl.setType(FollowType.following),
                behavior: HitTestBehavior.opaque,
                child: Container(
                  alignment: Alignment.center,
                  child: Text('Following'.tr,
                      style: ctrl.currentType.value == FollowType.following
                          ? FStyle.getBTS(14.sp)
                          : FStyle.getHTS(14.sp)),
                ),
              )),
            ],
          ),
        ));
  }

}
