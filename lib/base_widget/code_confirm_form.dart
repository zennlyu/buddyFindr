import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:followcat/common/f_color.dart';

import 'border_widget.dart';
import 'button_widget.dart';

/// Shared "enter the code we emailed you" step for destructive flows.
/// The three delete/reset sheets keep their own copy and actions; only this
/// form (code field, resend affordance, confirm/cancel buttons) is shared.
class CodeConfirmForm extends StatelessWidget {
  const CodeConfirmForm({
    super.key,
    required this.message,
    required this.controller,
    required this.sendText,
    required this.canSendCode,
    required this.onCodeChanged,
    required this.onSubmitted,
    required this.onSendCode,
    required this.onConfirm,
    required this.onCancel,
    this.margin =
        const EdgeInsets.only(left: 20, right: 20, top: 20, bottom: 15),
    this.inputTop = 15,
  });

  final String message;
  final TextEditingController controller;
  final ValueListenable<String> sendText;
  final bool Function() canSendCode;
  final ValueChanged<String> onCodeChanged;
  final VoidCallback onSubmitted;
  final VoidCallback onSendCode;
  final VoidCallback onConfirm;
  final VoidCallback onCancel;
  final EdgeInsetsGeometry margin;
  final double inputTop;

  @override
  Widget build(BuildContext context) {
    return Container(
        margin: margin,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Text(message,
                textAlign: TextAlign.center,
                style: FStyle.getBTS(14, color: FColor.colorGray808080)),
            Container(
                height: 40,
                margin: EdgeInsets.only(top: inputTop),
                child: BorderWidget(
                    margin: EdgeInsets.only(left: 20.w, right: 20.w),
                    decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(20),
                        color: FColor.colorGrayF2F2F2),
                    child: Row(
                      children: [
                        Expanded(
                            child: TextField(
                          keyboardType: TextInputType.number,
                          onSubmitted: (_) => onSubmitted(),
                          onChanged: onCodeChanged,
                          controller: controller,
                          textAlign: TextAlign.left,
                          style: FStyle.getBTS(14.sp),
                          decoration: InputDecoration(
                            border: InputBorder.none,
                            focusedBorder: InputBorder.none,
                            enabledBorder: InputBorder.none,
                            contentPadding:
                                const EdgeInsets.only(bottom: 10, left: 15),
                            hintStyle: FStyle.getHTS(14.sp),
                            hintText: 'Code',
                          ),
                        )),
                        GestureDetector(
                          behavior: HitTestBehavior.opaque,
                          onTap: onSendCode,
                          child: Container(
                            padding: const EdgeInsets.only(left: 20, right: 10),
                            width: 70,
                            alignment: Alignment.center,
                            child: ValueListenableBuilder<String>(
                                valueListenable: sendText,
                                builder: (_, value, __) => Text(value,
                                    style: FStyle.getBTS(14.sp,
                                        color: canSendCode()
                                            ? FColor.colorBlue4D5DFA
                                            : FColor.colorGrayB2B2B2))),
                          ),
                        )
                      ],
                    ))),
            const SizedBox(height: 15),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                Expanded(
                    child: ButtonWidget(
                        onTap: onConfirm,
                        radius: 30,
                        margin: EdgeInsets.zero,
                        color: FColor.colorBlueE9ECFF,
                        showShadow: false,
                        child: Container(
                          alignment: Alignment.center,
                          height: 30,
                          child: Text("Remove",
                              style: FStyle.getBTS(12, color: FColor.danger)),
                        ))),
                const SizedBox(width: 20),
                Expanded(
                  child: ButtonWidget(
                      onTap: onCancel,
                      radius: 30,
                      margin: EdgeInsets.zero,
                      color: FColor.colorBlue6C8AF4,
                      child: Container(
                          alignment: Alignment.center,
                          height: 30,
                          child: Text(
                            "Back",
                            style: FStyle.getBTS(12, color: FColor.white),
                          ))),
                )
              ],
            )
          ],
        ));
  }
}
