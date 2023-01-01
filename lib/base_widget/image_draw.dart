import 'dart:async';
import 'dart:typed_data';
import 'dart:ui' as ui;
import 'dart:ui';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:followcat/common/f_color.dart';
import 'package:http/http.dart' as http;

import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

import '../util/f_util.dart';

class ImageDraw {

  //返回纯图片
  static Future<BitmapDescriptor> getMarkerUrlIcon(
      String url, Size size) async {
    ui.Image image = await getImageFromPath(url);

    final ui.PictureRecorder pictureRecorder = ui.PictureRecorder();
    final Canvas canvas = Canvas(pictureRecorder);
    Rect oval = Rect.fromLTWH(0, 0, size.width, size.height);
    canvas.clipPath(Path()..addOval(oval));
    paintImage(canvas: canvas, image: image, rect: oval, fit: BoxFit.contain);

    final img = await pictureRecorder
        .endRecording()
        .toImage(size.width.toInt(), size.height.toInt());
    final data = await img.toByteData(format: ui.ImageByteFormat.png);
    return BitmapDescriptor.fromBytes(data.buffer.asUint8List());
  }

  //聚合状态
  static Future<BitmapDescriptor> getMarkerBitmap(int size,
      {String text,Color hexColor,String subTitle}) async {
    print("首页聚合猫");
    final ui.PictureRecorder pictureRecorder = ui.PictureRecorder();
    final Canvas canvas = Canvas(pictureRecorder);
    final Paint paint1 = Paint()..color = hexColor;
    // final Paint paint2 = Paint()..color = Colors.white;

    canvas.drawCircle(Offset(size / 2, size / 2), size / 2.0, paint1);
    // canvas.drawCircle(Offset(size / 2, size / 2), size / 2.2, paint2);
    canvas.drawCircle(Offset(size / 2, size / 2), size / 2.8, paint1);

    if ((text??"").isNotEmpty) {
      TextPainter painter = TextPainter(textDirection: TextDirection.ltr);
      painter.text = TextSpan(
        text:"$text" ,
        style: FStyle.getBTS(50, color: Colors.white),
      );
      painter.layout();
      painter.paint(
        canvas,
        Offset(size / 2 - painter.width / 2, (size / 2 - painter.height / 2) -10),
      );

      TextPainter painter1 = TextPainter(textDirection: TextDirection.ltr);
      painter1.text = TextSpan(
        text:subTitle ,
        style: FStyle.getHTS(30, color: Colors.white),
      );
      painter1.layout();
      painter1.paint(
        canvas,
        Offset(size / 2 - painter1.width / 2, (size / 2 + painter.height /2) -15),
      );
    }
    final img = await pictureRecorder.endRecording().toImage(size, size);
    final data = await img.toByteData(format: ui.ImageByteFormat.png);
    return BitmapDescriptor.fromBytes(data.buffer.asUint8List());
  }

  static Future<BitmapDescriptor> getMarkerIcon(ui.Image image, Size size,
      {bool click = false, bool showChat = false}) async {
    final ui.PictureRecorder pictureRecorder = ui.PictureRecorder();
    final Canvas canvas = Canvas(pictureRecorder);
    final Radius radius = Radius.circular(size.width / 2);
    final Paint shadowPaint = Paint()..color = Colors.blue.withAlpha(100);
    final double shadowWidth = 15.0;
    final Paint borderPaint = Paint()..color = Colors.white;
    final double borderWidth = 3.0;
    // Add shadow circle
    canvas.drawRRect(
        RRect.fromRectAndCorners(
          Rect.fromLTWH(0.0, 0.0, size.width, size.height),
          topLeft: radius,
          topRight: radius,
          bottomLeft: radius,
          bottomRight: radius,
        ),
        shadowPaint);

    // Add border circle
    canvas.drawRRect(
        RRect.fromRectAndCorners(
          Rect.fromLTWH(shadowWidth, shadowWidth,
              size.width - (shadowWidth * 2), size.height - (shadowWidth * 2)),
          topLeft: radius,
          topRight: radius,
          bottomLeft: radius,
          bottomRight: radius,
        ),
        borderPaint);

    Rect oval = Rect.fromLTWH(0, 0, size.width, size.height);
    canvas.clipPath(Path()..addOval(oval));
    paintImage(canvas: canvas, image: image, rect: oval, fit: BoxFit.fill);

    final img = await pictureRecorder
        .endRecording()
        .toImage(size.width.toInt(), size.height.toInt());
    final data = await img.toByteData(format: ui.ImageByteFormat.png);
    return BitmapDescriptor.fromBytes(data.buffer.asUint8List());
  }

