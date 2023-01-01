import 'package:followcat/base_widget/border_widget.dart';
import 'package:followcat/base_widget/button_widget.dart';
import 'package:followcat/base_widget/f_image.dart';
import 'package:followcat/base_widget/f_pickers.dart';
import 'package:followcat/base_widget/f_tips.dart';
import 'package:followcat/common/f_color.dart';
import 'package:followcat/util/f_route.dart';
import 'package:followcat/util/facebook_util.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_getuuid/flutter_getuuid.dart';
import 'package:get/get.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_sign_in/google_sign_in.dart';

import '../web_page.dart';
import 'login_logic.dart';

class LoginPage extends StatefulWidget {
  @override
  _LoginPage createState() => new _LoginPage();
}

class _LoginPage extends State<LoginPage> {
  // final logic = Get.put(LoginLogic());
  TapGestureRecognizer recognizerHelp = TapGestureRecognizer();
  TapGestureRecognizer recognizerPrivacy = TapGestureRecognizer();
  TapGestureRecognizer recognizerTerms = TapGestureRecognizer();
  TapGestureRecognizer recognizerSignUp = TapGestureRecognizer();
  GoogleSignIn _googleSignIn = GoogleSignIn(
    scopes: <String>[
      'email',
      'https://www.googleapis.com/auth/contacts.readonly',
    ],
  );
  FirebaseAuth _auth = FirebaseAuth.instance;
  GoogleSignInAccount _currentUser;

  @override
  void initState() {
    recognizerHelp.onTap = () {
      Navigator.of(context).push(CupertinoPageRoute(builder: (context) {
        return WebPage(
          initialUrl:
              'http://www.bgwxc.com/module/article/article.php?tid=5&aid=2',
          title: '用户协议',
        );
      }));
    };
    recognizerPrivacy.onTap = () {
      Navigator.of(context).push(CupertinoPageRoute(builder: (context) {
        return WebPage(
          initialUrl:
              'http://www.bgwxc.com/module/article/article.php?tid=5&aid=2',
          title: 'Privacy policy'.tr,
        );
      }));
    };
    recognizerTerms.onTap = () {
      Navigator.of(context).push(CupertinoPageRoute(builder: (context) {
        return WebPage(
          initialUrl:
              'http://www.bgwxc.com/module/article/article.php?tid=5&aid=2',
          title: 'Terms of use'.tr,
        );
      }));
    };
    recognizerSignUp.onTap = () {
      FRoute.push(FRoute.register);
    };
    super.initState();
  }

  @override
  void dispose() {
    // TODO: implement dispose
    Get.delete<LoginLogic>();
    super.dispose();
  }

  // void signInWithGoogle() async {
  //   try {
  //     final GoogleSignInAccount googleUser = await _googleSignIn.signIn();
  //     final GoogleSignInAuthentication googleAuth =
  //         await googleUser.authentication;
  //     final AuthCredential credential = GoogleAuthProvider.credential(
  //       accessToken: googleAuth.accessToken,
  //       idToken: googleAuth.idToken,
  //     );
  //     final User user = (await _auth.signInWithCredential(credential)).user;
  //     String pid = await FlutterGetuuid.platformUid;
  //     print('pid  =$pid');
  //     logic.otherLogin({
  //       "third_access_token": googleAuth.idToken, //第三方登录access_token
  //       "channel": 2, //登录渠道，1：FB；2：GOOGLE
  //       "avt": user.photoURL, //第三方头像base64编码
  //       "pid": pid //手机唯一标识
  //     });
  //   } catch (e) {
  //     print('lzh $e');
  //   }
  // }

