import 'package:followcat/util/event_bus_action.dart';
import 'package:flutter/cupertino.dart';
import 'package:followcat/common/language.dart';
import 'package:followcat/data/app_controller.dart';
import 'package:followcat/core/event_bus.dart';
import '../../network/composer/f_composer.dart';
import '../../network/composer/f_request_callback.dart';
import '../../network/service/f_service.dart';
import 'package:followcat/data/pet_store.dart';
import 'package:followcat/util/countdown.dart';

class DetachCollarLogic extends AppController {
  var pageController = PageController();
  final sendText = ValueNotifier<String>('Send'.tr);
  bool canSendCode = true;
  var textController = TextEditingController();
  final ValueNotifier<String> code = ValueNotifier<String>('');

  popPage(BuildContext context) {
    Navigator.pop(context);
  }

  nextPage(int index) {
    pageController.animateToPage(index,
        duration: const Duration(milliseconds: 200), curve: Curves.linear);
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
    await FComposer.compose(FService.detach(cid),
        FRequestCallback(parse: (data) {
      return data;
    }));
  }

  resetCollar(cid) async {
    //code.value
    await FComposer.compose(
        FService.deleteCollar(cid, code.value),
        FRequestCallback(onComplete: (data) async {
          await PetStore().loadCollars();
          eventBus.fire(UpdateCollarListEvent());
        }, parse: (data) {
          return data;
        }));
  }

  sendCode() async {
    if (canSendCode) {
      try {
        canSendCode = false;
        await FComposer.compose(
            FService.detach(PetStore().defaultCollarInfo.cid),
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
