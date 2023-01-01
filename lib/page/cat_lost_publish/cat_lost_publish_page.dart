import 'dart:async';
import 'dart:developer';
import 'dart:io';
import 'dart:math';
import 'dart:ui';

import 'package:common_utils/common_utils.dart';
import 'package:followcat/common/f_color.dart';
import 'package:followcat/base_widget/f_appbar.dart';
import 'package:followcat/main.dart';
import 'package:followcat/network/composer/f_composer.dart';
import 'package:followcat/network/composer/f_request_callback.dart';
import 'package:followcat/network/service/f_service.dart';
import 'package:followcat/util/f_route.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:image_picker/image_picker.dart';

import '../../base_widget/border_widget.dart';
import '../../base_widget/button_widget.dart';
import '../../base_widget/cat_lost_card.dart';
import '../../base_widget/f_image.dart';
import '../../base_widget/f_pickers.dart';
import '../../base_widget/f_tips.dart';
import '../../base_widget/pet_bottom_sheet.dart';
import '../../base_widget/popup_window.dart';
import '../../base_widget/take_picture_bottom_sheet.dart';
import '../../data/user_data.dart';
import '../../model/Lost_pet_deatil_info.dart';
import '../../util/date_time_util.dart';
import '../../util/event_bus_action.dart';
import '../../util/f_util.dart';
import 'cat_lost_publish_logic.dart';

class CatLostPublishPage extends StatefulWidget {
  @override
  _CatLostPublishPage createState() => new _CatLostPublishPage();
}

class _CatLostPublishPage extends State<CatLostPublishPage> {
  final multiPicker = ImagePicker();
  List images = [];

  final logic = Get.put(CatLostItemLogic());
  Completer<GoogleMapController> _controller = Completer();

  // Store info info
  TextEditingController ownerController = TextEditingController();
  TextEditingController nameInputController = TextEditingController();
  TextEditingController mobileInputController = TextEditingController();
  TextEditingController emailInputController = TextEditingController();
  TextEditingController petTitleInputController = TextEditingController();
  TextEditingController petDescribeInputController = TextEditingController();
  TextEditingController petLostDateController = TextEditingController();
  TextEditingController petLostPlaceController = TextEditingController();

  TextEditingController rewardInput4 = TextEditingController();

  // TextEditingController distanceInput5 = TextEditingController();
  String text = "";
  String lo = "";
  String la = "";

