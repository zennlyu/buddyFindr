import 'package:cached_network_image/cached_network_image.dart';
import 'package:extended_image/extended_image.dart';
import 'package:followcat/base_widget/border_widget.dart';
import 'package:followcat/base_widget/button_widget.dart';
import 'package:followcat/base_widget/f_appbar.dart';
import 'package:followcat/base_widget/f_image.dart';
import 'package:followcat/base_widget/f_pickers.dart';
import 'package:followcat/base_widget/take_picture_bottom_sheet.dart';
import 'package:followcat/common/f_color.dart';
import 'package:followcat/data/user_data.dart';
import 'package:followcat/network/service/f_service.dart';
import 'package:followcat/util/f_route.dart';
import 'package:followcat/util/f_util.dart';
import 'package:followcat/util/number_textInput_formatter_utils.dart';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:image_picker/image_picker.dart';

import 'cat_info_logic.dart';

class CatInfoPage extends StatelessWidget {
  final logic = Get.put(CatInfoLogic());

  @override
  Widget build(BuildContext context) {
    return GetBuilder<CatInfoLogic>(
        init: CatInfoLogic(),
        builder: (ctrl) => Scaffold(
              body: SingleChildScrollView(
                child: Obx(() => Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        NavBackItem(),
                        SizedBox(height: 25.h),
                        Container(
                          margin: EdgeInsets.only(left: 33.w),
                          child: Text(
                              ctrl.petType == PetType.cat
                                  ? 'Cat Info'
                                  : 'Dog Info',
                              style: FStyle.getBTS(36,
                                  fontWeight: FontWeight.w900),
                              textAlign: TextAlign.left),
                        ),
                        Row(children: [
                          Container(
                            alignment: Alignment.centerLeft,
                            padding: EdgeInsets.only(left: 34.w),
                            margin: EdgeInsets.only(bottom: 18.w),
                            width: 100.w,
                            height: 40,
                            child: Text("Profile".tr,
                                style: FStyle.getHTS(14,
                                    fontWeight: FontWeight.w600,
                                    color: FColor.colorGrayB2B2B2)),
                          ),
                          SizedBox(
                              width: MediaQuery.of(context).size.width - 100.w,
                              child: Center(
                                child: GestureDetector(
                                    behavior: HitTestBehavior.opaque,
                                    onTap: () async {
                                      FRoute.push(FRoute.petProfilePickerPage,
                                          arguments: {
                                            "family":
                                                ctrl.petType == PetType.cat
                                                    ? 1
                                                    : 2
                                          }, result: (v) {
                                        if (v != null) {
                                          ctrl.inputEvent(InfoType.url, v);
                                        }
                                      });
                                    },
                                    child: Stack(
                                      children: [
                                        ClipRRect(
                                          borderRadius:
                                              BorderRadius.circular(200),
                                          child: Container(
                                              width: 100,
                                              height: 100,
                                              // margin: EdgeInsets.only(top: 39.w, bottom: 20),
                                              color: FColor.borderBg,
                                              alignment: Alignment.center,
                                              child: ctrl.url.value.isEmpty
                                                  ? SizedBox(
                                                      width: 100,
                                                      height: 100,
                                                    )
                                                  : FImage(
                                                      "",
                                                      url: logic.url.value,
                                                      width: 100,
                                                      height: 100,
                                                      fit: BoxFit.fitWidth,
                                                    )),
                                        ),
                                        Positioned(
                                            right: 5,
                                            bottom: 0,
                                            child: Image.asset(
                                              "assets/icons_v2.1/cat_info_edit.png",
                                              width: 24,
                                              fit: BoxFit.fitWidth,
                                            ))
                                      ],
                                    )),
                              ))
                        ]),
                        SizedBox(height: 20),
                        _inputItem(InfoType.name, ctrl, context),
                        _inputItem(InfoType.gender, ctrl, context),
                        _inputItem(InfoType.breeds, ctrl, context),
                        _inputItem(InfoType.birthday, ctrl, context),
                        _inputItem(InfoType.weight, ctrl, context),
                        SizedBox(height: 44.w),
                        ButtonWidget(
                          title: 'Continue'.tr,
                          color: FColor.colorBlue6C8AF4,
                          radius: 30,
                          onTap: () {
                            FocusScope.of(context).requestFocus(FocusNode());
                            ctrl.next();
                          },
                        )
                      ],
                    )),
              ),
            ));
  }

  _inputItem(InfoType type, CatInfoLogic ctrl, BuildContext context) {
    String title, value;
    switch (type) {
      case InfoType.name:
        value = ctrl.name.value;
        title = 'Name'.tr;
        title = 'Name'.tr;
        break;
      case InfoType.birthday:
        value = ctrl.birthday.value;
        title = 'Birthday'.tr;
        break;
      case InfoType.gender:
        title = 'Gender'.tr;
        break;
      case InfoType.breeds:
        value = ctrl.breeds.value;
        title = 'Breeds'.tr;
        break;
      case InfoType.weight:
        value = ctrl.weight.value.length > 0
            ? (ctrl.weight.value + ' ' + ctrl.weightCompany.value)
            : "";
        title = 'Weight'.tr;
        break;
      case InfoType.url:
        break;
    }
    return Row(
      children: [
        Container(
          alignment: Alignment.centerLeft,
          padding: EdgeInsets.only(left: 34.w),
          margin: EdgeInsets.only(bottom: 18.w),
          width: 100.w,
          height: 40,
          child: Text(title,
              style: FStyle.getHTS(14,
                  fontWeight: FontWeight.w700, color: FColor.colorGrayB2B2B2)),
        ),
        SizedBox(
            width: MediaQuery.of(context).size.width - 100.w,
            height: 60,
            child: type == InfoType.gender
                ? _genderSelItem()
                : BorderWidget(
                    margin:
                        EdgeInsets.only(bottom: 18.w, left: 10.w, right: 34.w),
                    decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(20),
                        color: FColor.colorGrayF2F2F2),
                    child: Row(
                      children: [
                        if (type == InfoType.name)
                          Expanded(
                              child: TextField(
                            onChanged: (v) => ctrl.inputEvent(type, v),
                            controller: ctrl.controller,
                            textAlign: TextAlign.left,
                            style: FStyle.getBTS(14.sp),
                            decoration: InputDecoration(
                              border: InputBorder.none,
                              focusedBorder: InputBorder.none,
                              enabledBorder: InputBorder.none,
                              contentPadding:
                                  EdgeInsets.only(left: 15, top: 10),
                              hintStyle: FStyle.getHTS(
                                14.sp,
                              ),
                              hintText: 'Please Enter'.tr,
                              suffixIcon: GestureDetector(
                                onTap: ctrl.cleanName,
                                behavior: HitTestBehavior.opaque,
                                child: Container(
                                    padding: EdgeInsets.symmetric(vertical: 10),
                                    child: FSvgImage(
                                      'assets/icons_v2.1/info_shut.svg',
                                      width: 13,
                                      height: 15,
                                    )),
                              ),
                            ),
                          )),
                        if (type != InfoType.name)
                          Expanded(
                              child: GestureDetector(
                            onTap: () {
                              FocusScope.of(context).requestFocus(FocusNode());
                              switch (type) {
                                case InfoType.url:
                                  break;
                                case InfoType.name:
                                  break;
                                case InfoType.birthday:
                                  FPickers.showDate(
                                      context,
                                      ctrl.birthday.value,
                                      (v) => ctrl.inputEvent(type, v));

                                  break;
                                // case InfoType.gender:
                                //   FPickers.show(
                                //       context,
                                //       ctrl.genderList,
                                //       ctrl.gender.value,
                                //           (v) => ctrl.inputEvent(type, v));
                                //   break;
                                case InfoType.breeds:
                                  FPickers.show(
                                      context,
                                      ctrl.breedList,
                                      ctrl.breeds.value,
                                      (v) => ctrl.inputEvent(type, v));

                                  break;
                                case InfoType.weight:
                                  FPickers.show(
                                      context,
                                      ctrl.weightList,
                                      ctrl.weight.value,
                                      (String v) => ctrl.inputEvent(
                                          type,
                                          v
                                              .replaceAll(
                                                  ctrl.weightCompany, '')
                                              .trim()));
                                  break;
                              }
                            },
                            behavior: HitTestBehavior.opaque,
                            child: Row(
                              children: [
                                Expanded(
                                    child: Container(
                                  alignment: Alignment.centerLeft,
                                  padding: EdgeInsets.only(left: 15),
                                  child: Text(
                                      FUtil.isEmptyString(value)
                                          ? 'Please Select'.tr
                                          : value,
                                      style: FUtil.isEmptyString(value)
                                          ? FStyle.getHTS(14.sp)
                                          : FStyle.getBTS(14.sp),
                                      textAlign: TextAlign.center),
                                )),
                                Padding(
                                  padding: EdgeInsets.only(
                                      right: type == InfoType.birthday
                                          ? 13.w
                                          : 15.w),
                                  child: type == InfoType.birthday
                                      ? FSvgImage(
                                          'assets/icons_v2.1/calendar.svg',
                                          width: 13,
                                          height: 15,
                                        )
                                      : FSvgImage(
                                          'assets/icons_v2.1/jiantou.svg',
                                          width: 10,
                                          height: 6,
                                        ),
                                ),
                              ],
                            ),
                          ))
                      ],
                    ))),
      ],
    );
  }

  _genderSelItem() {
    return Container(
// color: Colors.red,
      child: Row(children: [
        Expanded(
          child: BorderWidget(
              margin: EdgeInsets.only(bottom: 18.w, left: 10.w),
              decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(20),
                  color: FColor.colorGrayF2F2F2),
              child: genderItem()),
        ),
        SizedBox(
          width: 10,
        ),
        BorderWidget(
          margin: EdgeInsets.only(bottom: 18.w, right: 34.w),
          decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(20),
              color: FColor.colorGrayF2F2F2),
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () {
              logic.setSpayed(!logic.spayed.value);
            },
            child: Container(
                alignment: Alignment.center,
                margin: EdgeInsets.all(5),
                // width: 80,
                decoration: BoxDecoration(
                  color: logic.spayed.value
                      ? FColor.colorBlue6C8AF4
                      : FColor.colorGrayF2F2F2,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Padding(
                  padding: EdgeInsets.fromLTRB(12, 4, 12, 4),
                  child: Text(
                    "Spayed",
                    style: FStyle.getHTS(12,
                        color: logic.spayed.value ? Colors.white : null),
                  ),
                )),
          ),
        )
// Expanded(child: SizedBox()),
      ]),
    );
  }

  Widget genderItem() {
    return LayoutBuilder(
        builder: (BuildContext context, BoxConstraints constraints) {
      double width = constraints.maxWidth - 25;
      return Row(
        // mainAxisAlignment: MainAxisAlignment.center,
        children: [
          SizedBox(
            width: 5,
          ),
          GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () {
              logic.setGender(1);
            },
            child: Container(
                alignment: Alignment.center,
                width: width * 0.5,
                margin: EdgeInsets.only(top: 5, bottom: 5),
                decoration: BoxDecoration(
                  color: logic.genderInt.value == 1
                      ? FColor.colorBlue6C8AF4
                      : FColor.colorGrayF2F2F2,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Padding(
                  padding: EdgeInsets.fromLTRB(12, 4, 12, 4),
                  child: Text(
                    "Male",
                    style: FStyle.getHTS(12,
                        color:
                            logic.genderInt.value == 1 ? Colors.white : null),
                  ),
                )),
          ),
          Expanded(
            child: SizedBox(),
          ),
          GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () {
              logic.setGender(2);
            },
            child: Container(
                margin: EdgeInsets.only(top: 5, bottom: 5),
                width: width * 0.5,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: logic.genderInt.value == 2
                      ? FColor.colorBlue6C8AF4
                      : FColor.colorGrayF2F2F2,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Padding(
                  padding: EdgeInsets.fromLTRB(12, 4, 12, 4),
                  child: Text(
                    "Female",
                    style: FStyle.getHTS(12,
                        color:
                            logic.genderInt.value == 2 ? Colors.white : null),
                  ),
                )),
          ),
          SizedBox(
            width: 5,
          ),
        ],
      );
    });
  }
}
