import 'package:followcat/base_widget/button_widget.dart';
import 'package:followcat/base_widget/f_appbar.dart';
import 'package:followcat/common/f_color.dart';
import 'package:followcat/page/cat_info/cat_info_logic.dart';
import 'package:followcat/page/cat_register/cat_register_logic.dart';
import 'package:followcat/util/f_route.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:followcat/common/language.dart';

class UserCatRegisterPage extends StatefulWidget {
  const UserCatRegisterPage({super.key});

  @override
  State<UserCatRegisterPage> createState() => _UserCatRegisterPage();
}

class _UserCatRegisterPage extends State<UserCatRegisterPage> {
  final CatRegisterLogic logic = CatRegisterLogic();
  TapGestureRecognizer recognizerSkip = TapGestureRecognizer();

  @override
  void initState() {
    logic.start();
    recognizerSkip.onTap = () {
      FRoute.push(FRoute.home);
    };
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
        animation: logic,
        builder: (context, _) => Scaffold(
              appBar: const FAppBar(title: "Add Pet"),
              body: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 25),
                  const Expanded(child: SizedBox()),
                  Center(
                    // margin: EdgeInsets.only(left: 33),
                    child: Text('I want to add a',
                        style: FStyle.getBTS(36), textAlign: TextAlign.center),
                  ),
                  const SizedBox(
                    height: 50,
                  ),
                  GestureDetector(
                      onTap: () {
                        logic.changPetType();
                      },
                      child: Center(
                          child: ValueListenableBuilder<bool>(
                        valueListenable: logic.petCatType,
                        builder: (context, petCatType, _) => Text(
                          'Cat'.tr,
                          style: FStyle.getBTS(96.sp,
                              color: logic.petCatType.value
                                  ? FColor.textClick
                                  : FColor.colorGrayEBECFA),
                        ),
                      ))),
                  Center(
                    child: Container(
                      margin: const EdgeInsets.only(top: 20, bottom: 20),
                      width: 106.sp,
                      height: 1,
                      color: FColor.colorGrayB2B2B2,
                    ),
                  ),
                  GestureDetector(
                      onTap: () {
                        logic.changPetType();
                      },
                      child: Center(
                          child: ValueListenableBuilder<bool>(
                        valueListenable: logic.petCatType,
                        builder: (context, petCatType, _) => Text(
                          'Dog'.tr,
                          style: FStyle.getBTS(96.sp,
                              color: logic.petCatType.value
                                  ? FColor.colorGrayEBECFA
                                  : FColor.textClick),
                        ),
                      ))),
                  const Expanded(child: SizedBox()),
                  ButtonWidget(
                    height: 40.w,
                    radius: 31.w,
                    color: FColor.colorBlue6C8AF4,
                    title: 'Next'.tr,
                    margin: EdgeInsets.symmetric(horizontal: 20.w),
                    onTap: () {
                      FRoute.offAndToNamed(FRoute.catInfo, arguments: {
                        'petType':
                            logic.petCatType.value ? PetType.cat : PetType.dog
                      });
                    },
                  ),
                  const SizedBox(
                    height: 50,
                  ),
                ],
              ),
            ));
  }
}
