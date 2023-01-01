import '../../base_widget/f_appbar.dart';
import '../../common/f_color.dart';
import '../../data/user_data.dart';
import '../../network/service/f_service.dart';
import '../../util/f_route.dart';
import '../../util/f_util.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../base_widget/f_tips.dart';
import '../../base_widget/logout_bottom_sheet.dart';
import '../delected_account/delected_accout_page.dart';
import 'account_security_logic.dart';

class AccountSecurityPage extends StatelessWidget {
  final logic = Get.put(AccountSecurityLogic());

  @override
  Widget build(BuildContext context) {
    print(UserData().userInfo.toJson());
    return GetBuilder<AccountSecurityLogic>(
        init: AccountSecurityLogic(),
        builder: (ctrl) => Scaffold(
              backgroundColor: Colors.white,
              appBar: FAppBar(title: 'Account Security'),
              body: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // NavBackItem(navTitle: 'Account Security',),
                  _item('Account ID'.tr, UserData().userInfo.user, () {
                    FRoute.push(FRoute.accountEditPage, arguments: {
                      "type": "Account ID",
                      "text": UserData().userInfo.user
                    }, result: (value) {
                      print(value);
                      logic.update();
                    });
                  }),
                  _item('Password', "", () {
                    FRoute.push(FRoute.resetPassword);
                  }),
                  _item('My name'.tr, UserData().userInfo.name, () {
                    FRoute.push(FRoute.accountEditPage, arguments: {
                      "type": "My name",
                      "text": UserData().userInfo.name
                    }, result: (value) {
                      print(value);
                      logic.update();
                    });
                  }),
                  _item('Phone'.tr, UserData().userInfo.phone, () {
                    FRoute.push(FRoute.accountEditPage, arguments: {
                      "type": "Phone",
                      "text": UserData().userInfo.phone
                    }, result: (value) {
                      print(value);
                      logic.update();
                    });
                  }),
                  _item('Email'.tr, UserData().userInfo.email, () {
                    FRoute.push(FRoute.accountEditPage, arguments: {
                      "type": "Email",
                      "text": UserData().userInfo.email
                    }, result: (value) {
                      print(value);
                      logic.update();
                    });
                  }),
                  Expanded(child: SizedBox()),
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
                    Text('${value ?? ''}',
                        style: FStyle.getHTS(16.sp,
                            color: FColor.colorGray808080)),
                    SizedBox(width: 10.w),
                    Icon(Icons.keyboard_arrow_right,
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