  static Future<ui.Image> getImageFromPath(String url, {String iconUrl}) async {
//    File imageFile = File(imagePath);

    Uint8List imageBytes = await getHttpMarker(url);

    final Completer<ui.Image> completer = new Completer();

    ui.decodeImageFromList(imageBytes, (ui.Image img) {
      return completer.complete(img);
    });

    return completer.future;
  }

  static Future<Uint8List> getHttpMarker(url, {String iconUrl}) async {
    var byteData;
    if (url != null) {
      http.Response response = await http.get(Uri.parse(url));
      byteData = response.bodyBytes;
    } else {
      var bd = await rootBundle.load(iconUrl ?? "assets/icons/cat.png");
      var uint8List = bd.buffer.asUint8List(bd.offsetInBytes, bd.lengthInBytes);
      return uint8List.map((uint) => uint.toInt()).toList();
    }
    return byteData.buffer.asUint8List();
  }

  static Future<BitmapDescriptor> getMarkerFullIcon(
      String imagePath, Size size, String status) async {
    final ui.PictureRecorder pictureRecorder = ui.PictureRecorder();
    final Canvas canvas = Canvas(pictureRecorder);
    //消息底部
    final Paint tagPaint = Paint()
      ..color = status.isNotEmpty ? FColor.colorBlueE9EEFF : Colors.transparent;
    final double tagWidth = 40.0;
    final Paint shadowPaint = Paint()..color = Colors.red;
    final double shadowWidth = 15.0;

    final double imageOffset = shadowWidth;
    final double spaceTop = 80.0;
    // Add shadow circle
    canvas.drawRRect(
        RRect.fromRectAndCorners(
          Rect.fromLTWH(0.0, 0.0, size.width, size.height),
        ),
        shadowPaint);

    // Add tag circle
    canvas.drawRRect(
        RRect.fromRectAndCorners(
          Rect.fromLTWH(size.width / 2, 10, 150, 70),
          topLeft: Radius.circular(30),
          topRight: Radius.circular(30),
          // bottomLeft: radius,
          bottomRight: Radius.circular(30),
        ),
        tagPaint);

    if (status != null) {
      // Add tag text
      TextPainter textPainter = TextPainter(textDirection: TextDirection.ltr);
      textPainter.text = TextSpan(
        text: status,
        style: FStyle.getBTS(36, color: Colors.black),
      );
      textPainter.layout();
      textPainter.paint(
          canvas,
          Offset(
              size.width / 2 + 10, tagWidth / 2 - textPainter.height / 2 + 25));
    }

    // Oval for the image
    Rect oval = Rect.fromLTWH(0, 80, 150, 150 / 1.7);

    // Add path for oval image
    canvas.clipPath(Path()..addOval(oval));

    // Add image
    ui.Image image = await getImageFromPath(
        imagePath); // Alternatively use your own method to get the image
    paintImage(canvas: canvas, image: image, rect: oval, fit: BoxFit.contain);

    // Convert canvas to image
    final ui.Image markerAsImage = await pictureRecorder
        .endRecording()
        .toImage(size.width.toInt(), size.height.toInt());

    // Convert image to bytes
    final ByteData byteData =
        await markerAsImage.toByteData(format: ui.ImageByteFormat.png);
    final Uint8List uint8List = byteData.buffer.asUint8List();

    return BitmapDescriptor.fromBytes(uint8List);
  }

