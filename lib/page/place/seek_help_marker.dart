import 'dart:typed_data';
import 'dart:ui';
import 'package:followcat/base_widget/f_image.dart';
import 'package:followcat/data/user_data.dart';
import 'package:followcat/model/collar_info.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

import '../../common/f_color.dart';
import '../../model/lost_pet_gps_info.dart';
import '../../util/f_util.dart';

class SeekHelpMarker extends StatefulWidget {
  final Function getBitmapImage;
  final LostPetGpsInfo info;
  final bool isSelect;

  SeekHelpMarker({
    Key key,
    this.getBitmapImage,
    this.info,
    this.isSelect = false,
  }) : super(key: key);

  @override
  _SeekHelpMarkerState createState() => _SeekHelpMarkerState();
}

class _SeekHelpMarkerState extends State<SeekHelpMarker> {
  final markerKey = GlobalKey();
  Widget image;

  void initState() {
    super.initState();
    image = FImage(
      '',
      url: widget.info.avt,
      height: 60,
      width: 60,
      fit: BoxFit.fill,
    );


    WidgetsBinding.instance.addPostFrameCallback((timeStamp) {
      Future.delayed(const Duration(milliseconds: 80), () {
        getUint8List(markerKey)
            .then((markerBitmap) => widget.getBitmapImage(markerBitmap));
      });
    });
  }

  Future<Uint8List> getUint8List(GlobalKey markerKey) async {
    RenderRepaintBoundary boundary =
        markerKey.currentContext.findRenderObject();
    var image = await boundary.toImage(pixelRatio: 2.8);
    ByteData byteData = await image.toByteData(format: ImageByteFormat.png);
    print('byteData = ${byteData.lengthInBytes}');
    return byteData.buffer.asUint8List();
  }

  @override
  Widget build(BuildContext context) {
    return RepaintBoundary(
      key: markerKey,
      child: Container(
        // color: Colors.red,
        child: Stack(
  alignment: Alignment.center,
          children: [
            Container(
              margin: EdgeInsets.only(top: widget.info.family ==2? 40: 30),
              child:
              ClipRRect(
                borderRadius: BorderRadius.circular(100),
                child: Container(
                  // color: Colors.black,
                  width: 60,
                  height: 60,
                  child: image,
                ),
              ),
            ),
            Container(
              margin: EdgeInsets.only(bottom: 40),
                padding: EdgeInsets.fromLTRB(10, 5, 10, 5),
                // constraints: BoxConstraints(minWidth: 130),
                decoration: BoxDecoration(
                  color: FColor.colorYellowFDBE1E,
                  borderRadius: BorderRadius.all(Radius.circular(30)),
                  boxShadow: [
                    BoxShadow(
                        color: Color(0x25434560),
                        offset: Offset(1, 1), //阴影y轴偏移量
                        blurRadius: 10, //阴影模糊程度
                        spreadRadius: 1 //阴影扩散程度
                        ),
                  ],
                ),
                child: Text(
                  widget.info.reward > 0
                      ? "Rewards ${"\$" + FUtil.rewardShow(widget.info.reward)}"
                      : widget.info.title,
                  textAlign: TextAlign.center,
                  style: FStyle.getBTS(12, color: Colors.white),
                )),
            Container(
              margin: EdgeInsets.only(bottom: 10),
              child:   FSvgImage(
                'assets/icons_v2.1/chatBottom.svg',
                width: 16,
                height: 12,
                color:  FColor.colorYellowFDBE1E,
              ),)
          ,
          ],
        ),
      ),
    );
  }
}
