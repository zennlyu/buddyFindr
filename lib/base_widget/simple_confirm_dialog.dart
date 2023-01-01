import 'package:followcat/common/f_color.dart';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

class SimpleConfirmDialog extends StatefulWidget {
  final double width;
  final String title;
  final String content;
  final Function onOK;
  final String okButtonString;
  final Function onCancel;
  final String cancelButtonString;
  final bool needCancel;
  static show(
      {@required BuildContext context,
      double width,
      String title,
      @required String content,
      Function onOK,
      String okButtonString,
      Function onCancel,
      String cancelButtonString,
      bool needCancel = true}) {
    showDialog(
        context: context,
        builder: (BuildContext context) => Dialog(
              child: SimpleConfirmDialog(
                  width: width,
                  title: title,
                  content: content,
                  onOK: onOK,
                  okButtonString: okButtonString,
                  cancelButtonString: cancelButtonString,
                  onCancel: onCancel,
                  needCancel: needCancel),
            ));
  }

  SimpleConfirmDialog(
      {@required this.width,
      @required this.title,
      @required this.content,
      this.onOK,
      this.okButtonString,
      this.onCancel,
      this.cancelButtonString,
      this.needCancel = true});

  @override
  State<StatefulWidget> createState() => _SimpleConfirmState();
}

class _SimpleConfirmState extends State<SimpleConfirmDialog> {
  @override
  Widget build(BuildContext context) {
    return Container(
      width: widget.width ?? 200,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          if (widget.title != null)
            Container(
                padding: EdgeInsetsDirectional.only(top: 20, start: 20),
                alignment: Alignment.center,
                child: Text(
                  widget.title,
                  textScaleFactor: 1,
                  style: FStyle.getBTS(20.sp),
                )),
          Container(
            alignment: AlignmentDirectional.center,
            margin: EdgeInsetsDirectional.only(
              start: 20,
              end: 20,
              top: 20,
            ),
            child: Text(
              widget.content,
              textScaleFactor: 1,
              style: TextStyle(fontSize: 14),
            ),
          ),
          SizedBox(
            height: 20,
          ),
          Divider(
            thickness: 1,
            height: 1,
            color: FColor.dividerGray,
          ),
          widget.needCancel
              ? Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: <Widget>[
                    Expanded(
                      flex: 1,
                      child: GestureDetector(
                        behavior: HitTestBehavior.opaque,
                        onTap: () {
                          Get.back();
                          widget.onOK?.call();
                        },
                        child: Container(
                          alignment: Alignment.center,
                          height: 45,
                          width: double.infinity,
                          child: Text(
                            widget.okButtonString ?? 'Yes',
                            textScaleFactor: 1,
                            style:
                                FStyle.getBTS(20.sp, color: FColor.textClick),

                          ),
                        ),
                      ),
                    ),
                    Container(
                      height: 45,
                      width: 1,
                      color: FColor.dividerGray,
                    ),
                    Expanded(
                      flex: 1,
                      child: GestureDetector(
                        behavior: HitTestBehavior.opaque,
                        onTap: () {
                          Get.back();
                          widget.onCancel?.call();
                        },
                        child: Container(
                          alignment: Alignment.center,
                          height: 45,
                          width: double.infinity,
                          child: Text(
                            widget.cancelButtonString ?? 'No',
                            style:
                                FStyle.getBTS(20.sp, color: FColor.textClick),

                          ),
                        ),
                      ),
                    ),
                  ],
                )
              : GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () {
                    Get.back();
                    widget.onOK?.call();
                  },
                  child: Container(
                    alignment: Alignment.center,
                    height: 45,
                    width: double.infinity,
                    child: Text(
                      widget.okButtonString ?? 'Yes',
                      textScaleFactor: 1,
                      style: FStyle.getBTS(20.sp, color: FColor.textClick),
                    ),
                  ),
                ),
        ],
      ),
    );
  }
}
