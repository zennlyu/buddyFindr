import 'dart:math';

import 'package:flutter/cupertino.dart';
import 'package:followcat/model/collar_info.dart';
import 'package:followcat/model/pic_info.dart';
import 'package:followcat/network/composer/f_composer.dart';
import 'package:followcat/network/composer/f_request_callback.dart';
import 'package:followcat/network/service/f_service.dart';
import 'package:followcat/util/event_bus_action.dart';

import 'package:followcat/data/app_controller.dart';
import 'package:photo_view/photo_view.dart';
import 'package:followcat/core/event_bus.dart';
import 'package:followcat/core/subscriptions.dart';
import 'package:followcat/core/app_log.dart';
import 'package:followcat/data/pet_store.dart';

class AlbumLogic extends AppController with SubscriptionTracker {
  @override
  void onClose() {
    cancelAll();
    super.onClose();
  }

  final ValueNotifier<List<PicInfo>> picList =
      ValueNotifier<List<PicInfo>>(<PicInfo>[]);
  final ValueNotifier<int> index = ValueNotifier<int>(0);
  PageController pageController = PageController();
  PhotoViewController controller = PhotoViewController();
  CollarInfo item = PetStore().collarList.firstWhere(
      (element) => element.petId == PetStore().defaultPetInfo.petId,
      orElse: () => CollarInfo());

  @override
  void onInit() async {
    super.onInit();

    bind(eventBus.on<SwitchPetChatEvent>(), (event) async {
      update();
    });
    picList.value = await FComposer.compose<List<PicInfo>>(FService.getPics(),
            FRequestCallback(parse: (data) {
          if (data != null && data['list'] != null) {
            return PicInfo.listFromJson(data['list']);
          }
          return <PicInfo>[];
        })) ??
        [];
    update();
    bind(eventBus.on<UpdateAlbumPics>(), (event) async {
      AppLog.d("UpdateAlbumPics!");
      picList.value = await FComposer.compose<List<PicInfo>>(FService.getPics(),
              FRequestCallback(parse: (data) {
            if (data != null && data['list'] != null) {
              return PicInfo.listFromJson(data['list']);
            }
            return <PicInfo>[];
          })) ??
          [];
      update();
    });
    bind(eventBus.on<SwitchPetChatEvent>(), (event) async {
      AppLog.d("UpdateAlbumPics!");
      picList.value = await FComposer.compose<List<PicInfo>>(FService.getPics(),
              FRequestCallback(parse: (data) {
            if (data != null && data['list'] != null) {
              return PicInfo.listFromJson(data['list']);
            }
            return <PicInfo>[];
          })) ??
          [];
      update();
    });
    // picList.value = await FComposer.compose<List<PicInfo>>(
    //     FService.getPics(),
    //     FRequestCallback(parse: (data) {
    //       if (data != null && data['list'] != null)
    //         return PicInfo.listFromJson(data['list']);
    //       return <PicInfo>[];
    //     })
    // ) ?? [];

    update();
  }

  getPicList() async {
    picList.value = await FComposer.compose<List<PicInfo>>(FService.getPics(),
            FRequestCallback(parse: (data) {
          if (data != null && data['list'] != null) {
            return PicInfo.listFromJson(data['list']);
          }
          return <PicInfo>[];
        })) ??
        [];
    update();
  }

  select(v) {
    int minInt = min(v, picList.value.length - 1);
    index.value = minInt;
    pageController.animateToPage(minInt,
        duration: const Duration(milliseconds: 200), curve: Curves.linear);
    update();

    AppLog.d('selected ${index.value} minInt $minInt');
  }

  delete(v) async {
    PicInfo picInfo = picList.value.reversed.toList()[v];
    AppLog.d('delete $v');
    picList.value.removeWhere((element) => element.picId == picInfo.picId);
    await FComposer.compose<List<PicInfo>>(
        FService.deletePic(picInfo.picId),
        FRequestCallback(
            onSuccess: (data) {},
            parse: (data) {
              return data;
            }));
    update();
  }

  @override
  void dispose() {
    picList.dispose();
    index.dispose();
    // controller.dispose();
    // pageController.dispose();
    super.dispose();
  }
}
