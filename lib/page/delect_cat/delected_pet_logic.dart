import 'dart:async';

import 'package:followcat/util/event_bus_action.dart';
import 'package:followcat/util/f_route.dart';
import 'package:flutter/cupertino.dart';
import 'package:get/get.dart';

import '../../data/user_data.dart';
import '../../main.dart';
import '../../network/composer/f_composer.dart';
import '../../network/composer/f_request_callback.dart';
import '../../network/service/f_service.dart';

class DelectedPetLogic extends GetxController {
  var pageController = PageController();
  var textController =TextEditingController();
  var sendText = '${'Send'.tr}'.obs;
  bool canSendCode = true;
  int codeLength = 60;
  var code = ''.obs;
  Timer timer;
  @override
  void onInit() {
    super.onInit();
  }

  popPage(BuildContext context){
    Navigator.pop(context);
  }

  nextPage(int index){
    pageController.animateToPage(index,duration: const Duration(milliseconds: 200), curve: Curves.linear);
  }

  removePet(String petId) async {
    await FComposer.compose(
        FService.removePet(petId,code.value),
        FRequestCallback(onSuccess: (d) {
          nextPage(2); //跳转结果页
        }, parse: (data) {
          return data;
        }));
  }

  sendCode(petId) async {
    if (canSendCode) {
      try {
        canSendCode = false;
        await FComposer.compose(
            FService.deletePetCode(petId),
            FRequestCallback(onSuccess: (data) {
              sendText.value = '$codeLength ${'Second'.tr}';
              print('sendText = ${sendText.value}');
              timer?.cancel();
              timer = Timer.periodic(Duration(seconds: 1), (timer) {
                if (codeLength == 0) {
                  sendText.value = 'Send'.tr;
                  timer?.cancel();
                  codeLength = 60;
                  canSendCode = true;
                  timer = null;
                } else {
                  codeLength = codeLength - 1;
                  sendText.value = '$codeLength ${'Second'.tr}';
                }
                print('sendText = ${sendText.value}');
              });
            }, parse: (data) {
              return data;
            }, onComplete: (d) {
              if (!d) {
                canSendCode = true;
              }
            }));
      } catch (e) {
        canSendCode = true;
        sendText.value = 'Send'.tr;
      }
    }
  }

  @override
  void dispose() {
    timer?.cancel();
    timer = null;
    super.dispose();
  }
}