  @override
  Widget build(BuildContext context) {
    return GetBuilder<LoginLogic>(
      init: LoginLogic(),
      builder: (ctrl) => Scaffold(
          // bottomNavigationBar: Container(
          //     height: 120,
          //     child: Column(
          //       children: [
          //         Row(
          //           mainAxisAlignment: MainAxisAlignment.center,
          //           children: [
          //             Container(
          //               width: 100,
          //               height: 1,
          //               color: FColor.colorGrayB2B2B2,
          //             ),
          //             Text(
          //               "  Or continue with  ",
          //               style: FStyle.getHTS(
          //                   14, color: FColor.colorGrayB2B2B2),
          //             ),
          //             Container(
          //               width: 100,
          //               height: 1,
          //               color: FColor.colorGrayB2B2B2,
          //             ),
          //           ],
          //         ),
          //         Container(
          //           height: 80,
          //           alignment: Alignment.center,
          //           child: Container(
          //               padding: EdgeInsets.only(top: 20.w, bottom: 13.w),
          //               child: Row(
          //                 mainAxisAlignment: MainAxisAlignment.center,
          //                 children: [
          //                   GestureDetector(
          //                     child: FSvgImage(
          //                         'assets/icons_v2.1/facebook.svg',
          //                         width: 24.w, height: 24.w),
          //                     onTap: () {
          //                       if (ctrl.agree.value == false) {
          //                         FTips.toast('login_tip1'.tr);
          //                         return;
          //                       }
          //                       FacebookUtil.signInWithFacebook(
          //                               (token, avt) async {
          //                             String pid = await FlutterGetuuid
          //                                 .platformUid;
          //                             logic.otherLogin({
          //                               "third_access_token": token,
          //                               //第三方登录access_token
          //                               "channel": 1,
          //                               //登录渠道，1：FB；2：GOOGLE
          //                               "avt": avt,
          //                               //第三方头像base64编码
          //                               "pid": pid
          //                               //手机唯一标识
          //                             });
          //                           });
          //                     },
          //                   ),
          //                   SizedBox(width: 20.w),
          //                   GestureDetector(
          //                     child: FSvgImage('assets/icons_v2.1/google.svg',
          //                         width: 20.w, height: 20.w),
          //                     onTap: () {
          //                       if (ctrl.agree.value == false) {
          //                         FTips.toast('login_tip1'.tr);
          //                         return;
          //                       }
          //                       signInWithGoogle();
          //                     },
          //                   ),
          //                 ],
          //               )),
          //         ),
          //       ],
          //     )),
          body: Stack(
        children: [
          SizedBox(
            width: MediaQuery.of(context).size.width,
            height: MediaQuery.of(context).size.height,
            child: SingleChildScrollView(
              child: Obx(() => Column(
                    children: [
                      Container(
                        alignment: Alignment.centerLeft,
                        margin: EdgeInsets.only(left: 20.w, top: 60.h),
                      ),
                      SizedBox(
                        height: 45,
                      ),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Container(
                            margin: EdgeInsets.only(left: 20.w),
                            child: Text(
                              "Log In",
                              style: FStyle.getBTS(32),
                            ),
                          ),
                          Container(
                            padding: EdgeInsets.all(4),
                            margin: EdgeInsets.only(right: 20),
                            decoration: BoxDecoration(
                              color: FColor.colorGrayF2F2F2,
                              borderRadius: BorderRadius.circular(16),
                            ),
                            child: Row(children: [
                              GestureDetector(
                                behavior: HitTestBehavior.opaque,
                                onTap: () {
                                  ctrl.loginType();
                                },
                                child: Container(
                                    alignment: Alignment.center,
                                    decoration: BoxDecoration(
                                      color: ctrl.isPwdLogin.value
                                          ? FColor.colorGrayF2F2F2
                                          : FColor.colorBlue4D5DFA,
                                      borderRadius: BorderRadius.circular(16),
                                    ),
                                    child: Padding(
                                      padding:
                                          EdgeInsets.fromLTRB(12, 4, 12, 4),
                                      child: Text(
                                        "Email",
                                        style: FStyle.getHTS(12,
                                            color: ctrl.isPwdLogin.value
                                                ? null
                                                : Colors.white),
                                      ),
                                    )),
                              ),
                              SizedBox(
                                width: 4,
                              ),
                              GestureDetector(
                                behavior: HitTestBehavior.opaque,
                                onTap: () {
                                  ctrl.loginType();
                                },
                                child: Container(
                                    alignment: Alignment.center,
                                    decoration: BoxDecoration(
                                      color: ctrl.isPwdLogin.value
                                          ? FColor.colorBlue4D5DFA
                                          : FColor.colorGrayF2F2F2,
                                      borderRadius: BorderRadius.circular(16),
                                    ),
                                    child: Padding(
                                      padding:
                                          EdgeInsets.fromLTRB(12, 4, 12, 4),
                                      child: Text(
                                        "Password",
                                        style: FStyle.getHTS(12,
                                            color: ctrl.isPwdLogin.value
                                                ? Colors.white
                                                : null),
                                      ),
                                    )),
                              ),
                            ]),
                          )
                        ],
                      ),
                      SizedBox(
                        height: 32,
                      ),
                      BorderWidget(
                        margin: EdgeInsets.only(
                            left: 20.w, right: 20.w, bottom: 10.w),
                        decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(20),
                            color: FColor.borderBg),
                        child: Row(
                          children: [
                            Expanded(
                                child: TextFormField(
                              textAlign: TextAlign.left,
                              decoration: InputDecoration(
                                  border: InputBorder.none,
                                  focusedBorder: InputBorder.none,
                                  enabledBorder: InputBorder.none,
                                  contentPadding: EdgeInsets.only(left: 10),
                                  hintText: 'Email/ Username',
                                  hintStyle: FStyle.getHTS(
                                    14.sp,
                                  ),
                                  isCollapsed: true),
                              style: FStyle.getBTS(14.sp),
                              onChanged: ctrl.inputAccount,
                            )),
                            // ctrl.isSendLogin.value ? GestureDetector(
                            //   onTap: (){
                            //     FPickers.show(context, ctrl.zoneList.map((element) => element.toString()).toList(), ctrl.selectZone.value.zone, (s){
                            //       ctrl.changeZone(ctrl.zoneList.firstWhere((element) => element.toString() == s));
                            //     });
                            //   },
                            //   child: Container(
                            //     // alignment:  ,
                            //     // color: Colors.red,
                            //     padding: EdgeInsets.only(right: 15),
                            //     width: 80,
                            //     child: Text('|  ${ctrl.selectZone.value.toString()}',textAlign:TextAlign.right ,style: FStyle.getPTS(12),),
                            //   ),
                            // ):SizedBox()
                          ],
                        ),
                      ),
                      BorderWidget(
                        margin: EdgeInsets.only(
                            left: 20.w, right: 20.w, bottom: 10.w),
                        decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(20),
                            color: FColor.borderBg),
                        child: Row(
                          children: [
                            Expanded(
                                child: TextFormField(
                              textAlign: TextAlign.left,
                              obscureText:
                              ctrl.eye.value && ctrl.isPwdLogin.value,
                              decoration: InputDecoration(
                                border: InputBorder.none,
                                focusedBorder: InputBorder.none,
                                enabledBorder: InputBorder.none,
                                contentPadding:
                                    EdgeInsets.only(left: 10, bottom: 13),
                                hintText:
                                    ctrl.isPwdLogin.value ? "Password" : 'Code',
                                hintStyle: FStyle.getHTS(14.sp),
                              ),
                              style: FStyle.getBTS(14.sp),
                              controller: ctrl.codePwdController,
                            )),
                            !ctrl.isPwdLogin.value
                                ? GestureDetector(
                                    behavior: HitTestBehavior.opaque,
                                    onTap: () {
                                      ctrl.sendCode();
                                    },
                                    child: Container(
                                      padding:
                                          EdgeInsets.only(left: 20, right: 10),
                                      width: 70,
                                      alignment: Alignment.center,
                                      child: Text(ctrl.sendText.value,
                                          style: FStyle.getBTS(14.sp,
                                              color: ctrl.sendText.value ==
                                                      "Send"
                                                  ? FColor.colorBlue4D5DFA
                                                  : FColor.colorGrayB2B2B2)),
                                    ),
                                  )
                                : GestureDetector(
                                    onTap: () {
                                      ctrl.eye.value = !ctrl.eye.value;
                                      ctrl.update();
                                    },
                                    child: Container(
                                        margin: EdgeInsets.only(right: 10),
                                        child: SizedBox(
                                          width: 20,
                                          height: 20,
                                          child: FSvgImage(
                                            'assets/icons_v2.1/pwd_eyes.svg',
                                            color: ctrl.eye.value
                                                ? FColor.color9
                                                : FColor.textClick,
                                          ),
                                        )),
                                  )
                          ],
                        ),
                      ),
                      SizedBox(height: 42.w),
                      ButtonWidget(
                        color: FColor.colorBlue6C8AF4,
                        radius: 20,
                        margin: EdgeInsets.only(
                            left: 20.w, right: 20.w, bottom: 8.w),
                        title: 'Log in',
                        onTap: () {
                          ctrl.login(context);
                        },
                      ),
                      SizedBox(height: 8.w),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          GestureDetector(
                            onTap: ctrl.clickAgree,
                            child: Padding(
                              padding: EdgeInsets.only(right: 6.5),
                              child: ctrl.agree.value
                                  ? Icon(Icons.check_box,
                                      size: 16, color: FColor.textHint)
                                  : Icon(Icons.check_box_outline_blank,
                                      size: 16, color: FColor.textHint),
                            ),
                          ),
                          RichText(
                            text: TextSpan(children: [
                              TextSpan(
                                  text: 'I agree to Followcat’s '.tr,
                                  style: TextStyle(
                                      fontSize: 12.sp, color: FColor.textHint)),
                              TextSpan(
                                  text: 'Privacy policy and Terms of use'.tr,
                                  style: TextStyle(
                                      fontSize: 12.sp,
                                      color: FColor.textHint,
                                      decoration: TextDecoration.underline),
                                  recognizer: recognizerPrivacy),
                              /* TextSpan(text: ' and '.tr, style: TextStyle(fontSize: 12.sp, color: FColor.textHint)),
                          TextSpan(
                              text: 'Terms of use'.tr,
                              style: TextStyle(
                                  fontSize: 12.sp, color: FColor.textHint, decoration: TextDecoration.underline),
                              recognizer: recognizerTerms),*/
                            ]),
                          ),
                        ],
                      ),
                      SizedBox(height: 10,),
                      Center(
                        child: ctrl.isPwdLogin.value
                            ? GestureDetector(
                                onTap: () {
                                  FRoute.push(FRoute.forgotPassword);
                                },
                                child: Text("Forgot password?",
                                    style: FStyle.getBTS(12,
                                        color: Colors.black,
                                        decoration: TextDecoration.underline)),
                              )
                            : GestureDetector(
                                onTap: () {},
                                child: Text(" ",
                                    style: FStyle.getBTS(12,
                                        color: FColor.colorBlue4D5DFA)),
                              ),
                      )
                    ],
                  )),
            ),
          ),
          Positioned(
              bottom: 50,
              left: 40,
              right: 40,
              child: Center(
                child: RichText(
                  text: TextSpan(children: [
                    TextSpan(
                        text: ' Don’t have an account? '.tr,
                        style: FStyle.getBTS(12.sp, color: Colors.black)),
                    TextSpan(
                        text: 'Register.'.tr,
                        style: FStyle.getBTS(12.sp,
                            color: Colors.black,
                            decoration: TextDecoration.underline),
                        recognizer: TapGestureRecognizer()
                          ..onTap = () {
                            FRoute.push(FRoute.createAccountPage);
                          }),
                  ]),
                ),
              )

              // Image.asset(
              //   'assets/icons_v2.1/cat_mark_icon.png',
              //   width: 45,
              //   fit: BoxFit.fitWidth,
              // ),
              ),
          Positioned(
            bottom: 0,
            right: 40,
            child: Image.asset(
              'assets/icons_v2.1/cat_mark_icon.png',
              width: 45,
              fit: BoxFit.fitWidth,
            ),
          )
        ],
      )),
    );
  }
}
