import 'package:flutter/cupertino.dart';
import 'package:followcat/common/language.dart';
import 'package:followcat/data/app_controller.dart';

import '../../network/composer/f_composer.dart';
import '../../network/composer/f_request_callback.dart';
import '../../network/service/f_service.dart';
import 'package:followcat/util/countdown.dart';

class DelectedPetLogic extends AppController {
  var pageController = PageController();
  var textController = TextEditingController();
  final sendText = ValueNotifier<String>('Send'.tr);
  bool canSendCode = true;
  final ValueNotifier<String> code = ValueNotifier<String>('');

  popPage(BuildContext context) {
    Navigator.pop(context);
  }

  nextPage(int index) {
    pageController.animateToPage(index,
        duration: const Duration(milliseconds: 200), curve: Curves.linear);
  }

  removePet(String petId) async {
    await FComposer.compose(
        FService.removePet(petId, code.value),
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
              _countdown.start();
            }, parse: (data) {
              return data;
            }, onComplete: (d) {
              if (d) {
                canSendCode = true;
              }
            }));
      } catch (e) {
        canSendCode = true;
        sendText.value = 'Send'.tr;
      }
    }
  }

  late final Countdown _countdown = Countdown(
    seconds: 60,
    onTick: (remaining) => sendText.value = '$remaining ${'Second'.tr}',
    onFinished: () {
      sendText.value = 'Send'.tr;
      canSendCode = true;
    },
  );

  @override
  void dispose() {
    _countdown.cancel();
    sendText.dispose();
    code.dispose();
    super.dispose();
  }
}
