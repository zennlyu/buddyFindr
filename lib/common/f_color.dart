import 'dart:convert';

import 'package:flutter/material.dart';

abstract class FColor {
  static const Color primeColor = Color(0xFF000000);
  static const Color textHint = Color(0xFF929292);
  static const Color dividerGray = Color(0xFFE2E5E7);
  static const Color border = Color(0xff505050);//边框色
  static const Color borderBg = Color(0xffEDEDED);//边框背景色

  static const Color textClick = Color(0xff3250DC);

  static const Color progress = Color(0xffE5E5E5);
  static const Color color9 = Color(0xff999999);
  static const Color color6 = Color(0xff666666);
  static const Color colorC = Color(0xff3333CC);

  static const Color colorLaunch1 = Color(0xff98A0DF);
  static const Color colorLaunch2 = Color(0xffADF0DC);


  static const Color colorBlack4D4D4D = Color(0xff4D4D4D);
  static const Color colorGrayF2F2F2 = Color(0xffF2F2F2);
  static const Color colorBlue4D5DFA = Color(0xff4D5DFA);
  static const Color colorBlue5864CE = Color(0xff5864CE);
  static const Color colorGrayB2B2B2 = Color(0xffB2B2B2);
  static const Color colorGrayEBECFA = Color(0xffEBECFA);
  static const Color colorGray808080 = Color(0xff808080);
  static const Color colorGrayD9D9D9 = Color(0xffD9D9D9);

  static const Color colorYellowFAC63F = Color(0xffFAC63F);
  static const Color colorGrayE6E6E6 = Color(0xffE6E6E6);
  static const Color colorGrayF5F5F5 = Color(0xffF5F5F5);
  static const Color colorYellowFFB40C = Color(0xffFFB40C);
  static const Color colorPurple7A4DFA = Color(0xff7A4DFA);
  static const Color colorBlueE9EEFF = Color(0xffE9EEFF);
  static const Color colorBlue6C8AF4 = Color(0xff6C8AF4);
  static const Color colorBlue6C7EF4 = Color(0xff6C7EF4);
  static const Color colorBlue6C7AF4 = Color(0xff6C7AF4);
  static const Color colorBlueE9ECFF = Color(0xffE9ECFF);
  static const Color colorYellowFDBE1E = Color(0xffFDBE1E);
  static const Color colorBlue108 = Color.fromRGBO(108, 138, 244, 1);
  static const Color colorBlue6C8AF4Light = Color.fromRGBO(233, 238, 255, 1);
  static const Color colorRed243 = Color.fromRGBO(243, 105, 62, 1);
  static const Color colorGreenBattery = Color.fromRGBO(186, 252, 5, 1);
}

abstract class FSize {
  static const double titleTextSize = 17;
}

abstract class FAssets {
  static String getImagePathV2(String image){
    return 'assets/icons_v2.1/$image.png';
  }

  static String getImagePathV1(String image){
    return 'assets/icons/$image.png';
  }
}

abstract class FStyle {
  static String mapStyle = json.encode([
    {
      "elementType": "labels",
      "stylers": [
        {
          "weight": 1.5
        }
      ]
    },
    {
      "elementType": "labels.text.fill",
      "stylers": [
        {
          "lightness": 50
        }
      ]
    },
    {
      "featureType": "administrative.land_parcel",
      "elementType": "labels",
      "stylers": [
        {
          "visibility": "off"
        }
      ]
    },
    {
      "featureType": "poi",
      "elementType": "labels",
      "stylers": [
        {
          "visibility": "off"
        }
      ]
    },
    {
      "featureType": "poi",
      "elementType": "labels.text",
      "stylers": [
        {
          "visibility": "off"
        }
      ]
    },
    {
      "featureType": "poi.business",
      "stylers": [
        {
          "visibility": "off"
        }
      ]
    },
    {
      "featureType": "poi.business",
      "elementType": "labels",
      "stylers": [
        {
          "visibility": "off"
        }
      ]
    },
    {
      "featureType": "road",
      "elementType": "labels.icon",
      "stylers": [
        {
          "visibility": "off"
        }
      ]
    },
    {
      "featureType": "road.local",
      "elementType": "labels",
      "stylers": [
        {
          "visibility": "off"
        }
      ]
    },
    {
      "featureType": "transit",
      "stylers": [
        {
          "visibility": "off"
        }
      ]
    }
  ]);

  static const String fontFamily = 'Inter';
  static const String fontFamilyy = 'Inter';
  //默认字体
  static TextStyle getPTS(double size, {TextDecoration decoration}){
    return TextStyle(color: FColor.primeColor,fontSize: size,fontFamily: fontFamily, decoration: decoration);
  }

  //灰色字体
  static TextStyle getHTS(double size,{Color color, String fontFamily,FontWeight fontWeight, TextDecoration decoration}){
    return TextStyle(color: color??FColor.textHint,fontSize: size,fontFamily: fontFamily??fontFamilyy,decoration: decoration,fontWeight:fontWeight?? FontWeight.w400);
  }

  //白色色字体
  static TextStyle getWTS(double size){
    return TextStyle(color: Colors.white,fontSize: size,fontFamily: fontFamily);
  }

  //加粗字体
  static TextStyle getBTS(double size,{Color color, FontWeight fontWeight,TextDecoration decoration}){
    return TextStyle(color: color??FColor.primeColor,fontSize: size,fontFamily: fontFamily,fontWeight: fontWeight?? FontWeight.w700,decoration: decoration);
  }
}


