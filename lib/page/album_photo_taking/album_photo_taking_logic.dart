import 'dart:async';

import 'package:followcat/data/user_data.dart';
import 'package:followcat/model/collar_info.dart';
import 'package:followcat/model/pic_info.dart';
import 'package:followcat/network/composer/f_composer.dart';
import 'package:followcat/network/composer/f_request_callback.dart';
import 'package:followcat/network/service/f_service.dart';

import 'package:get/get.dart';
import 'package:photo_view/photo_view.dart';

import '../../base_widget/f_tips.dart';
import '../../main.dart';
import '../../util/event_bus_action.dart';
import '../../util/f_util.dart';

class AlbumPhotoTakingLogic extends GetxController {
  var picInfo = PicInfo().obs; //抓拍图片
  var picList = <PicInfo>[].obs;
  PhotoViewController controller;
  Timer pngTimer;
  int pngTimerNum = 0;
  int flash;
  var onPhotoTap = false;
  String newPicId;
  bool anotherTimer = false;

  int times = 0;

  //拍照
  snapshot({flash}) async {
    times = 0;
    if (pngTimer != null) { return; }
    picInfo.value = PicInfo();
    try {
      FLoading.show();
      String picId = await FComposer.compose(
          FService.snapshot(UserData().defaultCollarInfo.cid, flash: flash),
          FRequestCallback(
              onSuccess: (data) async {},
              parse: (data) {
                if (data != null) return data['picId'];
                return null;
              })
      );
      newPicId = picId;
      if (picId != null) {
        pngTimer?.cancel();
        pngTimer = null;
        pngTimerNum = 0;
        await Future.delayed(Duration(seconds: 4), () async {
          pngTimer = Timer.periodic(Duration(seconds: 2), (timer) async {
            if (pngTimerNum < 8 && FUtil.isEmptyString(picInfo.value?.path)) {
              pngTimerNum += 2;
              picInfo.value = await FComposer.compose<PicInfo>(
                  FService.getPic(picId),
                  FRequestCallback(
                      onSuccess: (data) async {},
                      showNetworkErrorToast: false,
                      parse: (data) {
                        return PicInfo.fromJson(data);
                      })) ??
                  PicInfo();
              onPhotoTap = false;
              Get.appUpdate();
            } else {
              times += 1;
              print('拍照到获取到照片时间 = ${pngTimerNum + 4}秒 picInfo = ${FUtil.isEmptyString(picInfo.value?.path) ? '获取不到照片' : '获取到照片'}');
              if (FUtil.isEmptyString(picInfo.value?.path)) {
                if (times < 2) FTips.toast('Photo taking failed'.tr);
                onPhotoTap = false;
                Get.appUpdate();
              }
              FLoading.dismiss();
              pngTimer?.cancel();
              pngTimer = null;
              pngTimerNum = 0;
            }
          });
          anotherTimer = false;
          update();
        });
      }
    } catch (e) {}
  }

  @override
  void onInit() async {
    super.onInit();
    controller = PhotoViewController();
    picList.value = await FComposer.compose<List<PicInfo>>(
        FService.getPics(),
        FRequestCallback(parse: (data) {
          if (data != null && data['list'] != null)
            return PicInfo.listFromJson(data['list']);
          return <PicInfo>[];
        })
    ) ?? [];
    update();
    eventBus.on<UpdateAlbumPics>().listen((event) async {
      print("UpdateAlbumPics!");
      picList.value = await FComposer.compose<List<PicInfo>>(
          FService.getPics(),
          FRequestCallback(parse: (data) {
            if (data != null && data['list'] != null)
              return PicInfo.listFromJson(data['list']);
            return <PicInfo>[];
          })
      ) ?? [];
      update();
    });
    eventBus.on<SwitchPetChatEvent>().listen((event) async {
      print("UpdateAlbumPics!");
      picList.value = await FComposer.compose<List<PicInfo>>(
          FService.getPics(),
          FRequestCallback(parse: (data) {
            if (data != null && data['list'] != null)
              return PicInfo.listFromJson(data['list']);
            return <PicInfo>[];
          })
      ) ?? [];
      update();
    });
  }
  @override
  void onClose() {
    controller.dispose();
    super.onClose();
  }

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }
}
