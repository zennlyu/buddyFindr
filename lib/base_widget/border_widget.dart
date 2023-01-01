import 'package:followcat/common/f_color.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class BorderWidget extends StatefulWidget {
  final Widget child;
  final double height;
  final EdgeInsetsGeometry margin;
  final double width;
  final BoxDecoration decoration;
  BorderWidget(
      {@required this.child,
      this.margin,
      this.width,
      this.height,
      this.decoration});

  @override
  _BorderWidgetState createState() => _BorderWidgetState();
}

class _BorderWidgetState extends State<BorderWidget> {
  @override
  Widget build(BuildContext context) {
    return Container(
      width: widget.width,
      decoration: widget.decoration ??
          BoxDecoration(
              borderRadius: BorderRadius.circular(3),
              border: Border.all(color: FColor.border, width: 0.5),
              color: FColor.borderBg),
      margin: widget.margin ?? EdgeInsets.only(left: 36.w, right: 36.w),
      height: widget.height ?? 36.w,

      alignment: Alignment.centerLeft,
      child: widget.child,
    );
  }
}
