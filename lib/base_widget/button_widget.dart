import 'package:followcat/common/f_color.dart';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class ButtonWidget extends StatefulWidget {
  final Widget child;
  final String title;
  final EdgeInsetsGeometry margin;
  final GestureTapCallback onTap;
  final double radius;
  final double height;
  final Color color;
  final TextStyle style;
  final bool showShadow;

  ButtonWidget(
      {this.child,
      this.margin,
      this.showShadow = true,
      this.onTap,
      this.title,
      this.radius,
      this.height,
      this.color,
      this.style});

  @override
  _ButtonWidgetState createState() => _ButtonWidgetState();
}

class _ButtonWidgetState extends State<ButtonWidget> {
  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: widget.onTap,
      behavior: HitTestBehavior.opaque,
      child: Container(
        decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(widget.radius ?? 3.w),
            color: widget.color ?? FColor.primeColor,
            boxShadow: widget.showShadow
                ? [
                    BoxShadow(
                        blurRadius: 10,
                        offset: Offset.zero,
                        color: FColor.colorBlue108.withOpacity(0.3))
                  ]
                : []),
        margin: widget.margin ?? EdgeInsets.only(left: 36.w, right: 36.w),
        height: widget.height ?? 36.w,
        alignment: Alignment.center,
        child: widget.child ??
            Text(widget.title ?? "",
                style:
                    widget.style ?? FStyle.getBTS(18.sp, color: Colors.white)),
      ),
    );
  }
}