  static final CameraPosition _kGooglePlex = CameraPosition(
    target: LatLng(37.42796133580664, -122.085749655962),
    zoom: 14.4746,
  );

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((timeStamp) {
      if (logic.lostPetInfo.value.petId != null) {
        LostPet lost = logic.lostPetInfo.value;
        logic.petId = lost.petId;
        ownerController.text = lost.owner;
        logic.selectZone.value.zone = lost.zone;
        logic.avt.value = lost.avt;
        petTitleInputController.text = lost.title;
        mobileInputController.text = lost.phone;
        emailInputController.text = lost.email;
        petTitleInputController.text = lost.title;
        nameInputController.text = lost.name;
        images = lost.photos;
        petDescribeInputController.text = lost.info;
        logic.lostDate.value = DateUtil.formatDate(
            DateUtil.getDateTimeByMs(int.parse(lost.lostTs)),
            format: 'yyyy-MM-dd');
        logic.reward.value = int.parse(lost.reward);
        logic.lostPlace.value = lost.address;
        lo = lost.lo;
        la = lost.la;
      }
    });
  }

  Future getMultiImages(int index) async {
    final List<XFile> selectedImages = await multiPicker.pickMultiImage();
    if (selectedImages.isNotEmpty) {
      String filePath =
          await TakePictureBottomSheet().cropImage(selectedImages.last.path);
      setState(() {
        if (selectedImages.isNotEmpty) {
          if (index == images.length || images.isEmpty) {
            images.add(XFile(filePath));
          } else {
            images[index] = XFile(filePath);
          }
        } else {
          print("No images selected");
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Obx(() => Scaffold(
        backgroundColor: Colors.white,
        appBar: FAppBar(
          title: "Publish Lost",
        ),
        body: Column(
          children: [
            Expanded(
              child: ListView(
                padding: EdgeInsets.only(left: 25.0, right: 25.0),
                children: [
                  ...contactsItem(),
                  ...lostedpetsItem(),
                  ...lostDescItem(),
                  ...lostDateItem(),
                  ...rewardsItem(),
                  SizedBox(height: 40),
                  ButtonWidget(
                    title: 'Save'.tr,
                    margin: EdgeInsets.symmetric(vertical: 23),
                    // color: FColor.colorBlue4D5DFA,
                    radius: 30,
                    color: FColor.colorBlue6C8AF4,
                    onTap: () {
                      publishLostData();
                      // FRoute.push(FRoute.catLostMain);
                    },
                  ),
                  SizedBox(height: 80),
                ],
              ),
            )
          ],
        )));
  }

  List<Widget> contactsItem() {
    return [
      SizedBox(
        height: 30,
      ),
      Container(
          margin: EdgeInsets.only(bottom: 10),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text("Contacts", style: FStyle.getBTS(18)),
              InkWell(
                  onTap: () {
                    ownerController.text = UserData().userInfo.name;
                    mobileInputController.text = UserData().userInfo.phone;
                    emailInputController.text = UserData().userInfo.email;
                  },
                  child: Container(
                    alignment: Alignment.center,
                    height: 40,
                    child: Text("load from my contact >",
                        style: FStyle.getHTS(14,
                            fontWeight: FontWeight.bold,
                            color: FColor.colorBlue4D5DFA)),
                  ))
            ],
          )),
      _inputItem("My name", ownerController),
      _inputItem("Mobile", mobileInputController),
      _inputItem("Email", emailInputController),
    ];
  }

  List<Widget> lostDescItem() {
    return [
      SizedBox(
        height: 40,
      ),
      Container(
        margin: EdgeInsets.only(bottom: 10),
        child: Text("Lost Description", style: FStyle.getBTS(18)),
      ),
      _inputItem("Title", petTitleInputController),
      SizedBox(
        height: 7,
      ),
      Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: EdgeInsets.only(top: 15),
            constraints: BoxConstraints(
              minWidth: 75,
            ),
            child: Text("Describe",
                style: FStyle.getHTS(14, color: FColor.colorGrayB2B2B2)),
          ),
          Expanded(
              child: BorderWidget(
                  margin: EdgeInsets.zero,
                  height: 250,
                  decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(20),
                      color: FColor.borderBg),
                  child: Container(
                    padding: EdgeInsets.only(
                        top: 15, bottom: 15, right: 10, left: 10),
                    // color: Colors.red,
                    // constraints: BoxConstraints(
                    //   minHeight: 200,
                    // ),
                    height: 250,
                    child: TextFormField(
                        decoration: InputDecoration(
                          counterText: "",
                          hintText: "Up to 100 words",
                          border: InputBorder.none,
                          focusedBorder: InputBorder.none,
                          enabledBorder: InputBorder.none,
                          hintStyle: FStyle.getHTS(14, color: Colors.grey),
                          contentPadding: EdgeInsets.only(left: 0),
                        ),
                        maxLength: 100,
                        maxLines: 10,
                        textAlign: TextAlign.start,
                        controller: petDescribeInputController,
                        style: FStyle.getPTS(15)),
                  )))
        ],
      )
    ];
  }

  List<Widget> lostDateItem() {
    return [
      Container(
        margin: EdgeInsets.only(bottom: 10, top: 40),
        child: Text("Lost Date/ Place", style: FStyle.getBTS(18)),
      ),
      _inputItem("Date of\nLost", petLostDateController),
      _inputItem("Place of\nLost", petLostPlaceController),
      SizedBox(
        height: 40,
      )
    ];
  }

  List<Widget> rewardsItem() {
    return [
      Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Container(
            // margin: EdgeInsets.only(bottom: 10,top:40),
            alignment: Alignment.center,
            height: 30,
            child: Text("rewards", style: FStyle.getBTS(18)),
          ),
          Container(
              width: 170,
              height: 30,
              decoration: BoxDecoration(
                color: FColor.colorGrayF2F2F2,
                borderRadius: BorderRadius.circular(34),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  InkWell(
                    onTap: () {
                      PopupWindow.show(
                          context,
                          inputReward(logic.reward.value, (v) {
                            logic.reward.value = v;
                          }));
                    },
                    child: Container(
                      width: 80,
                      height: 26,
                      margin: EdgeInsets.only(right: 5),
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: logic.reward.value > 0
                            ? FColor.colorYellowFFB40C
                            : FColor.colorGrayF2F2F2,
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Text(
                        logic.reward.value == 0
                            ? "\$100"
                            : "\$${FUtil.rewardShow(logic.reward.value)}",
                        style: FStyle.getHTS(12,
                            color: logic.reward.value > 0
                                ? Colors.white
                                : FColor.colorGrayB2B2B2),
                      ),
                    ),
                  ),
                  InkWell(
                    onTap: () {
                      logic.reward.value = 0;
                    },
                    child: Container(
                      width: 80,
                      height: 26,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                          color: logic.reward.value == 0
                              ? FColor.colorYellowFFB40C
                              : FColor.colorGrayF2F2F2,
                          borderRadius: BorderRadius.circular(16)),
                      child: Text(
                        " Negotiable ",
                        style: FStyle.getHTS(12,
                            color: logic.reward.value == 0
                                ? Colors.white
                                : FColor.colorGrayB2B2B2),
                      ),
                    ),
                  ),
                ],
              )),
        ],
      )
    ];
  }

  List<Widget> lostedpetsItem() {
    return [
      SizedBox(
        height: 30,
      ),
      Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Container(
            alignment: Alignment.center,
            height: 40,
            child: Text("Losted pets", style: FStyle.getBTS(18)),
          ),
          InkWell(
              onTap: () {
                PetBottomSheet.show(logic.petId, (v) {
                  logic.petId = v;
                  logic.updateLostPetInfo(nameInputController, (v) {
                    setState(() {
                      images = v;
                    });
                  });
                }, context);
              },
              child: Container(
                alignment: Alignment.center,
                height: 40,
                child: Text("Select from my pets >",
                    style: FStyle.getHTS(14,
                        fontWeight: FontWeight.bold,
                        color: FColor.colorBlue4D5DFA)),
              ))
        ],
      ),
      SizedBox(
        height: 20,
      ),
      Row(
        children: [
          Container(
            constraints: BoxConstraints(
              minWidth: 75,
            ),
            child: Text('Profile',
                style: FStyle.getHTS(14, color: FColor.colorGrayB2B2B2)),
          ),
          Expanded(
              child: Center(
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () async {
                int family;
                if (logic.selectPetInfo != null) {
                  family = logic.selectPetInfo.isDog ? 2 : 1;
                }

                FRoute.push(FRoute.petProfilePickerPage,
                    arguments: {"family": family ?? 1}, result: (v) {
                  if (v != null) {
                    logic.avt.value = v;
                  }
                });
              },
              child: Stack(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(200),
                    child: Container(
                      width: 100,
                      height: 100,
                      // margin: EdgeInsets.only(top: 39.w, bottom: 20),
                      color: FColor.borderBg,
                      alignment: Alignment.center,
                      child: logic.avt.value.isEmpty
                          ? SizedBox(
                              width: 100,
                              height: 100,
                            )
                          : FImage(
                              "",
                              url: logic.avt.value,
                              width: 100,
                              height: 100,
                              fit: BoxFit.fitWidth,
                            ),
                    ),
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
              ),
            ),
          )),
        ],
      ),
      SizedBox(
        height: 10,
      ),
      _inputItem("Name", nameInputController),
      SizedBox(
        height: 15,
      ),
      Row(
        children: [
          Container(
            constraints: BoxConstraints(
              minWidth: 75,
            ),
            child: Text('Photos',
                style: FStyle.getHTS(14, color: FColor.colorGrayB2B2B2)),
          ),
          Expanded(
            // onTap: () => getMultiImages(),
            child: GridView.builder(
                shrinkWrap: true,
                itemCount: images.length + 1 > 4 ? 4 : images.length + 1,
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 4,
                    // mainAxisSpacing: 10,
                    crossAxisSpacing: 10),
                itemBuilder: (context, index) => _photoItem(index)),
          )
        ],
      ),
    ];
  }

  Widget _photoItem(int index) {
    return LayoutBuilder(
        builder: (BuildContext context, BoxConstraints constraints) {
      return Stack(
        alignment: Alignment.center,
        children: [
          GestureDetector(
            onTap: () {
              getMultiImages(index);
            },
            child: Container(
              width: constraints.maxWidth,
              height: constraints.maxHeight,
              decoration: BoxDecoration(
                color: Colors.white,
                border: Border.all(color: Colors.grey.withOpacity(0.3)),
                borderRadius: BorderRadius.circular(15),
              ),
              child: images.length < index + 1
                  ? Icon(
                      CupertinoIcons.plus,
                      color: Colors.grey.withOpacity(0.5),
                    )
                  : getPhotosUrl(images[index]),
            ),
          ),
          Visibility(
              visible: images.length > index,
              child: Positioned(
                  top: 0,
                  right: 0,
                  child: GestureDetector(
                    onTap: () {
                      setState(() {
                        images.removeAt(index);
                      });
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

  Widget _inputItem(String t, TextEditingController editingController) {
    return Container(
        padding: EdgeInsets.symmetric(vertical: 7),
        alignment: Alignment.center,
        child: Row(
          children: [
            Container(
              constraints: BoxConstraints(
                minWidth: 75,
              ),
              child: Text(t,
                  style: FStyle.getHTS(14, color: FColor.colorGrayB2B2B2)),
            ),
            Expanded(
                child: BorderWidget(
                    margin: EdgeInsets.zero,
                    height: 40,
                    decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(20),
                        color: FColor.borderBg),
                    child: Row(
                      children: [
                        Expanded(
                            child: !(editingController ==
                                        petLostDateController ||
                                    editingController == petLostPlaceController)
                                ? TextFormField(
                                    decoration: InputDecoration(
                                      border: InputBorder.none,
                                      focusedBorder: InputBorder.none,
                                      enabledBorder: InputBorder.none,
                                      hintStyle:
                                          FStyle.getHTS(14, color: Colors.grey),
                                      contentPadding:
                                          EdgeInsets.only(left: 15, top: 7),
                                      suffixIcon: GestureDetector(
                                        onTap: () {
                                          editingController.text = "";
                                        },
                                        behavior: HitTestBehavior.opaque,
                                        child: Container(
                                            padding: EdgeInsets.symmetric(
                                                vertical: 10),
                                            child: FSvgImage(
                                              'assets/icons_v2.1/info_shut.svg',
                                              width: 13,
                                              height: 15,
                                            )),
                                      ),
                                    ),
                                    textAlign: TextAlign.left,
                                    maxLines: 1,
                                    controller: editingController,
                                    style: FStyle.getPTS(15))
                                : Container(
                                    padding: EdgeInsets.only(left: 15),
                                    child: Text(
                                      editingController == petLostDateController
                                          ? logic.lostDate.value
                                          : logic.lostPlace.value,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: FStyle.getHTS(12,
                                          color: ((editingController ==
                                                          petLostDateController
                                                      ? logic.lostDate.value
                                                      : logic.lostPlace.value)
                                                  .startsWith('Please select'))
                                              ? Colors.grey
                                              : Colors.black),
                                    ),
                                  )),
                        t == "Mobile"
                            ? GestureDetector(
                                onTap: () {
                                  FPickers.show(
                                      context,
                                      logic.zoneList
                                          .map((element) => element.toString())
                                          .toList(),
                                      logic.selectZone.value.zone, (s) {
                                    logic.changeZone(logic.zoneList.firstWhere(
                                        (element) => element.toString() == s));
                                  });
                                },
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  mainAxisAlignment: MainAxisAlignment.start,
                                  children: [
                                    FSvgImage(
                                      'assets/icons_v2.1/jiantou.svg',
                                      width: 10,
                                      height: 6,
                                    ),
                                    Container(
                                      padding:
                                          EdgeInsets.only(left: 5, right: 15),
                                      child: Text(
                                        '+${logic.selectZone.value.zone.toString()}',
                                        textAlign: TextAlign.right,
                                        style: FStyle.getBTS(12),
                                      ),
                                    ),
                                  ],
                                ))
                            : SizedBox(),
                        t == "Date of\nLost"
                            ? GestureDetector(
                                onTap: () {
                                  FPickers.showDate(context, "", (v) {
                                    logic.lostDate.value = v;
                                    // var a= "${DateTime.parse(logic.lostDate.value).microsecondsSinceEpoch}";
                                  });
                                },
                                child: Container(
                                  width: 40,
                                  child: FSvgImage(
                                    'assets/icons_v2.1/calendar.svg',
                                    width: 13,
                                    height: 15,
                                  ),
                                ))
                            : SizedBox(),
                        t == "Place of\nLost"
                            ? GestureDetector(
                                onTap: () {
                                  FRoute.push(FRoute.locationSelected,
                                      result: (r) {
                                    if (r != null) {
                                      la = r["lat"];
                                      lo = r["lon"];
                                      logic.lostPlace.value = r["address"];
                                    }
                                  });
                                  // FPickers.showDate(context, "", (v) {
                                  //   petLostDateController.text = v;
                                  // });
                                },
                                child: Container(
                                  padding: EdgeInsets.only(right: 5),
                                  width: 40,
                                  child: FSvgImage(
                                    'assets/icons_v2.1/location_lost.svg',
                                    width: 13,
                                    height: 15,
                                  ),
                                ),
                              )
                            : SizedBox()
                      ],
                    )))
          ],
        ));
  }

  Widget inputReward(value, Function f) {
    return Container(
        margin: EdgeInsets.only(left: 20, right: 20, top: 20, bottom: 20),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Text("Enter remuneration",
                textAlign: TextAlign.center,
                style: FStyle.getBTS(14, color: FColor.colorGray808080)),
            Container(
                height: 40,
                margin: EdgeInsets.only(top: 10),
                child: BorderWidget(
                    margin: EdgeInsets.only(left: 20.w, right: 20.w),
                    decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(20),
                        color: FColor.colorGrayF2F2F2),
                    child: TextField(
                      keyboardType: TextInputType.number,
                      onSubmitted: (v) {
                        if (int.parse(v) == null) {
                          FTips.toast('Check the input');
                          return;
                        }
                        f(int.parse(v));
                        Navigator.of(context).pop();
                      },
                      onChanged: (v) {
                        value = v;
                      },
                      controller: TextEditingController(text: value.toString()),
                      textAlign: TextAlign.left,
                      style: FStyle.getBTS(14.sp),
                      decoration: InputDecoration(
                        border: InputBorder.none,
                        focusedBorder: InputBorder.none,
                        enabledBorder: InputBorder.none,
                        contentPadding: EdgeInsets.only(bottom: 10, left: 15),
                        hintStyle: FStyle.getHTS(14.sp),
                        hintText: 'Please Enter',
                      ),
                    ))),
            SizedBox(
              height: 15,
            ),
            SizedBox(
              width: 100,
              child: ButtonWidget(
                  onTap: () {
                    if (int.parse(value) == null) {
                      FTips.toast('Check the input');
                      return;
                    }
                    f(int.parse(value));
                    Navigator.of(context).pop();
                  },
                  radius: 30,
                  margin: EdgeInsets.zero,
                  color: FColor.colorBlue6C8AF4,
                  child: Container(
                    alignment: Alignment.center,
                    height: 30,
                    width: 100,
                    child: Text("OK",
                        style: FStyle.getBTS(12, color: Colors.white)),
                  )),
            ),
          ],
        ));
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
  }

  publishLostData({Map<String, dynamic> data}) async {
    List<TextEditingController> textControllers = [
      ownerController,
      petTitleInputController,
      nameInputController,
      mobileInputController,
      emailInputController,
      petTitleInputController,
      petDescribeInputController,
      mobileInputController
    ];

    for (TextEditingController c in textControllers) {
      if (c.text.isEmpty || c.text == null) {
        FTips.toast('Check the input');
        return;
      }
    }

    var petid = logic.petId;
    var owner = ownerController.text;
    var zone = logic.selectZone.value.zone;
    var avt = logic.avt.value ?? "";
    var title = petTitleInputController.text;
    var name = nameInputController.text;
    var phone = mobileInputController.text;
    var email = emailInputController.text;
    var reward = logic.reward.value;
    var photos = [];
    var info = petDescribeInputController.text;
    var lostTs =
        "${DateTime.parse(logic.lostDate.value).millisecondsSinceEpoch}";
    if (avt.isEmpty || petid.isEmpty) {
      FTips.toast('Check the input');
      return;
    }
    if (images.isEmpty) {
      FTips.toast('You have to upload pictures');
      return;
    }

    FLoading.show();

    photos = images;
    var index = [];
    if (photos.isNotEmpty) {
      for (var file in photos) {
        if (file is XFile) {
          index.add(photos.indexOf(file));
        }
      }
    }

    if (index.isNotEmpty) {
      for (int index in index) {
        String url = await FService.updateLostPet(photos[index].path);
        photos[index] = url;
      }
    }
    if (images.isNotEmpty) {
      for (var file in images) {
        if (file is XFile) {
          String url = await FService.updateLostPet(file.path);
          photos.add(url);
        }
      }
    }

    Map<String, dynamic> data = {
      "pet_id": petid,
      "name": name,
      "owner": owner,
      "zone": zone,
      "phone": phone,
      "email": email,
      "avt": avt,
      "title": title,
      "info": info,
      "reward": reward, //悬赏金额
      "photos": photos, //图片
      "lost_ts": lostTs, //丢失时间戳
      "address": logic.lostPlace.value,
      "lo": lo,
      "la": la,
    };

    await FComposer.compose(
        FService.postLost(data),
        FRequestCallback(onSuccess: (data) async {

          if(logic.editMode){
            Navigator.popUntil(context, (route) {
              if (route.settings.name == FRoute.rescuePage) {
                return true;
              } else {
                return false;
              }
            });
          }else{
            FRoute.offAndToNamed(FRoute.rescuePage);
          }
          eventBus.fire(UploadLostListMapPetEvent());
        }, parse: (data) {
          return data;
        }));
    FLoading.dismiss();
  }
}
