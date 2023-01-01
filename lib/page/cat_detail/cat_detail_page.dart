import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/cupertino.dart';
import 'package:followcat/base_widget/border_widget.dart';
import 'package:followcat/base_widget/bubble/bubble.dart';
import 'package:followcat/base_widget/button_widget.dart';
import 'package:followcat/base_widget/f_appbar.dart';
import 'package:followcat/base_widget/f_image.dart';
import 'package:followcat/base_widget/f_pickers.dart';
import 'package:followcat/base_widget/f_tips.dart';
import 'package:followcat/base_widget/image_editor/f_image_editor.dart';
import 'package:followcat/base_widget/take_picture_bottom_sheet.dart';
import 'package:followcat/common/f_color.dart';
import 'package:followcat/data/user_data.dart';
import 'package:followcat/network/service/f_service.dart';
import 'package:followcat/util/f_util.dart';
import 'package:followcat/util/number_textInput_formatter_utils.dart';

import 'package:extended_image/extended_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';

import '../../util/f_route.dart';
import '../delect_cat/delected_pet_page.dart';
import '../delected_account/delected_accout_page.dart';
import 'cat_detail_logic.dart';

class CatDetailPage extends StatefulWidget {
  const CatDetailPage({Key key}) : super(key: key);

  @override
  State<CatDetailPage> createState() => _CatDetailPageState();
}

class _CatDetailPageState extends State<CatDetailPage> {
  final logic = Get.put(CatDetailLogic());

