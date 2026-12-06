import 'dart:typed_data';
import 'dart:ui';

import 'package:followcat/base_widget/f_image.dart';
import 'package:followcat/model/collar_info.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:followcat/core/app_log.dart';

class VoiceCatInfo extends StatefulWidget {
  final Function? getBitmapImage;
  final CollarInfo? info;

  const VoiceCatInfo({Key? key, this.getBitmapImage, this.info})
      : super(key: key);

  @override
  _VoiceCatInfoState createState() => _VoiceCatInfoState();
}

class _VoiceCatInfoState extends State<VoiceCatInfo> {
  final markerKey = GlobalKey();
  late Widget image;
  void initState() {
    super.initState();

    image = FImage('assets/icons/cat.png',
        url: widget.info?.avt, radius: 100, width: 60, height: 60);
    WidgetsBinding.instance.addPostFrameCallback((_) => getUint8List(markerKey)
        .then((markerBitmap) => widget.getBitmapImage?.call(markerBitmap)));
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
        width: 160,
        height: 160,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
                decoration: BoxDecoration(
                    border: Border.all(color: Colors.blueAccent, width: 2),
                    borderRadius: BorderRadius.circular(1000)),
                margin: const EdgeInsets.all(10),
                child: Container(
                    decoration: BoxDecoration(
                        border: Border.all(color: Colors.blueAccent, width: 3),
                        borderRadius: BorderRadius.circular(1000)),
                    margin: const EdgeInsets.all(10),
                    child: Container(
                      decoration: BoxDecoration(
                          border:
                              Border.all(color: Colors.blueAccent, width: 4),
                          borderRadius: BorderRadius.circular(1000)),
                      margin: const EdgeInsets.all(10),
                      child: Container(
                        decoration: BoxDecoration(
                            border:
                                Border.all(color: Colors.blueAccent, width: 1),
                            borderRadius: BorderRadius.circular(1000)),
                        margin: const EdgeInsets.all(10),
                        child: image,
                      ),
                    )))
          ],
        ),
      ),
    );
  }
}
