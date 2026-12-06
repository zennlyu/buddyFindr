import 'package:cached_network_image/cached_network_image.dart';
import 'package:followcat/util/f_util.dart';

import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

class FSvgImage extends StatelessWidget {
  final String name;
  final double? width;
  final double? height;
  final Color? color;
  final double radius;
  final String? url;

  const FSvgImage(this.name,
      {super.key,
      this.width,
      this.height,
      this.color,
      this.radius = 0,
      this.url});

  @override
  Widget build(BuildContext context) {
    return Container(
        width: width,
        height: height,
        alignment: Alignment.center,
        child: ClipRRect(
            borderRadius: BorderRadius.circular(radius), //弧度
            child: url != null && FUtil.isNotEmptyString(url!)
                ? NetWorkImgView(url!,
                    width: width,
                    height: height,
                    color: color,
                    fit: BoxFit.fill)
                : SvgPicture.asset(name,
                    width: width,
                    height: height,
                    colorFilter: color == null
                        ? null
                        : ColorFilter.mode(color!, BlendMode.srcIn),
                    fit: BoxFit.fill)));
  }
}

class FImage extends StatelessWidget {
  final String name;
  final double? width;
  final double? height;
  final Color? color;
  final double radius;
  final String? url;
  final BoxFit fit;

  const FImage(this.name,
      {super.key,
      this.width,
      this.fit = BoxFit.fill,
      this.height,
      this.color,
      this.radius = 0,
      this.url});

  @override
  Widget build(BuildContext context) {
    return Container(
        width: width,
        height: height,
        alignment: Alignment.center,
        child: ClipRRect(
            borderRadius: BorderRadius.circular(radius), //弧度
            child: FUtil.isNotEmptyString(url ?? '')
                ? (url?.endsWith(".svg") ?? false)
                    ? netSvgImgView(url!,
                        fit: fit, width: width, height: height, color: color)
                    : NetWorkImgView(url!,
                        fit: fit, width: width, height: height, color: color)
                : Image.asset(name,
                    width: width,
                    height: height,
                    color: color,
                    fit: BoxFit.fill)));
  }
}

Widget netSvgImgView(String url,
    {String placeholderImg = 'assets/icons_v2.1/placeholder_image.png',
    String resize = '', //oss图片压缩
    BoxFit fit = BoxFit.cover, //oss图片压缩
    double? height,
    double? width,
    Color? color,
    PlaceholderWidgetBuilder? placeholder,
    LoadingErrorWidgetBuilder? errorWidget,
    bool showErr = true}) {
  if (url.endsWith(".svg")) return const SizedBox();
  // assets/avt/official/cat_shadow/1/1D4.svg
  // 'assets/icons/pair.gif'gif
  if (url.contains("/res/avt/")) {
    List imageUrlArray = url.split("/res/");
    String svgPath = "assets/${imageUrlArray.last}";
    svgPath = svgPath.replaceAll(".svg", ".png");

    // AppLog.d("===========>"+svgPath);
    var svg =
        Image.asset(svgPath, width: width, height: height, fit: BoxFit.cover);

    return svg;
  }
  return SvgPicture.network(
    url,
    width: width,
    height: height,
    colorFilter:
        color == null ? null : ColorFilter.mode(color, BlendMode.srcIn),
    placeholderBuilder: (BuildContext context) => Image.asset(placeholderImg,
        width: width, height: height, fit: BoxFit.cover),
  );
}

//网络图片加载
// ignore: non_constant_identifier_names
Widget NetWorkImgView(String imgUrl,
    {String placeholderImg = 'assets/icons_v2.1/placeholder_image.png',
    String resize = '', //oss图片压缩
    BoxFit fit = BoxFit.cover,
    double? height,
    double? width,
    Color? color,
    PlaceholderWidgetBuilder? placeholder,
    LoadingErrorWidgetBuilder? errorWidget,
    bool showErr = true}) {
  //网络图片路径不正确
  if (imgUrl.startsWith('http')) {
    return Image.asset(placeholderImg,
        width: width, height: height, fit: BoxFit.cover);
  }

  return CachedNetworkImage(
    height: height,
    width: width,
    imageUrl: imgUrl,
    fit: fit,
    color: color,
    // httpHeaders: const {'Referer': refererUrl},
    fadeOutDuration: const Duration(milliseconds: 0),
    fadeInDuration: const Duration(milliseconds: 0),
    placeholderFadeInDuration: const Duration(milliseconds: 0),
    placeholder: placeholder ??
        (context, url) => Image.asset(placeholderImg,
            width: width, height: height, fit: BoxFit.cover),
    errorWidget: errorWidget ??
        (context, url, error) => showErr
            ? Image.asset(placeholderImg,
                width: width, height: height, fit: BoxFit.cover)
            : SizedBox(width: width, height: height),
  );
}
