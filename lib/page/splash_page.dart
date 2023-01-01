import 'package:animated_splash/animated_splash.dart';
import 'package:followcat/common/f_color.dart';
import 'package:followcat/data/user_data.dart';
import 'package:followcat/page/login/login_page.dart';
import 'package:followcat/page/login/login_welcome_page.dart';
import 'package:followcat/util/f_util.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'home/home_page.dart';

class SplashPage extends StatefulWidget {
  @override
  State<SplashPage> createState() => _SplashPageState();
}

class _SplashPageState extends State<SplashPage> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
        body: Container(
            height: double.infinity,
            width: double.infinity,
            decoration: BoxDecoration(
                color:FColor.colorBlue6C7EF4
                // gradient: LinearGradient(
                //     begin: Alignment.topCenter,
                //     end: Alignment.bottomCenter,
                //     stops: [0.0, 1.0],
                //     colors: [FColor.colorLaunch1, FColor.colorLaunch2])
        ),
            child: Stack(
              alignment: Alignment.center,
              children: [
                  Container(
                  margin: EdgeInsets.only(bottom: 100.h),
                  child: Image.asset(
                    'assets/icons_v2.1/launch_sign.png',
                    width: 160,
                    height: 16,
                  ),
                ),
                Container(
                  margin: EdgeInsets.only(bottom: 180.h),
                  child: Image.asset(
                    'assets/icons_v2.1/launch_pet_icon.png',
                    width: 67,
                    fit: BoxFit.fitWidth,
                  ),
                ),
                // Positioned(
                //   bottom: 0,
                //   right: 40,
                //   child: Image.asset(
                //     'assets/icons_v2.1/cat_mark_icon.png',
                //     width: 90,
                //     fit: BoxFit.fitWidth,
                //   ),
                // )
              ],
            )));
  }

  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    if (!UserData().isLogin) countDown();

  }

  // 倒计时
  void countDown() {
    var _duration = new Duration(seconds: 3);
    new Future.delayed(_duration, newHomePage);
  }

  void newHomePage() {
    Navigator.of(context).pushReplacement(
        CupertinoPageRoute(builder: (BuildContext context) =>LoginWelcomePage()));
  }
}
