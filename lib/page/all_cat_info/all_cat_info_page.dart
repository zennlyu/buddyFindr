import 'package:followcat/base_widget/f_appbar.dart';
import 'package:followcat/base_widget/f_image.dart';
import 'package:followcat/base_widget/simple_confirm_dialog.dart';
import 'package:followcat/common/f_color.dart';
import 'package:followcat/data/user_data.dart';
import 'package:followcat/page/cat_info/cat_info_logic.dart';
import 'package:followcat/util/f_route.dart';
import 'package:followcat/util/f_util.dart';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'all_cat_info_logic.dart';

class AllCatInfoPage extends StatelessWidget {
  final logic = Get.put(AllCatInfoLogic());

  @override
  Widget build(BuildContext context) {
    return GetBuilder<AllCatInfoLogic>(
        init: AllCatInfoLogic(),
        builder: (ctrl) => Scaffold(
              backgroundColor: Colors.white,
              appBar: FAppBar(title: 'Cat information'.tr),
              body: Column(
                children: [
                  Container(
                    height: 41.w,
                    margin: EdgeInsets.only(bottom: 63.w),
                    alignment: Alignment.center,
                    child: Text('Select a Pet to Edit'.tr,
                        style: FStyle.getHTS(14.sp, color: FColor.color6)),

                  ),
                  Padding(
                      padding: EdgeInsets.symmetric(horizontal: 50.w),
                      child: Wrap(
                        spacing: 30.w,
                        runSpacing: 55.w,
                        children: [
                          ...List.generate(
                              UserData.catNum, (index) => _item(index, context))

                        ],
                      ))
                ],
              ),
            ));
  }

  _item(int index, context) {
    if (FUtil.lengthOfList(UserData().petInfoList) > index)
      return GestureDetector(
        onTap: () {
          FRoute.push(FRoute.catDetail,
              arguments: UserData().petInfoList[index].petId);

        },
        behavior: HitTestBehavior.opaque,
        child: FImage(
          'assets/icons/cat.png',
          width: 90.w,
          height: 90.w,
          radius: 100,
          url: UserData().petInfoList[index].avt,
        ),
      );
    return GestureDetector(
      onTap: () {
        SimpleConfirmDialog.show(
            context: context,
            content: '',
            title: 'Add a pet'.tr,
            cancelButtonString: 'Cat'.tr,
            okButtonString: 'Dog'.tr,
            onOK: () {
              FRoute.push(FRoute.catInfo,
                  arguments: {'form': FRoute.home, 'petType': PetType.dog});
            },
            onCancel: () {
              FRoute.push(FRoute.catInfo,
                  arguments: {'form': FRoute.home, 'petType': PetType.cat});
            });

      },
      behavior: HitTestBehavior.opaque,
      child: Container(
        width: 90.w,
        height: 90.w,
        margin: EdgeInsets.only(bottom: 39.w),
        decoration: BoxDecoration(
            color: FColor.borderBg, borderRadius: BorderRadius.circular(100)),
        alignment: Alignment.center,
        child: Icon(
          Icons.add,
          size: 60,
          color: Colors.white,
        ),

      ),
    );
  }
}
