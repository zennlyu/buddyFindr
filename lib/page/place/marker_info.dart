import 'dart:typed_data';
import 'dart:ui';

import 'package:flutter_svg/svg.dart';

import '../../base_widget/f_image.dart';
import '../../common/f_color.dart';
import '../../data/user_data.dart';
import '../../model/collar_info.dart';
import '../../model/gps_info.dart';
import '../../util/f_util.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

import '../../base_widget/water_ripple.dart';
import '../../model/gps_info.dart';

class MarkerInfo extends StatefulWidget {
  final Function getBitmapImage;
  final GPSInfo info;
  final bool isChat;
  final bool isSearch;
  final bool isHospital;
  final bool isSelect;

  MarkerInfo(
      {Key key,
      this.getBitmapImage,
      this.info,
      this.isChat = false,
      this.isSelect = false,
      this.isSearch,
      this.isHospital})
      : super(key: key);

  @override
  _MarkerInfoState createState() => _MarkerInfoState();
}

class _MarkerInfoState extends State<MarkerInfo> {
  final markerKey = GlobalKey();
  Widget image;

  void initState() {
    super.initState();
    image = FImage(
      '',
      url: widget.info.pet.avt,
      radius: 0,
      width: 60,
      height: 60,
      // color: Colors.blue,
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
    CollarInfo collarInfo = UserData().collarList.firstWhere(
        (element) => element.petId == widget.info.pet.petId,
        orElse: () => null);
    bool isNotVisible = false; //不可见
    print(
        'MarkerInfo ${widget.info.pet.petId == UserData().defaultPetInfo.petId} isNotVisible = $isNotVisible');
    return RepaintBoundary(
      key: markerKey,
      child: Container(
        // color: Colors.red,
        constraints: BoxConstraints(
          maxWidth: 240,
        ),
        // height: widget.info.pet.status.isNotEmpty ? 230:170,
        child: Stack(
          alignment: Alignment.center,
          children: [
            if (widget.info.pet.petId == UserData().defaultPetInfo.petId)
              Container(
                margin: EdgeInsets.only(top: 30),
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    Opacity(
                      opacity: isNotVisible ? 0.1 : 0.4,
                      // opacity: 1,
                      child: Container(
                        width: 60,
                        height: 60,
                        decoration: BoxDecoration(
                            color: isNotVisible
                                ? Color(0xff6C7EF4)
                                : Color(0xff6C7EF4),
                            borderRadius: BorderRadius.circular(100)),
                      ),
                    ),
                    Opacity(
                      opacity: isNotVisible ? 0.1 : 1,
                      child: Container(
                        width: 60,
                        height: 60,
                        decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(100)),
                        child: image,
                      ),
                    )
                  ],
                ),
              ),
            if (widget.info.pet.petId != UserData().defaultPetInfo.petId)
              Container(
                margin: EdgeInsets.only(top: 30),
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
                padding: EdgeInsets.fromLTRB(10, 5, 10, 5),
                margin: EdgeInsets.only(bottom: 40),
                decoration: BoxDecoration(
                  color: widget.isSelect
                      ? FColor.colorBlue6C7AF4
                      : FColor.colorBlueE9EEFF,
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
                  widget.info.pet.status.isNotEmpty
                      ? widget.info.pet.status
                      : "Hello",
                  textAlign: TextAlign.center,
                  style: FStyle.getBTS(14,
                      color: widget.isSelect ? Colors.white : Colors.black),
                )),
            Container(
              margin: EdgeInsets.only(bottom: 10),
              child: FSvgImage(
                'assets/icons_v2.1/chatBottom.svg',
                width: 16,
                height: 12,
                color: widget.isSelect
                    ? FColor.colorBlue6C7AF4
                    : FColor.colorBlueE9EEFF,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
