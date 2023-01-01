import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:followcat/base_widget/f_appbar.dart';
import 'package:followcat/base_widget/f_image.dart';
import 'package:followcat/common/f_color.dart';
import 'package:followcat/page/pet_profile_picker/pet_profile_picker_logic.dart';
import 'package:get/get.dart';
import 'package:get/get_core/src/get_main.dart';
import 'package:get/get_state_manager/src/rx_flutter/rx_obx_widget.dart';
import 'package:get/get_state_manager/src/simple/get_state.dart';

import '../../base_widget/button_widget.dart';

class PetProfilePickerPage extends StatefulWidget {
  Function function;

  @override
  State<PetProfilePickerPage> createState() => _PetProfilePickerPageState();
}

class _PetProfilePickerPageState extends State<PetProfilePickerPage> {
  @override
  void dispose() {
    Get.delete<PetProfilePickerLogic>();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GetBuilder<PetProfilePickerLogic>(
        init: PetProfilePickerLogic(),
        builder: (ctrl) => Obx(() => Scaffold(
            appBar: FAppBar(title: "Pick a profile"),
            backgroundColor: Colors.white,
            body: Column(
              children: [
                SizedBox(
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        SizedBox(),
                        SizedBox(
                          width: 120,
                          height: 40,
                          child: ButtonWidget(
                            margin: EdgeInsets.only(right: 30),
                            color: FColor.colorBlue6C8AF4,
                            radius: 20,
                            style: FStyle.getHTS(12, color: Colors.white),
                            title: 'Pick',
                            onTap: () {
                              Navigator.of(context).pop(ctrl.imagesUrl.value);
                            },
                          ),
                        )
                      ],
                    ),
                    height: 40),
                Center(
                  child: FImage(
                    'assets/icons_v2.1/maomao.png',
                    url: ctrl.imagesUrl.value,
                    radius: 0,
                    width: 160,
                    height: 160,
                  ),
                ),
                SizedBox(height: 40),
                Container(
                    padding: EdgeInsets.only(top: 10),
                    decoration: BoxDecoration(
                        color: Colors.black,
                        borderRadius: BorderRadius.only(
                            topRight: Radius.circular(20),
                            topLeft: Radius.circular(20))),
                    child: Column(
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            Text(
                              "Head shape",
                              style: FStyle.getHTS(12, color: Colors.white),
                            ),
                            GestureDetector(
                              onTap: () {
                                ctrl.getPetAvatars(1);
                              },
                              child: Container(
                                width: 50,
                                height: 50,
                                child: FSvgImage(
                                  ctrl.imgArray[0],
                                  color: ctrl.iconIndex == 1
                                      ? Color(0xff6C7EF4)
                                      : Color(0xff808080),
                                ),
                              ),
                            ),
                            GestureDetector(
                              onTap: () {
                                ctrl.getPetAvatars(2);
                              },
                              child: Container(
                                width: 50,
                                height: 50,
                                child: FSvgImage(
                                  ctrl.imgArray[1],
                                  color: ctrl.iconIndex == 2
                                      ? Color(0xff6C7EF4)
                                      : Color(0xff808080),
                                ),
                              ),
                            ),
                            GestureDetector(
                              onTap: () {
                                ctrl.getPetAvatars(3);
                              },
                              child: Container(
                                width: 50,
                                height: 50,
                                child: FSvgImage(
                                  ctrl.imgArray[2],
                                  color: ctrl.iconIndex == 3
                                      ? Color(0xff6C7EF4)
                                      : Color(0xff808080),
                                ),
                              ),
                            ),
                            GestureDetector(
                              onTap: () {
                                ctrl.getPetAvatars(4);
                              },
                              child: Container(
                                width: 50,
                                height: 50,
                                child: FSvgImage(
                                  ctrl.imgArray[3],
                                  color: ctrl.iconIndex == 4
                                      ? Color(0xff6C7EF4)
                                      : Color(0xff808080),
                                ),
                              ),
                            ),
                            GestureDetector(
                              onTap: () {
                                ctrl.getPetAvatars(5);
                              },
                              child: Container(
                                width: 50,
                                height: 50,
                                child: FSvgImage(
                                  ctrl.imgArray[4],
                                  color: ctrl.iconIndex == 5
                                      ? Color(0xff6C7EF4)
                                      : Color(0xff808080),
                                ),
                              ),
                            ),
                          ],
                        ),
                        Container(
                          color: Color(0xff888991),
                          margin: EdgeInsets.only(left: 20, right: 20, top: 10),
                          height: 1,
                        )
                      ],
                    )),
                Expanded(
                    child: Container(
                  color: Colors.black,
                  padding: EdgeInsets.only(left: 30, right: 30, top: 20),
                  child: GridView.builder(
                      padding: EdgeInsets.zero,
                      shrinkWrap: true,
                      itemCount: ctrl.images.length,
                      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: ctrl.images.length == 18 ? 3 : 4,
                          mainAxisSpacing: 15,
                          crossAxisSpacing: 15),
                      itemBuilder: (context, index) {
                        return GestureDetector(
                          onTap: () {
                            ctrl.imagesUrl.value = ctrl.images[index];
                          },
                          child: FImage(
                            "",
                            url: ctrl.images[index],
                          ),
                        );
                      }),
                ))
              ],
            ))));
  }
}
