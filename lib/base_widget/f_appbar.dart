import 'package:followcat/base_widget/f_image.dart';
import 'package:followcat/common/f_color.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// 公共的AppBar
class FAppBar extends StatefulWidget implements PreferredSizeWidget {
  /// 返回的动作，默认是返回，如果实现了要在方法里pop
  final VoidCallback? backAction;

  /// 背景颜色，默认为 FColor.white
  final Color? backgroundColor;

  /// 标题
  final String? title;

  /// 字体颜色和返回按钮icon的颜色，默认为ColorHelper.gBlackColor - #191919
  final Color? color;

  /// 标题字体的权重，默认为 FontWeight.w500
  final FontWeight? fontWeight;

  /// 状态栏字体的白色或黑色 Brightness.light-字体黑色，Brightness.dark-字体白色
  /// 默认为 Brightness.light
  final Brightness? brightness;

  /// 下横线
  final double? elevation;

  ///action
  final List<Widget>? actions;
  final Widget? leading;
  final bool needLeading;
  final Widget? titleWidget;
  const FAppBar(
      {super.key,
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
      this.titleWidget});

  @override
  State<FAppBar> createState() => _FAppBarState();

  @override
  Size get preferredSize => const Size.fromHeight(56.0);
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
          ? IconButton(
              icon: widget.leading ??
                  const FSvgImage('assets/icons_v2.1/back.svg'),
              color: widget.color,
              onPressed: () {
                widget.backAction?.call();
              },
            )
          : Container(width: 0),
      systemOverlayStyle: widget.brightness == Brightness.dark
          ? SystemUiOverlayStyle.light
          : SystemUiOverlayStyle.dark,

      /// 为了适配安卓标题居中
      centerTitle: true,
      backgroundColor: widget.backgroundColor,
      iconTheme: const IconThemeData(),
      actions: widget.actions,
    );
  }
}

class TitleText extends StatelessWidget {
  final String? titleContent;
  //默认标准黑色
  final Color? titleColor;
  //默认标准粗体
  final FontWeight? titleFontWeight;

  const TitleText(
      {super.key, this.titleContent, this.titleColor, this.titleFontWeight});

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
  final VoidCallback? backAction;
  final String? navTitle;
  final Widget? rightChild;
  const NavBackItem(
      {super.key, this.backAction, this.navTitle, this.rightChild});
  @override
  State<NavBackItem> createState() => _NavBackItemState();
}

class _NavBackItemState extends State<NavBackItem> {
  @override
  Widget build(BuildContext context) {
    return Container(
        margin: const EdgeInsets.only(top: 30),
        // color: Colors.red,
        height: 45,
        child: Stack(children: [
          Positioned(
            left: 0,
            child: IconButton(
              icon: const FSvgImage(
                'assets/icons_v2.1/back.svg',
                width: 45,
                height: 45,
              ),
              color: FColor.white,
              onPressed: () {
                widget.backAction?.call();
              },
            ),
          ),
          Align(
            child: Text(
              widget.navTitle!,
              textAlign: TextAlign.center,
              style: FStyle.getHTS(18,
                  color: FColor.black, fontWeight: FontWeight.bold),
            ),
          ),
          Positioned(
            right: 0,
            child: widget.rightChild ?? const SizedBox(),
          ),
        ]));
  }
}

class BottomLine extends StatefulWidget {
  final EdgeInsetsGeometry? margin;
  const BottomLine({super.key, this.margin});

  @override
  State<BottomLine> createState() => _BottomLineState();
}

class _BottomLineState extends State<BottomLine> {
  @override
  Widget build(BuildContext context) {
    return Container(
      margin: widget.margin ?? const EdgeInsets.only(left: 0, right: 0),
      height: 1,
      color: FColor.colorGrayE6E6E6,
    );
  }
}
