import 'package:followcat/base_widget/button_widget.dart';
import 'package:followcat/common/f_color.dart';
import 'package:followcat/page/cat_info/cat_info_logic.dart';
import 'package:followcat/page/cat_register/cat_register_logic.dart';
import 'package:followcat/util/f_route.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:followcat/common/language.dart';

class CatRegisterPage extends StatefulWidget {
  const CatRegisterPage({super.key});

  @override
  State<CatRegisterPage> createState() => _CatRegisterPage();
}

class _CatRegisterPage extends State<CatRegisterPage> {
  final CatRegisterLogic logic = CatRegisterLogic();

  TapGestureRecognizer recognizerSkip = TapGestureRecognizer();

  @override
  void initState() {
    logic.start();
    recognizerSkip.onTap = () {
      context.push(FRoute.home);
    };
    super.initState();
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
              body: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Expanded(child: SizedBox()),
                  Container(
                    margin: const EdgeInsets.only(left: 33),
                    child: Text('Hello !\nPlease register your \nfirst pet',
                        style: FStyle.getBTS(36), textAlign: TextAlign.left),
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
                    height: 60,
                  )
                  // Container(
                  //     alignment: Alignment.centerLeft,
                  //     margin: EdgeInsets.only(left: 20),
                  //     padding: EdgeInsets.only(
                  //       top: 10.w,
                  //       bottom: 45.w,
                  //     ),
                  //     child: RichText(
                  //       text: TextSpan(children: [
                  //         TextSpan(
                  //             text: 'Don’t have a? cat '.tr,
                  //             style: TextStyle(
                  //                 fontSize: 12.sp, color: FColor.textHint)),
                  //         TextSpan(
                  //             text: 'Skip.'.tr,
                  //             style: TextStyle(
                  //                 fontSize: 12.sp,
                  //                 color: FColor.colorBlue4D5DFA,
                  //                 decoration: TextDecoration.underline),
                  //             recognizer: recognizerSkip),
                  //       ]),
                  //     ))
                ],
              ),
            ));
  }
}
