import 'package:followcat/base_widget/f_tips.dart';
import 'package:followcat/data/user_data.dart';
import 'package:followcat/model/pet_info.dart';
import 'package:followcat/model/user_pet.dart';
import 'package:followcat/network/composer/f_composer.dart';
import 'package:followcat/network/composer/f_request_callback.dart';
import 'package:followcat/network/service/f_service.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';
import 'package:followcat/network/composer/f_composer.dart';
import 'package:followcat/network/composer/f_request_callback.dart';
import 'package:followcat/network/service/f_service.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:image_picker/image_picker.dart';

import '../../model/Lost_pet_deatil_info.dart';
import '../../model/zone_info.dart';
import '../../util/f_route.dart';
import '../../util/f_util.dart';

class CatLostItemLogic extends GetxController {
  var editMode = false;
  var avt = "".obs;
  var name = "".obs;
  var reward = 0.obs;
  var photos = [].obs;
  var shareTrack = 1.obs;
  var lostTs = 1.obs;
  String petId = '';

  var lostPetInfo = LostPet().obs;

  var lostDate = "Please select a date".obs;
  var lostPlace = "Please select a place".obs;


  var selectZone = ZoneInfo().obs;
  var zoneList = <ZoneInfo>[].obs;
  PetInfo get selectPetInfo => UserData().petInfoList.firstWhere((element) => element.petId == petId);


  @override
  onInit() async {
    if(Get.arguments != null ){
      lostPetInfo.value =  Get.arguments['lost'];
      selectZone.value = ZoneInfo(country: "",zone:lostPetInfo.value.zone );
      editMode = true;
    }

    zoneList.value = await FComposer.compose<List<ZoneInfo>>(
        FService.zones(),
        FRequestCallback(
            parse: (data) {
              return ZoneInfo.listFromJson(data['list']);
            }));
    if(FUtil.isNotEmptyList(zoneList)){
      if(selectZone.value.country ==null && selectZone.value.zone ==null ){
        selectZone.value  = zoneList[0];
      }
    }

    super.onInit();
  }

  updateLostPetInfo(TextEditingController Controller,Function imagesCallBack){
    avt.value = selectPetInfo.avt;
    Controller.text = selectPetInfo.name;
    imagesCallBack(selectPetInfo.photos);
  }

  changeZone(ZoneInfo info){
    selectZone.value = info;

  }

//
// publishLostData({Map<String, dynamic> data}) async {
//   phone = "";
//   email = "";
//   info = "";
//   reward = rewardInput4.text;
//   photos = [];
//   shareTrack = 1;
//   lostTs = 1660033425;
//   lo = UserData().currentPosition.longitude;
//   la = UserData().currentPosition.latitude;
//
//   Map<String, dynamic> data = {
//     "phone": phone,
//     "email": email,
//     "info": info,
//     "reward": reward, //悬赏金额
//     "photos": photos, //图片
//     "share_track": shareTrack, //是否共享轨迹
//     "lost_ts": lostTs, //丢失时间戳
//     "lo": lo,
//     "la": la,
//   };
//
//   await FComposer.compose(
//       FService.postLost(data),
//       FRequestCallback(
//           onSuccess: (data) async {},
//           parse: (data) {
//             return data;
//           }));
// }
}