  @override
  Widget build(BuildContext context) {
    return GetBuilder<CatDetailLogic>(
        init: CatDetailLogic(),
        builder: (ctrl) => Scaffold(
              backgroundColor: Colors.white,
              appBar: FAppBar(
                title: "Cat Information",
              ),
              body: SingleChildScrollView(
                child: Obx(() => Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        SizedBox(height: 25.h),
                        Row(children: [
                          Container(
                            alignment: Alignment.centerLeft,
                            padding: EdgeInsets.only(left: 34.w),
                            margin: EdgeInsets.only(bottom: 18.w),
                            width: 100.w,
                            height: 40,
                            child: Text("Profile".tr,
                                style: FStyle.getHTS(14,
                                    fontWeight: FontWeight.w700,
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
                                            "family": logic.petInfo.family
                                          }, result: (v) {
                                        if (v!=null) {
                                          ctrl.inputEvent(DetailType.url, v);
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
                                              color: FColor.borderBg,
                                              alignment: Alignment.center,
                                              child: ctrl.url.value.isEmpty
                                                  ? SizedBox(
                                                      width: 100,
                                                      height: 100,
                                                    )
                                                  : FImage(
                                                      '',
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
                        SizedBox(
                          height: 20.w,
                        ),
                        _inputItem(DetailType.name, ctrl, context),
                        _inputItem(DetailType.gender, ctrl, context),
                        _inputItem(DetailType.breeds, ctrl, context),
                        _inputItem(DetailType.birthday, ctrl, context),
                        _inputItem(DetailType.weight, ctrl, context),
                        // _photoItem(ctrl),
                        SizedBox(height: 44.w),
                        ButtonWidget(
                          title: 'OK'.tr,
                          color: FColor.colorBlue4D5DFA,
                          radius: 30,
                          onTap: () {
                            FocusScope.of(context).requestFocus(FocusNode());
                            ctrl.ok();
                          },
                        ),
                        SizedBox(height: 100.h),
                        TextButton(
                          onPressed: () {
                            DelectedPetBottomSheet.show(
                                context, logic.name.value, logic.petInfo.petId);
                          },
                          child: Text("       Remove pet",
                              style: FStyle.getBTS(12,
                                  color: FColor.colorBlue4D5DFA)),
                        ),
                        // SizedBox(height: 10),
                      ],
                    )),
              ),
            ));
  }

  _photoItem(CatDetailLogic ctrl) {
    return Container(
      margin: EdgeInsets.only(left: 34.w, right: 34.w),
      child: Row(
        children: [
          Container(
            constraints: BoxConstraints(
              minWidth: 75,
            ),
            child: Text('Post',
                style: FStyle.getHTS(14, color: FColor.colorGrayB2B2B2)),
          ),
          Expanded(
            child: GridView.builder(
                padding: EdgeInsets.zero,
                shrinkWrap: true,
                itemCount:
                    ctrl.petPhotos.length < 4 ? ctrl.petPhotos.length + 1 : 4,
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 4, crossAxisSpacing: 10),
                itemBuilder: (context, index) => _photoChildItem(index)),
          )
        ],
      ),
    );
  }

  Widget _photoChildItem(int index) {
    return LayoutBuilder(
        builder: (BuildContext context, BoxConstraints constraints) {
      return Stack(
        alignment: Alignment.center,
        children: [
          GestureDetector(
            onTap: () {
              logic.getMultiImages(index);
            },
            child: Container(
              width: constraints.maxWidth,
              height: constraints.maxHeight,
              decoration: BoxDecoration(
                color: Colors.white,
                border: Border.all(color: Colors.grey.withOpacity(0.3)),
                borderRadius: BorderRadius.circular(15),
              ),
              child: logic.petPhotos.length < index + 1
                  ? Icon(
                      CupertinoIcons.plus,
                      color: Colors.grey.withOpacity(0.5),
                    )
                  : getPhotosUrl(logic.petPhotos[index]),
            ),
          ),
          Visibility(
              visible: logic.petPhotos.length < index,
              child: Positioned(
                  top: 0,
                  right: 0,
                  child: GestureDetector(
                    onTap: () {
                      logic.petPhotos.removeAt(index);
                    },
                    child: Container(
                      padding: EdgeInsets.only(top: 5),
                      width: 20,
                      height: 20,
                      decoration: BoxDecoration(
                          color: Colors.black.withOpacity(0.5),
                          borderRadius: BorderRadius.only(
                            topRight: Radius.circular(15),
                          )),
                      child: Icon(
                        CupertinoIcons.clear_thick,
                        color: Colors.white,
                        size: 10,
                      ),
                    ),
                  )))
        ],
      );
    });
  }

  getPhotosUrl(dynamic t) {
    if (t is XFile) {
      return ClipRRect(
        borderRadius: BorderRadius.circular(15),
        child: Image.file(
          File(t.path),
          fit: BoxFit.cover,
        ),
      );
    }
    if (t is String) {
      return FImage(
        '',
        url: t,
        width: 80,
        height: 80,
        radius: 15,
        fit: BoxFit.fill,
      );
    }
    return SizedBox();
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
                  color: logic.gender.value == 1
                      ? FColor.colorBlue6C8AF4
                      : FColor.colorGrayF2F2F2,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Padding(
                  padding: EdgeInsets.fromLTRB(12, 4, 12, 4),
                  child: Text(
                    "Male",
                    style: FStyle.getHTS(12,
                        color: logic.gender.value == 1 ? Colors.white : null),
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
                  color: logic.gender.value == 2
                      ? FColor.colorBlue6C8AF4
                      : FColor.colorGrayF2F2F2,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Padding(
                  padding: EdgeInsets.fromLTRB(12, 4, 12, 4),
                  child: Text(
                    "Female",
                    style: FStyle.getHTS(12,
                        color: logic.gender.value == 2 ? Colors.white : null),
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

  _inputItem(DetailType type, CatDetailLogic ctrl, BuildContext context) {
    String title, value;
    switch (type) {
      case DetailType.name:
        value = ctrl.name.value;
        title = 'Name'.tr;
        break;
      case DetailType.birthday:
        value = ctrl.birthday.value;
        title = 'Birthday'.tr;
        break;
      case DetailType.gender:
        value = "";
        title = 'Gender'.tr;
        break;
      case DetailType.breeds:
        value = ctrl.breeds.value;
        title = 'Breeds'.tr;
        break;
      case DetailType.weight:
        value = ctrl.weight.value + ' ' + ctrl.weightCompany.value;
        title = 'Weight'.tr;
        break;
      case DetailType.status:
        value = ctrl.status.value;
        title = 'Status'.tr;
        break;
      case DetailType.url:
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
            child: type == DetailType.gender
                ? _genderSelItem()
                : BorderWidget(
                    margin:
                        EdgeInsets.only(bottom: 18.w, left: 10.w, right: 34.w),
                    decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(20),
                        color: FColor.colorGrayF2F2F2),
                    child: Row(
                      children: [
                        if (type == DetailType.name)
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
                                  ),
                                ),
                              ),
                            ),
                          )),
                        if (type != DetailType.name)
                          Expanded(
                              child: GestureDetector(
                            onTap: () {
                              FocusScope.of(context).requestFocus(FocusNode());
                              switch (type) {
                                case DetailType.url:
                                  break;
                                case DetailType.name:
                                  break;
                                case DetailType.birthday:
                                  FPickers.showDate(
                                      context,
                                      ctrl.birthday.value,
                                      (v) => ctrl.inputEvent(type, v));

                                  break;
                                case DetailType.breeds:
                                  FPickers.show(
                                      context,
                                      ctrl.breedList,
                                      ctrl.breeds.value,
                                      (v) => ctrl.inputEvent(type, v));

                                  break;
                                case DetailType.weight:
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
                                      right: type == DetailType.birthday
                                          ? 13.w
                                          : 15.w),
                                  child: type == DetailType.birthday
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
                                )
                              ],
                            ),
                          ))
                      ],
                    ))),
      ],
    );
  }
}
