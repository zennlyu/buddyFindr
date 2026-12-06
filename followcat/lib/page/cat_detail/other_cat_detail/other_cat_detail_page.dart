import 'package:followcat/common/pet_labels.dart';
import 'package:followcat/base_widget/border_widget.dart';
import 'package:followcat/base_widget/bubble/bubble.dart';
import 'package:followcat/page/chat/chat_bottom_sheet.dart';
import 'package:followcat/base_widget/f_appbar.dart';
import 'package:followcat/base_widget/f_image.dart';
import 'package:followcat/common/f_color.dart';
import 'package:followcat/util/f_route.dart';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:followcat/compat/getx_shim.dart';

import 'other_cat_detail_logic.dart';
import 'package:followcat/data/session_store.dart';

//他人的猫，不可以编辑
class OtherCatDetailPage extends StatefulWidget {
  const OtherCatDetailPage({super.key});

  @override
  State<OtherCatDetailPage> createState() => _OtherCatDetailPageState();
}

class _OtherCatDetailPageState extends State<OtherCatDetailPage> {
  final logic = Get.put(OtherCatDetailLogic());

  @override
  void initState() {
    super.initState();
    logic.initData();
  }

  @override
  Widget build(BuildContext context) {
    return GetBuilder<OtherCatDetailLogic>(
        init: OtherCatDetailLogic(),
        builder: (ctrl) => Scaffold(
              backgroundColor: FColor.white,
              appBar: FAppBar(title: ctrl.petInfo.value.name ?? '', actions: [
                IconButton(
                    onPressed: () {
                      ctrl.follow();
                    },
                    icon: ctrl.isFollow.value
                        ? const FSvgImage('assets/icons/favorite.svg')
                        : const FSvgImage('assets/icons/favorite_border.svg'))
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
                            child: Bubble(ctrl.petInfo.value.status ?? '',
                                fBubbleType: FBubbleType.bottom)),
                        FImage('',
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
                            padding: const EdgeInsets.only(top: 10, bottom: 30),
                            alignment: Alignment.center,
                            child: Text(ctrl.userId.value,
                                style: FStyle.getHTS(12.sp,
                                    decoration: TextDecoration.underline)),
                          ),
                        ),
                        _inputItem('Gender'.tr,
                            PetLabels.gender(ctrl.petInfo.value), context),
                        _inputItem('Birthday'.tr, ctrl.petInfo.value.birthday!,
                            context),
                        _inputItem(
                            'Breeds'.tr, ctrl.petInfo.value.breed!, context),
                        _inputItem(
                            'Weight'.tr,
                            '${ctrl.petInfo.value.weight} ${SessionStore().confInfo.weightCompany}',
                            context),
                        SizedBox(height: 44.w),
                        IconButton(
                            onPressed: () {
                              ChatBottomSheet.show(
                                  context,
                                  ctrl.friendPetId.value,
                                  ctrl.userId.value,
                                  ctrl.petInfo.value.avt!,
                                  ctrl.petInfo.value.name!,
                                  updateFollow: ctrl.updateFollow);
                            },
                            icon: const Icon(Icons.message_sharp))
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
              padding: const EdgeInsets.only(left: 13),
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
              child: Text(value, style: FStyle.getBTS(16.sp)),
            ))
          ],
        ));
  }
}
