import 'dart:io';

import 'package:flutter/cupertino.dart';
import 'package:flutter_swiper/flutter_swiper.dart';
import 'package:followcat/base_widget/bubble/bubble.dart';
import 'package:followcat/base_widget/f_appbar.dart';
import 'package:flutter/material.dart';
import 'package:followcat/common/f_color.dart';
import 'package:followcat/util/f_route.dart';
import 'package:followcat/util/f_util.dart';
import 'package:get/get.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:image_picker/image_picker.dart';
import '../../../base_widget/button_widget.dart';
import '../../../base_widget/f_image.dart';
import '../../delect_cat/set_pet_state/set_pet_page.dart';
import '../cat_friends_detail_logic.dart';
import 'my_details_logic.dart';

class MyDetailPage extends StatefulWidget {
  MyDetailPage({Key key}) : super(key: key);
  final logic = Get.put(MyDetailPageLogic());

  @override
  State<MyDetailPage> createState() => _MyDetailDetailPageState();
}

class _MyDetailDetailPageState extends State<MyDetailPage> {
  @override
  Widget build(BuildContext context) {
    return GetBuilder<MyDetailPageLogic>(
        init: MyDetailPageLogic(),
        builder: (ctrl) =>
            Scaffold(
                appBar: FAppBar(title: ctrl.petInfo.value.name),
                backgroundColor: Colors.white,
                body: Obx(
                      () =>
                      SingleChildScrollView(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              SizedBox(
                                height: 10,
                              ),
                              Row(
                                children: [
                                  SizedBox(
                                    width: 80,
                                  ),
                                  GestureDetector(
                                    onTap: () {
                                      SetPetStateBottomSheet.show(context, (v){
                                        ctrl.changeState(v);
                                      });
                                    },
                                    child: Container(
                                      padding: EdgeInsets.fromLTRB(
                                          15, 5, 15, 5),
                                      decoration: BoxDecoration(
                                          color: FColor.colorBlueE9ECFF,
                                          borderRadius: BorderRadius.only(
                                            topRight: Radius.circular(15),
                                            bottomRight: Radius.circular(15),
                                            topLeft: Radius.circular(15),
                                          )),
                                      child: Text(
                                        ctrl.status.value ?? "Hello",
                                        style: FStyle.getBTS(14),
                                      ),
                                    ),
                                  )

                                ],
                              ),
                              Container(
                                margin: EdgeInsets.only(left: 34, right: 34),
                                child: _contentItem(ctrl),
                              ),
                              Container(
                                margin: EdgeInsets.only(
                                    left: 34, right: 34, bottom: 20),
                                child: _infoCardItem(ctrl),
                              ),
                              _photoItem(ctrl),
                              SizedBox(
                                height: 20,
                              ),
                              ButtonWidget(
                                color: FColor.colorBlue6C8AF4,
                                radius: 20,
                                margin:
                                EdgeInsets.only(
                                    left: 20.w, right: 20.w, bottom: 8.w),
                                title: 'Save',
                                onTap: () {
                                  ctrl.save();
                                },
                              ),
                              SizedBox(
                                height: 10,
                              ),
                              GestureDetector(
                                  onTap: () {
                                    FRoute.push(
                                        FRoute.myDetailPreviewPage, arguments: {
                                      "petId": ctrl.petInfo.value.petId,
                                      "photos": ctrl.pushPageImagePath()
                                    });
                                  },
                                  child: Center(
                                      child: Column(
                                        children: [
                                          SizedBox(
                                            height: 15,
                                            child: Text(
                                              "Check Visit-version",
                                              style: FStyle.getBTS(
                                                14,
                                              ),
                                            ),
                                          ),
                                          Container(
                                            color: Colors.black,
                                            height: 1,
                                            width: 143.w,
                                          )
                                        ],
                                      ))),
                              SizedBox(
                                height: 30,
                              ),
                            ],
                          )),
                )));
  }

  _infoCardItem(MyDetailPageLogic ctrl) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          height: 20,
        ),
        Text(
          ctrl.petInfo.value.name ?? "",
          style: FStyle.getBTS(16),
        ),
        SizedBox(
          height: 5,
        ),
        Text(
          "${FUtil.getAgeByBri(DateTime.parse(
              ctrl.petInfo.value.birthday ?? "2022-10-10"))} years old, ${ctrl
              .petInfo.value.weight}Lb",
          style: FStyle.getHTS(12),
        ),
        SizedBox(
          height: 5,
        ),
        Text(
          "${ctrl.petInfo.value.breed}, ${ctrl.petInfo.value.genderString}",
          style: FStyle.getHTS(12),
        ),
        SizedBox(
          height: 5,
        ),
        Text(
          ctrl.selectedPetInfoAddress.value,
          style: FStyle.getHTS(12),
        ),
        SizedBox(
          height: 20,
        ),
        Text(
          "Share your cat moments !",
          style: FStyle.getBTS(28),
        )
      ],
    );
  }

  _contentItem(MyDetailPageLogic ctrl) {
    return Row(
      children: [
        Container(
            margin: EdgeInsets.only(
              right: 10,
            ),
            alignment: Alignment.centerRight,
            height: 70,
            width: 70,
            child: Stack(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(200),
                  child: FImage(
                    'assets/icons/cat.png',
                    url: "https://tag.followcat.net/res/lostpet/1567079582559899648/3e5c36b7-62db-4aa8-9b34-36b04061cdeb",
                    // url: ctrl.petInfo.value.avt,
                    width: 70,
                    height: 70,
                  ),
                ),
                Positioned(
                    right: 0,
                    bottom: 0,
                    child: Image.asset(
                      "assets/icons_v2.1/cat_info_edit.png",
                      width: 24,
                      fit: BoxFit.fitWidth,
                    ))
              ],
            )),
        Expanded(child: SizedBox()),
        Column(
          children: [
            Text(
              '${ctrl.petInfo.value.follower}',
              style: FStyle.getBTS(12),
            ),
            Text(
              "Follower",
              style: FStyle.getBTS(12),
            )
          ],
        ),
        SizedBox(
          width: 20,
        ),
        Column(
          children: [
            Text(
              '${ctrl.petInfo.value.following}',
              style: FStyle.getBTS(12),
            ),
            Text(
              "Following",
              style: FStyle.getBTS(12),
            )
          ],
        ),
      ],
    );
  }

  _photoItem(MyDetailPageLogic ctrl) {
    return Container(
      margin: EdgeInsets.only(left: 34.w, right: 34.w),
      child: GridView.builder(
          padding: EdgeInsets.zero,
          shrinkWrap: true,
          itemCount: ctrl.petPhotos.length < 4 ? ctrl.petPhotos.length + 1 : 4,
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2, mainAxisSpacing: 15, crossAxisSpacing: 15),
          itemBuilder: (context, index) => _photoChildItem(index, ctrl)),
    );
  }

  Widget _photoChildItem(int index, MyDetailPageLogic ctrl) {
    return LayoutBuilder(
        builder: (BuildContext context, BoxConstraints constraints) {
          return Stack(
            alignment: Alignment.center,
            children: [
              GestureDetector(
                onTap: () {
                  ctrl.getMultiImages(index);
                },
                child: Container(
                  width: constraints.maxWidth,
                  height: constraints.maxHeight,
                  decoration: BoxDecoration(
                    color: FColor.colorGrayF5F5F5,
                    // border: Border.all(color: Colors.grey.withOpacity(0.3)),
                    borderRadius: BorderRadius.circular(15),
                  ),
                  child: ctrl.petPhotos.length < index + 1
                      ? Icon(
                    CupertinoIcons.plus,
                    color: FColor.colorGray808080,
                  )
                      :  getPhotosUrl(ctrl.petPhotos[index]),
                ),
              ),
              Visibility(
                  visible: ctrl.petPhotos.length > index,
                  child: Positioned(
                      top: 0,
                      right: 0,
                      child: GestureDetector(
                        onTap: () {
                          ctrl.petPhotos.removeAt(index);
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
        // width: 80,
        // height: 80,
        radius: 15,
        fit: BoxFit.fill,
      );
    }
    return SizedBox();
  }
}
