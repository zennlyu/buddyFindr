import 'dart:typed_data';
import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';

import '../../base_widget/f_image.dart';
import '../../common/f_color.dart';
import 'package:followcat/core/app_log.dart';

class StartMark extends StatefulWidget {
  final Function? getBitmapImage;
  final String? date;
  final String? image;

  const StartMark({Key? key, this.getBitmapImage, this.date, this.image})
      : super(key: key);

  @override
  _StartMarkState createState() => _StartMarkState();
}

class _StartMarkState extends State<StartMark> {
  final markerKey = GlobalKey();
  late Widget image;

  void initState() {
    super.initState();
    if (widget.image?.isNotEmpty == true) {
      image = FImage(
        '',
        url: widget.image,
        radius: 0,
        width: 60,
        height: 60,
        // color: Colors.blue,
        fit: BoxFit.fill,
      );
    } else {
      image = const Stack(
        children: [
          Align(
            alignment: AlignmentDirectional.center,
            child: CircleAvatar(
              radius: 12,
              backgroundColor: FColor.white,
            ),
          ),
          Align(
            alignment: AlignmentDirectional.center,
            child: CircleAvatar(
              radius: 10,
              backgroundColor: FColor.colorBlue6C8AF4,
            ),
          ),
        ],
      );
    }
    WidgetsBinding.instance.addPostFrameCallback((timeStamp) {
      Future.delayed(const Duration(milliseconds: 80), () {
        getUint8List(markerKey)
            .then((markerBitmap) => widget.getBitmapImage?.call(markerBitmap));
      });
    });
  }

  Future<Uint8List> getUint8List(GlobalKey markerKey) async {
    RenderRepaintBoundary? boundary =
        markerKey.currentContext?.findRenderObject() as RenderRepaintBoundary?;
    var image = await boundary!.toImage(pixelRatio: 2.8);
    ByteData? byteData = await image.toByteData(format: ImageByteFormat.png);
    AppLog.d('byteData = ${byteData?.lengthInBytes}');
    return byteData!.buffer.asUint8List();
  }

  @override
  Widget build(BuildContext context) {
    bool isStyle = widget.image?.isNotEmpty == true;
    return RepaintBoundary(
      key: markerKey,
      child: Container(
        // color: Colors.red,
        child: Stack(
          alignment: Alignment.center,
          children: [
            Container(
              margin: const EdgeInsets.only(top: 30),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(100),
                child: Container(
                  width: 60,
                  height: 60,
                  child: image,
                ),
              ),
            ),
            Container(
              // height: 40,
              padding: const EdgeInsets.fromLTRB(10, 5, 10, 5),
              margin: const EdgeInsets.only(bottom: 40),
              constraints: const BoxConstraints(minWidth: 60),
              decoration: BoxDecoration(
                color:
                    isStyle ? FColor.colorBlue6C7AF4 : FColor.colorBlueE9ECFF,
                borderRadius: const BorderRadius.all(Radius.circular(30)),
                boxShadow: const [
                  BoxShadow(
                      color: Color(0x25434560),
                      offset: Offset(1, 1), //阴影y轴偏移量
                      blurRadius: 10, //阴影模糊程度
                      spreadRadius: 1 //阴影扩散程度
                      ),
                ],
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  FSvgImage(
                    'assets/icons_v2.1/time.svg',
                    width: 10,
                    height: 10,
                    color: isStyle ? FColor.white : FColor.colorBlue6C8AF4,
                  ),
                  Text(
                    widget.date!,
                    textAlign: TextAlign.center,
                    style: FStyle.getBTS(
                      12,
                      color: isStyle ? FColor.white : FColor.colorBlue6C8AF4,
                    ),
                  )
                ],
              ),
            ),
            Container(
              margin: const EdgeInsets.only(bottom: 10),
              child: FSvgImage(
                'assets/icons_v2.1/chatBottom.svg',
                width: 16,
                height: 12,
                color:
                    isStyle ? FColor.colorBlue6C7AF4 : FColor.colorBlueE9ECFF,
              ),
            )
          ],
        ),
      ),
    );
  }
}
