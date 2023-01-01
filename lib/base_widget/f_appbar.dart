import 'package:followcat/base_widget/f_image.dart';
import 'package:followcat/common/f_color.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// 公共的AppBar
class FAppBar extends StatefulWidget implements PreferredSizeWidget {
  /// 返回的动作，默认是返回，如果实现了要在方法里pop
  final VoidCallback backAction;

  /// 背景颜色，默认为 Colors.white
  final Color backgroundColor;

  /// 标题
  final String title;

  /// 字体颜色和返回按钮icon的颜色，默认为ColorHelper.gBlackColor - #191919
  final Color color;

  /// 标题字体的权重，默认为 FontWeight.w500
  final FontWeight fontWeight;

  /// 状态栏字体的白色或黑色 Brightness.light-字体黑色，Brightness.dark-字体白色
  /// 默认为 Brightness.light
  final Brightness brightness;

  /// 下横线
  final double elevation;

  ///action
  final List<Widget> actions;
  final Widget leading;
  final bool needLeading;
  final Widget titleWidget;
  FAppBar({
    this.title,
    this.elevation,
    this.backAction,
    this.backgroundColor,
    this.color,
    this.fontWeight,
    this.brightness,
    this.actions,
    this.leading,
    this.needLeading = true,
    this.titleWidget
  });

  @override
  _FAppBarState createState() => _FAppBarState();

  @override
  Size get preferredSize => Size.fromHeight(56.0);
}

class _FAppBarState extends State<FAppBar> {
  @override
  Widget build(BuildContext context) {
    return AppBar(
      title: widget.titleWidget ??
          TitleText(
              titleContent: widget.title,
              titleColor: widget.color,
              titleFontWeight: widget.fontWeight),
      elevation: 0,
      leading: widget.needLeading
          ? new IconButton(
              icon: widget.leading ?? FSvgImage('assets/icons_v2.1/back.svg'),
              color: widget.color == null ? Colors.white : widget.color,
              onPressed: () {
                if (widget.backAction != null) {
                  widget.backAction();
                } else {
                  Navigator.of(context).pop();
                }
              },
            )
          : Container(width: 0),
      brightness:
          widget.brightness == null ? Brightness.light : widget.brightness,

      /// 为了适配安卓标题居中
      centerTitle: true,
      backgroundColor: widget.backgroundColor == null
          ? Colors.white
          : widget.backgroundColor,
      iconTheme: IconThemeData(),
      actions: widget.actions,
    );
  }
}

class TitleText extends StatelessWidget {
  final String titleContent;
  //默认标准黑色
  final Color titleColor;
  //默认标准粗体
  final FontWeight titleFontWeight;

  TitleText({this.titleContent, this.titleColor, this.titleFontWeight});

  @override
  Widget build(BuildContext context) {
    return Text(
      titleContent ?? "",
      maxLines: 1,
      style: FStyle.getBTS(18.sp),
    );
  }
}

class NavBackItem extends StatefulWidget {
  final VoidCallback backAction;
  final String navTitle;
  final Widget rightChild;
  NavBackItem({
    this.backAction,
    this.navTitle,
    this.rightChild
  });
  @override
  State<NavBackItem> createState() => _NavBackItemState();
}

class _NavBackItemState extends State<NavBackItem> {
  @override
  Widget build(BuildContext context) {
    return Container(
        margin: EdgeInsets.only(top: 30),
        // color: Colors.red,
        height: 45,
        child: Stack(
          children: [
            Positioned(
              left: 0,
              child: IconButton(
                icon: FSvgImage(
                  'assets/icons_v2.1/back.svg',
                  width: 45,
                  height: 45,
                ),
                color: Colors.white,
                onPressed: () {
                  if (widget.backAction != null) {
                    widget.backAction();
                  } else {
                    Navigator.of(context).pop();
                  }
                },
              ),
            ),
            Align(
              child: widget.navTitle != null
                  ? Text(
                widget.navTitle,
                textAlign: TextAlign.center,
                style: FStyle.getHTS(18,
                    color: Colors.black, fontWeight: FontWeight.bold),
              )
                  : SizedBox(),
            ),
            Positioned(
              right: 0,
              child: widget.rightChild ?? SizedBox(),
            ),
         ]
        ));
  }
}

class BottomLine extends StatefulWidget {
  final EdgeInsetsGeometry margin;
  BottomLine({this.margin});

  @override
  State<BottomLine> createState() => _BottomLineState();
}

class _BottomLineState extends State<BottomLine> {
  @override
  Widget build(BuildContext context) {
    return Container(
      margin: widget.margin ?? EdgeInsets.only(left: 0, right: 0),

      height: 1,
      color: FColor.colorGrayE6E6E6,
    );
  }
}