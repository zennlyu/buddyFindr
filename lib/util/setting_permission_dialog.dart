import 'package:flutter/material.dart';

import 'package:permission_handler/permission_handler.dart';

class SettingPermission extends StatefulWidget {
  final String title;
  SettingPermission({this.title});
  static show({@required BuildContext context,@required String title}) {
    showDialog(
        context: context,
        barrierDismissible: false,
        builder: (context) {
          return Dialog(
            child: SettingPermission(
              title: title,
            ),
            clipBehavior: Clip.antiAlias,
          );
        });
  }
  @override
  State<StatefulWidget> createState() => _SettingPermission();
}

class _SettingPermission extends State<SettingPermission> {
  @override
  Widget build(BuildContext context) {
    return Container(
      height: 190,
      width: 300,
      child: Column(children: [
        Expanded(
            child: Container(
          alignment: Alignment.center,
          padding: EdgeInsets.all(20),
          child: Text(widget.title,
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 18, color: Colors.black, fontWeight: FontWeight.w500)),
        )),
        Container(
            padding: EdgeInsets.symmetric(horizontal: 30, vertical: 10),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _buttonWidget('取消', () {
                  Navigator.pop(context);
                }, isOutline: true),
                _buttonWidget("去设置", () {
                  Navigator.pop(context);
                  openAppSettings();
                }),
              ],
            ))
      ]),
    );
  }

  Widget _buttonWidget(String title, Function onTop, {bool isOutline = false}) {
    return Container();
    //return SimpleButtonWidget(title: title, onTop: onTop, buttonType: isOutline ? ButtonType.outline : ButtonType.flat);
  }
}
