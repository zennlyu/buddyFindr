import 'package:followcat/base_widget/border_widget.dart';
import 'package:followcat/base_widget/bubble/bubble.dart';
import 'package:followcat/base_widget/chat_bottom_sheet.dart';
import 'package:followcat/base_widget/f_appbar.dart';
import 'package:followcat/base_widget/f_image.dart';
import 'package:followcat/base_widget/f_tips.dart';
import 'package:followcat/common/f_color.dart';
import 'package:followcat/data/user_data.dart';
import 'package:followcat/util/f_route.dart';
import 'package:followcat/util/f_util.dart';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import 'other_cat_detail_logic.dart';

//他人的猫，不可以编辑
class OtherCatDetailPage extends StatelessWidget {
  final logic = Get.put(OtherCatDetailLogic());
  bool isFirst = true;

  @override
  Widget build(BuildContext context) {
    if (isFirst) {

      isFirst = false;
      logic.initData();
    }
    return GetBuilder<OtherCatDetailLogic>(
        init: OtherCatDetailLogic(),
        builder: (ctrl) => Scaffold(
              backgroundColor: Colors.white,
              appBar: FAppBar(title: ctrl.petInfo.value.name ?? '', actions: [
                IconButton(
                    onPressed: () {
                      ctrl.follow();
                    },
                    icon: ctrl.isFollow.value
                        ? FSvgImage('assets/icons/favorite.svg')
                        : FSvgImage('assets/icons/favorite_border.svg'))
              ]),

              body: SingleChildScrollView(
                child: Obx(() => Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        SizedBox(height: 84.w),
                        Container(
                            margin: EdgeInsets.only(
                                left:
                                    MediaQuery.of(context).size.width / 2 - 65),
                            child: Bubble(ctrl.petInfo.value.status,
                                fBubbleType: FBubbleType.bottom)),
                        FImage(null,
                            width: 90.w,
                            height: 90.w,
                            url: ctrl.petInfo.value.avt,
                            radius: 100),
                        GestureDetector(
                          onTap: () {
                            FRoute.offAndToNamed(FRoute.otherAllCatInfo,
                                arguments: ctrl.userId.value);
                          },
                          child: Container(
                            padding: EdgeInsets.only(top: 10, bottom: 30),
                            alignment: Alignment.center,
                            child: Text(ctrl.userId.value ?? '',
                                style: FStyle.getHTS(12.sp,
                                    decoration: TextDecoration.underline)),
                          ),
                        ),
                        _inputItem('Gender'.tr, ctrl.petInfo.value.genderString,
                            context),
                        _inputItem('Birthday'.tr, ctrl.petInfo.value.birthday,
                            context),
                        _inputItem(
                            'Breeds'.tr, ctrl.petInfo.value.breed, context),
                        _inputItem(
                            'Weight'.tr,
                            '${ctrl.petInfo.value.weight} ${UserData().confInfo.weightCompany}',
                            context),

                        SizedBox(height: 44.w),
                        IconButton(
                            onPressed: () {
                              ChatBottomSheet.show(
                                  context,
                                  ctrl.friendPetId.value,
                                  ctrl.userId.value,
                                  ctrl.petInfo.value.avt,
                                  ctrl.petInfo.value.name,
                                  updateFollow: ctrl.updateFollow);
                            },

                            icon: Icon(Icons.message_sharp))
                      ],
                    )),
              ),
            ));
  }

  _inputItem(String title, String value, BuildContext context) {

    return BorderWidget(
        margin: EdgeInsets.only(bottom: 18.w, left: 36.w, right: 36.w),
        child: Row(
          children: [
            Container(
              alignment: Alignment.centerLeft,
              padding: EdgeInsets.only(left: 13),
              width: 85.w,
              child: Text(title,
                  style: TextStyle(fontSize: 16.sp, color: FColor.textHint)),
            ),
            Container(
                width: 1,
                color: FColor.textHint,
                margin: EdgeInsets.only(right: 24.w, top: 10.w, bottom: 10.w)),
            Expanded(
                child: Container(
              alignment: Alignment.center,
              child: Text('${value ?? ''}', style: FStyle.getBTS(16.sp)),

            ))
          ],
        ));
  }
}
