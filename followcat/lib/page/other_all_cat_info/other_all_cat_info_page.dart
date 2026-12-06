import 'package:followcat/base_widget/f_appbar.dart';
import 'package:followcat/base_widget/f_image.dart';
import 'package:followcat/model/pet_info.dart';
import 'package:followcat/util/f_route.dart';
import 'package:followcat/util/f_util.dart';
import 'package:flutter/material.dart';
import 'package:followcat/common/language.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'other_all_cat_info_logic.dart';
import 'package:followcat/common/f_color.dart';

class OtherAllCatInfoPage extends StatefulWidget {
  const OtherAllCatInfoPage({super.key});

  @override
  State<OtherAllCatInfoPage> createState() => _OtherAllCatInfoPageState();
}

class _OtherAllCatInfoPageState extends State<OtherAllCatInfoPage> {
  final OtherAllCatInfoLogic logic = OtherAllCatInfoLogic();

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
        builder: (context, _) => Scaffold(
              backgroundColor: FColor.white,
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
                              FUtil.lengthOfList(logic.petInfoList.value),
                              (index) => _item(logic.petInfoList.value[index],
                                  context, logic))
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
            arguments: {'petId': item.petId, 'userId': logic.userId.value});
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
