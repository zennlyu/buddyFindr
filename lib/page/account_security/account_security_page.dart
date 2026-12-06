import '../../base_widget/f_appbar.dart';
import '../../common/f_color.dart';
import '../../util/f_route.dart';
import 'package:flutter/material.dart';
import 'package:followcat/compat/getx_shim.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../delected_account/delected_accout_page.dart';
import 'account_security_logic.dart';
import 'package:followcat/core/app_log.dart';
import 'package:followcat/data/session_store.dart';

class AccountSecurityPage extends StatelessWidget {
  final logic = Get.put(AccountSecurityLogic());

  AccountSecurityPage({super.key});

  @override
  Widget build(BuildContext context) {
    AppLog.d(SessionStore().userInfo.toJson());
    return GetBuilder<AccountSecurityLogic>(
        init: AccountSecurityLogic(),
        builder: (ctrl) => Scaffold(
              backgroundColor: FColor.white,
              appBar: const FAppBar(title: 'Account Security'),
              body: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // NavBackItem(navTitle: 'Account Security',),
                  _item('Account ID'.tr, SessionStore().userInfo.user ?? '',
                      () {
                    FRoute.push(FRoute.accountEditPage, arguments: {
                      "type": "Account ID",
                      "text": SessionStore().userInfo.user
                    }, result: (value) {
                      AppLog.d(value);
                      logic.update();
                    });
                  }),
                  _item('Password', "", () {
                    FRoute.push(FRoute.resetPassword);
                  }),
                  _item('My name'.tr, SessionStore().userInfo.name ?? '', () {
                    FRoute.push(FRoute.accountEditPage, arguments: {
                      "type": "My name",
                      "text": SessionStore().userInfo.name
                    }, result: (value) {
                      AppLog.d(value);
                      logic.update();
                    });
                  }),
                  _item('Phone'.tr, SessionStore().userInfo.phone ?? '', () {
                    FRoute.push(FRoute.accountEditPage, arguments: {
                      "type": "Phone",
                      "text": SessionStore().userInfo.phone
                    }, result: (value) {
                      AppLog.d(value);
                      logic.update();
                    });
                  }),
                  _item('Email'.tr, SessionStore().userInfo.email ?? '', () {
                    FRoute.push(FRoute.accountEditPage, arguments: {
                      "type": "Email",
                      "text": SessionStore().userInfo.email
                    }, result: (value) {
                      AppLog.d(value);
                      logic.update();
                    });
                  }),
                  const Expanded(child: SizedBox()),
                  TextButton(
                    onPressed: () {
                      DelectedAccountBottomSheet.show(context);
                    },
                    child: Text("  Delete Account",
                        style:
                            FStyle.getBTS(12, color: FColor.colorBlue4D5DFA)),
                  ),
                ],
              ),
            ));
  }

  _item(String title, String value, GestureTapCallback onTap) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Container(
          // color: Colors.red,
          padding: EdgeInsets.only(left: 20.w, right: 20.w),
          // margin: EdgeInsets.only(top: 30),
          height: 70.h,
          child: Stack(
            children: [
              Align(
                child: Row(
                  children: [
                    Expanded(
                        child: Text(title,
                            style: FStyle.getHTS(16.sp,
                                color: FColor.primeColor))),
                    Text(value,
                        style: FStyle.getHTS(16.sp,
                            color: FColor.colorGray808080)),
                    SizedBox(width: 10.w),
                    const Icon(Icons.keyboard_arrow_right,
                        size: 20, color: FColor.textHint),
                  ],
                ),
              ),
              Positioned(
                  left: 0,
                  right: 0,
                  bottom: 0,
                  child: Container(
                    height: 1,
                    color: FColor.colorGrayE6E6E6,
                  ))
            ],
          )),
    );
  }
}
