import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../base_widget/border_widget.dart';
import '../../../base_widget/button_widget.dart';
import '../../../common/f_color.dart';
import '../../../base_widget/popup_window.dart';

class SetPetStateBottomSheet {
  static void show(BuildContext context, Function callBack) {
    PopupWindow.showSheet(
        context,
        (pop) => Container(
              margin: const EdgeInsets.symmetric(horizontal: 38),
              width: double.infinity,
              decoration: BoxDecoration(
                  color: FColor.white, borderRadius: BorderRadius.circular(20)),
              height: 180,
              child: SetPetState(callBack),
            ));
  }
}

class SetPetState extends StatefulWidget {
  final Function callbackT;

  const SetPetState(this.callbackT, {Key? key}) : super(key: key);

  @override
  State<SetPetState> createState() => _SetPetStateState();
}

class _SetPetStateState extends State<SetPetState> {
  String value = '';

  @override
  Widget build(BuildContext context) {
    return Container(
        margin: const EdgeInsets.only(left: 20, right: 20, top: 20, bottom: 20),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Text("Edit Bubble",
                textAlign: TextAlign.center,
                style: FStyle.getBTS(
                  14,
                )),
            Container(
                height: 40,
                margin: const EdgeInsets.only(top: 10),
                child: BorderWidget(
                    margin: EdgeInsets.only(left: 20.w, right: 20.w),
                    decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(20),
                        color: FColor.colorGrayF2F2F2),
                    child: TextField(
                      onSubmitted: (v) {
                        widget.callbackT(value);
                        Navigator.of(context).pop();
                      },
                      onChanged: (v) {
                        value = v;
                      },
                      controller: TextEditingController(),
                      textAlign: TextAlign.left,
                      style: FStyle.getBTS(14.sp),
                      decoration: InputDecoration(
                        border: InputBorder.none,
                        focusedBorder: InputBorder.none,
                        enabledBorder: InputBorder.none,
                        contentPadding:
                            const EdgeInsets.only(bottom: 10, left: 15),
                        hintStyle: FStyle.getHTS(14.sp),
                        hintText: 'Please Enter',
                      ),
                    ))),
            const SizedBox(
              height: 15,
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                SizedBox(
                  width: 100,
                  child: ButtonWidget(
                      onTap: () {
                        Navigator.of(context).pop();
                      },
                      radius: 30,
                      margin: EdgeInsets.zero,
                      color: FColor.colorBlue6C8AF4,
                      child: Container(
                        alignment: Alignment.center,
                        height: 30,
                        width: 100,
                        child: Text("Cancel",
                            style: FStyle.getBTS(12, color: FColor.white)),
                      )),
                ),
                SizedBox(
                  width: 100,
                  child: ButtonWidget(
                      onTap: () {
                        widget.callbackT(value);
                        Navigator.of(context).pop();
                      },
                      radius: 30,
                      margin: EdgeInsets.zero,
                      color: FColor.colorBlue6C8AF4,
                      child: Container(
                        alignment: Alignment.center,
                        height: 30,
                        width: 100,
                        child: Text("Back",
                            style: FStyle.getBTS(12, color: FColor.white)),
                      )),
                ),
              ],
            )
          ],
        ));
  }
}
