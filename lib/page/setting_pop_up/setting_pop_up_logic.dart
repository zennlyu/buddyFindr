import 'dart:async';

import 'package:followcat/data/user_data.dart';
import 'package:followcat/util/event_bus_action.dart';
import 'package:followcat/util/f_route.dart';
import 'package:flutter/cupertino.dart';
import 'package:get/get.dart';

import '../../main.dart';
import '../../network/composer/f_composer.dart';
import '../../network/composer/f_request_callback.dart';
import '../../network/service/f_service.dart';

class DetachCollarLogic extends GetxController {
  var pageController = PageController();
  var sendText = '${'Send'.tr}'.obs;
  bool canSendCode = true;
  var textController =TextEditingController();
  int codeLength = 60;
  var code = ''.obs;
  Timer timer;

  @override
  void onInit() {
    super.onInit();
  }

  popPage(BuildContext context) {
    Navigator.pop(context);
  }

  nextPage(int index) {
    pageController.animateToPage(index, duration: const Duration(milliseconds: 200), curve: Curves.linear);
  }

  //注销账号
  accountCancellation() async {
    await FComposer.compose(
        FService.accountCancellation(code.value),
        FRequestCallback(onSuccess: (d) {
          nextPage(2); //跳转结果页
        }, parse: (data) {
          return data;
        }));
  }

  // detach
  detachDevice(cid) async {
    await FComposer.compose(
        FService.detach(cid),
        FRequestCallback(
            parse: (data) {
              return data;
            })
    );
  }

  resetCollar(cid) async {
    //code.value
    await FComposer.compose(
      FService.deleteCollar(cid, code.value),
      FRequestCallback(
          onComplete: (data) async {
            await UserData().userCollars();
            eventBus.fire(UpdateCollarListEvent());
          },
          parse: (data) {
            return data;
          })
    );
  }

  sendCode() async {
    if (canSendCode) {
      try {
        canSendCode = false;
        await FComposer.compose(
            FService.detach(UserData().defaultCollarInfo.cid),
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
            })
        );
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
