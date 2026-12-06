import 'package:flutter/cupertino.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:followcat/common/f_color.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:followcat/util/f_route.dart';
import 'package:followcat/compat/getx_shim.dart';

import '../../base_widget/button_widget.dart';
import '../../base_widget/f_image.dart';
import '../web_page.dart';
import 'login_welcome_logic.dart';

class LoginWelcomePage extends StatefulWidget {
  const LoginWelcomePage({super.key});

  @override
  State<LoginWelcomePage> createState() => _LoginWelcomePageState();
}

class _LoginWelcomePageState extends State<LoginWelcomePage> {
  TapGestureRecognizer recognizerLogin = TapGestureRecognizer();
  final LoginWelcomeLogic logic = LoginWelcomeLogic();

  @override
  void initState() {
    super.initState();
    logic.start();

    recognizerLogin.onTap = () {
      FRoute.push(FRoute.login);
    };
  }

  @override
  void dispose() {
    logic.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
        body: Stack(
      children: [
        SizedBox(
          width: MediaQuery.of(context).size.width,
          height: MediaQuery.of(context).size.height,
          child: SingleChildScrollView(
              child: Padding(
            padding: EdgeInsets.only(left: 20.w, right: 20.w),
            child: Column(
              children: [
                SizedBox(
                  height: 180.h,
                ),
                Center(
                  child: Text(
                    "Follow your cat & dog\n right now.",
                    textAlign: TextAlign.center,
                    style: FStyle.getBTS(32),
                  ),
                ),
                const SizedBox(
                  height: 80,
                ),
                thirdTypeItem("Google", () {
                  logic.signInWithGoogle();
                }),
                thirdTypeItem("Apple", () {}),
                thirdTypeItem("Facebook", () {
                  logic.signInWithFaceBook();
                }),
                const SizedBox(
                  height: 10,
                ),
                Row(
                  children: [
                    Expanded(
                        child: Container(
                      color: FColor.colorGray808080,
                      height: 1,
                    )),
                    Text(
                      "   or  ",
                      style: FStyle.getBTS(10),
                    ),
                    Expanded(
                        child: Container(
                      color: FColor.colorGray808080,
                      height: 1,
                    ))
                  ],
                ),
                const SizedBox(
                  height: 20,
                ),
                ButtonWidget(
                  color: FColor.colorBlue6C8AF4,
                  radius: 20,
                  margin: EdgeInsets.only(left: 0.w, right: 0.w, bottom: 8.w),
                  title: 'Creat Account',
                  onTap: () {
                    FRoute.push(FRoute.createAccountPage);
                  },
                ),
                Container(
                    alignment: Alignment.centerLeft,
                    margin: const EdgeInsets.only(top: 7),
                    padding: EdgeInsets.only(
                      bottom: 45.w,
                    ),
                    child: RichText(
                      text: TextSpan(children: [
                        TextSpan(
                            text: 'By signing up, you greee to our,',
                            style: FStyle.getBTS(12, color: FColor.textHint)),
                        TextSpan(
                            text: 'Terms, Privacy policy, ',
                            style: FStyle.getBTS(12,
                                color: FColor.colorBlue4D5DFA),
                            recognizer: TapGestureRecognizer()
                              ..onTap = () {
                                Navigator.of(context).push(
                                    CupertinoPageRoute(builder: (context) {
                                  return WebPage(
                                    initialUrl:
                                        'http://www.bgwxc.com/module/article/article.php?tid=5&aid=2',
                                    title: 'User Agreement'.tr,
                                  );
                                }));
                              }),
                        TextSpan(
                          text: 'and ',
                          style: FStyle.getBTS(12, color: FColor.textHint),
                        ),
                        TextSpan(
                            text: ' Cookie use ',
                            style: FStyle.getBTS(12,
                                color: FColor.colorBlue4D5DFA),
                            recognizer: TapGestureRecognizer()
                              ..onTap = () {
                                Navigator.of(context).push(
                                    CupertinoPageRoute(builder: (context) {
                                  return WebPage(
                                    initialUrl:
                                        'http://www.bgwxc.com/module/article/article.php?tid=5&aid=2',
                                    title: 'User Agreement'.tr,
                                  );
                                }));
                              }),
                      ]),
                    )),
                Container(
                    alignment: Alignment.centerLeft,
                    margin: const EdgeInsets.only(top: 50),
                    padding: EdgeInsets.only(
                      bottom: 45.w,
                    ),
                    child: RichText(
                      text: TextSpan(children: [
                        TextSpan(
                            text: 'Have an account already?',
                            style: FStyle.getBTS(12, color: FColor.textHint)),
                        TextSpan(
                            text: 'Log in.',
                            style: FStyle.getBTS(12,
                                color: FColor.colorBlue4D5DFA),
                            recognizer: recognizerLogin)
                      ]),
                    ))
              ],
            ),
          )),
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
    ));
  }

  thirdTypeItem(String name, GestureTapCallback function) {
    String svgName = "assets/icons_v2.1/facebook.svg";
    String title = "Continue with Google";

    if (name == "Google") {
      svgName = 'assets/icons_v2.1/google.svg';
      title = 'Continue with Google';
    }

    if (name == "Apple") {
      svgName = 'assets/icons_v2.1/apple.svg';
      title = 'Continue with Apple';
    }

    if (name == "Facebook") {
      svgName = 'assets/icons_v2.1/facebook.svg';
      title = 'Continue with Facebook';
    }

    return GestureDetector(
      onTap: function,
      child: Container(
        margin: const EdgeInsets.only(top: 10, bottom: 10),
        height: 40.h,
        decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: FColor.colorGray808080, width: 0.5)),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.start,
          children: [
            SizedBox(
              width: 80.w,
            ),
            FSvgImage(
              svgName,
            ),
            const SizedBox(
              width: 10,
            ),
            Text(
              title,
              style: FStyle.getHTS(14, color: FColor.black),
            )
          ],
        ),
      ),
    );
  }
}