  static Future<BitmapDescriptor> getMarkerLostPetIcon(
      String imagePath, Size size, String status) async {
    // status = "Help me home";
    final ui.PictureRecorder pictureRecorder = ui.PictureRecorder();
    final Canvas canvas = Canvas(pictureRecorder);
    final Radius radius = Radius.circular(size.width / 2);
    //消息底部
    final Paint tagPaint = Paint()..color = FColor.colorYellowFAC63F;
    final double tagWidth = 40.0;
    final Paint shadowPaint = Paint()..color = Colors.white;
    final double shadowWidth = 15.0;

    final double imageOffset = shadowWidth;
    final double spaceTop = 0.0;
    // Add shadow circle
    canvas.drawRRect(
        RRect.fromRectAndCorners(
          Rect.fromLTWH(0.0 + size.width / 4, 0.0 + spaceTop, size.width / 2,
              size.width / 2),
          topLeft: radius,
          topRight: radius,
          bottomLeft: radius,
          bottomRight: radius,
        ),
        shadowPaint);

    // Add tag circle
    canvas.drawRRect(
        RRect.fromRectAndCorners(
          Rect.fromLTWH(0, size.height - 70, size.width, 70),
          topLeft: Radius.circular(30),
          topRight: Radius.circular(30),
          bottomLeft: Radius.circular(30),
          bottomRight: Radius.circular(30),
        ),
        tagPaint);

    if (status.isNotEmpty) {
      // Add tag text
      TextPainter textPainter = TextPainter(textDirection: TextDirection.ltr);
      textPainter.text = TextSpan(
        text: status,
        style: FStyle.getBTS(36, color: Colors.white),
      );
      textPainter.layout();
      textPainter.paint(
          canvas,
          Offset((size.width - textPainter.width) / 2,
              (size.height - 80) + textPainter.height / 2));
    }

    // Oval for the image
    Rect oval = Rect.fromLTWH(
        imageOffset / 2 + size.width / 4,
        imageOffset / 2 + spaceTop,
        size.width / 2 - (imageOffset),
        size.width / 2 - (imageOffset));

    // Add path for oval image
    canvas.clipPath(Path()..addOval(oval));

    // Add image
    ui.Image image = await getImageFromPath(
        imagePath); // Alternatively use your own method to get the image
    paintImage(canvas: canvas, image: image, rect: oval, fit: BoxFit.fill);

    // Convert canvas to image
    final ui.Image markerAsImage = await pictureRecorder
        .endRecording()
        .toImage(size.width.toInt(), size.height.toInt());

    // Convert image to bytes
    final ByteData byteData =
        await markerAsImage.toByteData(format: ui.ImageByteFormat.png);
    final Uint8List uint8List = byteData.buffer.asUint8List();

    return BitmapDescriptor.fromBytes(uint8List);
  }

  static Future<BitmapDescriptor> getMarkerMyCatIcon(
      String imagePath, Size size, String status) async {
    final ui.PictureRecorder pictureRecorder = ui.PictureRecorder();
    final Canvas canvas = Canvas(pictureRecorder);
    final Radius radius = Radius.circular(size.width / 2);
    //消息底部
    final Paint tagPaint = Paint()
      ..color = status.isNotEmpty ? Colors.blue : Colors.transparent;
    final double tagWidth = 40.0;

    final Paint shadowPaint = Paint()..color = Colors.white;
    final double shadowWidth = 15.0;

    final double imageOffset = shadowWidth;
    final double spaceTop = 100.0;
    // Add shadow circle
    canvas.drawRRect(
        RRect.fromRectAndCorners(
          Rect.fromLTWH(0.0, 0.0 + spaceTop, size.width, size.width),
          topLeft: radius,
          topRight: radius,
          bottomLeft: radius,
          bottomRight: radius,
        ),
        shadowPaint);

    // Add tag circle
    canvas.drawRRect(
        RRect.fromRectAndCorners(
          Rect.fromLTWH(0, 0, 140, 50),
          // topLeft: radius,
          // topRight: radius,
          // bottomLeft: radius,
          // bottomRight: radius,
        ),
        tagPaint);

    if (status != null) {
      // Add tag text
      TextPainter textPainter = TextPainter(textDirection: TextDirection.ltr);
      textPainter.text = TextSpan(
        text: status,
        style: TextStyle(fontSize: 35.0, color: Colors.white),
      );
      textPainter.layout();
      textPainter.paint(
          canvas, Offset(0, tagWidth / 2 - textPainter.height / 2));
    }

    // Oval for the image
    Rect oval = Rect.fromLTWH(imageOffset / 2, imageOffset / 2 + spaceTop,
        size.width - (imageOffset), size.width - (imageOffset));

    // Add path for oval image
    canvas.clipPath(Path()..addOval(oval));

    // Add image
    ui.Image image = await getImageFromPath(
        imagePath); // Alternatively use your own method to get the image
    paintImage(canvas: canvas, image: image, rect: oval, fit: BoxFit.cover);

    // Convert canvas to image
    final ui.Image markerAsImage = await pictureRecorder
        .endRecording()
        .toImage(size.width.toInt(), size.height.toInt());

    // Convert image to bytes
    final ByteData byteData =
        await markerAsImage.toByteData(format: ui.ImageByteFormat.png);
    final Uint8List uint8List = byteData.buffer.asUint8List();

    return BitmapDescriptor.fromBytes(uint8List);
  }


  static Future<Uint8List> getUint8List(GlobalKey markerKey) async {
    RenderRepaintBoundary boundary = markerKey.currentContext.findRenderObject();
    var image = await boundary.toImage(pixelRatio: 2.0);
    ByteData byteData = await image.toByteData(format: ImageByteFormat.png);
    print('byteData = ${byteData.lengthInBytes}');
    return byteData.buffer.asUint8List();
  }

  @override
  String toString() {
    return 'ImageDraw{}';
  }
}
