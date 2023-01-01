import 'package:followcat/base_widget/f_appbar.dart';
import 'package:followcat/base_widget/f_image.dart';
import 'package:followcat/common/f_color.dart';
import 'package:followcat/data/user_data.dart';
import 'package:followcat/model/pet_info.dart';
import 'package:followcat/util/f_route.dart';
import 'package:followcat/util/f_util.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'other_all_cat_info_logic.dart';

class OtherAllCatInfoPage extends StatelessWidget {
  final logic = Get.put(OtherAllCatInfoLogic());

  @override
  Widget build(BuildContext context) {
    return GetBuilder<OtherAllCatInfoLogic>(
        init: OtherAllCatInfoLogic(),
        builder: (ctrl) => Scaffold(
              backgroundColor: Colors.white,
              appBar: FAppBar(title: 'Cat Information'.tr),
              body: Column(
                children: [
                  Container(
                    height: 41.w,
                    margin: EdgeInsets.only(bottom: 63.w),
                    alignment: Alignment.center,
                  ),
                  Padding(
                      padding: EdgeInsets.symmetric(horizontal: 50.w),
                      child: Wrap(
                        spacing: 30.w,
                        runSpacing: 55.w,
                        children: [
                          ...List.generate(
                              FUtil.lengthOfList(ctrl.petInfoList),
                              (index) =>
                                  _item(ctrl.petInfoList[index], context, ctrl))

                        ],
                      ))
                ],
              ),
            ));
  }

  _item(PetInfo item, BuildContext context, OtherAllCatInfoLogic ctrl) {
    return GestureDetector(
      onTap: () {
        FRoute.offAndToNamed(FRoute.otherCatDetail,
            arguments: {'petId': item.petId, 'userId': ctrl.userId.value});
      },
      behavior: HitTestBehavior.opaque,
      child: FImage(
        'assets/icons/cat.png',
        width: 90.w,
        height: 90.w,
        radius: 100,
        url: item.avt,
      ),
    );
  }
}
