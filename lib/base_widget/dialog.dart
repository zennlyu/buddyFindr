import 'package:followcat/page/web_page.dart';

import 'package:flutter/cupertino.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';

class CustomDialog extends Dialog {
  final String title;
  final TextAlign messageAlign;
  final int maxLines;
  final bool hideTopWidget;
  final String message;
  final String cancleText;
  final Color cancleTextColor;
  final String sureText;
  final Color sureTextColor;
  final Function onCloseEvent;
  final Function onSuresEvent;
  CustomDialog(
      {this.title = '服务协议和隐私政策',
      this.messageAlign = TextAlign.center,
      this.maxLines = 3,
      this.hideTopWidget = false,
      this.cancleText,
      this.sureText,
      this.onCloseEvent,
      this.onSuresEvent,
      this.message,
      this.sureTextColor,
      this.cancleTextColor});

  @override
  Widget build(BuildContext context) {
    TapGestureRecognizer recognizer = TapGestureRecognizer();
    TapGestureRecognizer recognizer2 = TapGestureRecognizer();
    recognizer2.onTap = () {
      Navigator.of(context).push(CupertinoPageRoute(builder: (context) {
        return WebPage(
            initialUrl:
                'http://www.bgwxc.com/module/article/article.php?tid=5&aid=4',
            title: '隐私政策');

      }));
    };
    recognizer.onTap = () {
      Navigator.of(context).push(CupertinoPageRoute(builder: (context) {
        return WebPage(
          initialUrl:
              'http://www.bgwxc.com/module/article/article.php?tid=5&aid=2',

          title: '用户协议',
        );
      }));
    };

    return WillPopScope(
        onWillPop: () async {
          return Future.value(false);
        },
        child: Container(
          padding: const EdgeInsets.all(15.0),
          child: new Material(
            type: MaterialType.transparency,
            child: new Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: <Widget>[
                Container(
                  decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(10)),

                  margin: const EdgeInsets.fromLTRB(12, 0, 12, 12),
                  child: new Column(
                    children: <Widget>[
                      Container(
                        height: 60,
                        alignment: Alignment.center,
                        child: Text(
                          '服务协议和隐私政策',
                          style: TextStyle(
                              color: Colors.black,
                              fontWeight: FontWeight.w500,
                              fontSize: 18),

                        ),
                      ),
                      Container(
                        height: 200,
                        padding: const EdgeInsets.fromLTRB(20, 10, 20, 20),
                        child: RichText(
                          text: TextSpan(
                              style: DefaultTextStyle.of(context).style,
                              children: <InlineSpan>[
                                TextSpan(
                                    text: '　　尊敬的用户，欢迎您注册成为本应用用户，在注册前请您仔细阅读',
                                    style: TextStyle(
                                        fontSize: 14,
                                        color: Color(0xff999999),
                                        decoration: TextDecoration.none)),
                                TextSpan(
                                    text: '《用户协议》',
                                    recognizer: recognizer,
                                    style: TextStyle(
                                        color: Colors.lightBlue,
                                        fontSize: 14,
                                        decoration: TextDecoration.none)),
                                TextSpan(
                                    text: '和',
                                    style: TextStyle(
                                        fontSize: 14,
                                        color: Color(0xff999999),
                                        decoration: TextDecoration.none)),
                                TextSpan(
                                    text: '《隐私政策》',
                                    recognizer: recognizer2,
                                    style: TextStyle(
                                        color: Colors.lightBlue,
                                        fontSize: 14,
                                        decoration: TextDecoration.none)),
                                TextSpan(
                                    text:
                                        '，了解我们对您使用我们APP制定的规则，您个人信息的处理以及申请权限的目的和使用范围。\n　　经您确认后，本用户协议和隐私权政策即在您和本应用之间产生法律效力。请您务必在注册之前认真阅读全部服务协议内容，如有任何疑问，可向本应用客服咨询。',
                                    style: TextStyle(
                                        fontSize: 14,
                                        color: Color(0xff999999),
                                        decoration: TextDecoration.none)),
                              ]),

                        ),
                      ),
                      Row(
                        children: [
                          Expanded(
                              child: GestureDetector(
                            onTap: onCloseEvent,
                            child: Container(
                              height: 45,
                              alignment: Alignment.topCenter,
                              child: Text('暂不使用'),
                            ),
                          )),
                          Expanded(
                              child: GestureDetector(
                                  onTap: onSuresEvent,
                                  child: Container(
                                      height: 45,
                                      alignment: Alignment.topCenter,
                                      child: Text('同意并继续')))),

                        ],
                      )
                    ],
                  ),
                ),
              ],
            ),
          ),
        ));
  }
}
