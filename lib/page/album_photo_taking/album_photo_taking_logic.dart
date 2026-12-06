import 'package:followcat/model/pic_info.dart';
import 'package:followcat/network/composer/f_composer.dart';
import 'package:followcat/network/composer/f_request_callback.dart';
import 'package:followcat/network/service/f_service.dart';

import 'package:followcat/compat/getx_shim.dart';
import 'package:photo_view/photo_view.dart';

import 'package:followcat/core/event_bus.dart';
import '../../util/event_bus_action.dart';
import 'package:followcat/core/app_log.dart';

class AlbumPhotoTakingLogic extends GetxController {
  var picInfo = PicInfo().obs; //抓拍图片
  var picList = <PicInfo>[].obs;
  late PhotoViewController controller;
  late int flash;
  var onPhotoTap = false;
  bool anotherTimer = false;

  //拍照
  snapshot({flash}) async {}

  @override
  void onInit() async {
    super.onInit();
    controller = PhotoViewController();
    picList.value = await FComposer.compose<List<PicInfo>>(FService.getPics(),
            FRequestCallback(parse: (data) {
          if (data != null && data['list'] != null) {
            return PicInfo.listFromJson(data['list']);
          }
          return <PicInfo>[];
        })) ??
        [];
    update();
    eventBus.on<UpdateAlbumPics>().listen((event) async {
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
    eventBus.on<SwitchPetChatEvent>().listen((event) async {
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
