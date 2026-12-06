import 'dart:typed_data';
import 'dart:ui';

import 'package:followcat/base_widget/f_image.dart';
import 'package:followcat/model/collar_info.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:followcat/core/app_log.dart';

class CatInfo extends StatefulWidget {
  final Function? getBitmapImage;
  final CollarInfo? info;
  const CatInfo({Key? key, this.getBitmapImage, this.info}) : super(key: key);

  @override
  _CatInfoState createState() => _CatInfoState();
}

class _CatInfoState extends State<CatInfo> {
  final markerKey = GlobalKey();
  late Widget image;
  void initState() {
    super.initState();

    image = FImage('assets/icons/cat.png',
        url: widget.info?.avt, radius: 100, width: 60, height: 60);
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
    var image = await boundary!.toImage(pixelRatio: 2.0);
    ByteData? byteData = await image.toByteData(format: ImageByteFormat.png);
    AppLog.d('byteData = ${byteData?.lengthInBytes}');
    return byteData!.buffer.asUint8List();
  }

  @override
  Widget build(BuildContext context) {
    return RepaintBoundary(
      key: markerKey,
      child: Container(
        width: 150,
        height: 150,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              decoration: BoxDecoration(
                  border: Border.all(color: const Color(0xaaCCCCFF), width: 30),
                  borderRadius: BorderRadius.circular(100)),
              child: Container(
                decoration: BoxDecoration(
                    border: Border.all(color: Colors.blueAccent, width: 3),
                    borderRadius: BorderRadius.circular(100)),
                child: image,
              ),
            )
          ],
        ),
      ),
    );
  }
}
