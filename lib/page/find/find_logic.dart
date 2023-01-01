import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';
import 'dart:ui';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:udp/udp.dart';

import 'package:followcat/base_widget/f_tips.dart';
import 'package:followcat/base_widget/image_draw.dart';
import 'package:followcat/base_widget/simple_confirm_dialog.dart';
import 'package:followcat/common/f_color.dart';
import 'package:followcat/common/storage_manager.dart';
import 'package:followcat/data/base_data.dart';
import 'package:followcat/data/user_data.dart';
import 'package:followcat/model/pic_info.dart';
import 'package:followcat/network/composer/f_composer.dart';
import 'package:followcat/network/composer/f_request_callback.dart';
import 'package:followcat/network/service/f_service.dart';
import 'package:followcat/page/place/marker_info.dart';
import 'package:followcat/util/event_bus_action.dart';
import 'package:followcat/util/f_route.dart';
import 'package:followcat/util/f_util.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart' hide Image;
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:image_gallery_saver/image_gallery_saver.dart';
import 'package:network_info_plus/network_info_plus.dart';
import 'package:flutter_ip/flutter_ip.dart';

import '../../main.dart';
import '../../model/collar_info.dart';
import '../../model/gps_info.dart';
import 'cat_info.dart';
import 'hotspot_cat_info.dart';
import 'voice_cat_info.dart';

class FindLogic extends GetxController {
  //地图相关
  Completer<GoogleMapController> gmapCtrl = Completer();
  Map<MarkerId, Marker> markers = <MarkerId, Marker>{}.obs;
  CameraPosition mapCenter = CameraPosition(
    target: LatLng(UserData().currentPosition.latitude, UserData().currentPosition.longitude),
    // target: LatLng(22.766878,113.926744),
    zoom: 13,
  );
  Map<PolylineId, Polyline> polylines = <PolylineId, Polyline>{}.obs;

  int pngTimerNum = 0;
  String userMapId = 'UserFindLogicId';
  Timer timer;
  Timer pngTimer;
  var isAgree = false.obs;
  var currentType = FindType.finish.obs;
  var distance = 0.0.obs;
  var catInfo = <Widget>[].obs;
  var picInfo = PicInfo().obs;//抓拍图片
  var percent;

  // 离线找猫需求变量组
  var jsonBeep = {"beep":"on"};
  var jsonPhotos = {"AT+TAKINGPIC=0,2"};
  final info = NetworkInfo();
  bool areWeInOfflineMode = false;
  int portIListenOn = 8081; //0 is random
  FToast fToast;
  String wifi_name = "";
  String wifi_ip = "";
  String wifi_ipv6 = "";
  String _netType;
  int caller;

  var addressAfterListen;
  var portAfterListen;

  var secondUDPSocket;
  var secondUDPPort;

  RawDatagramSocket socket1;
  RawDatagramSocket socket2;

  @override
  onInit() async {
    getBatteryPercentage(UserData().defaultCollarInfo).then((value) =>
        super.onInit(),
    );
    super.onInit();
    eventBus.on<UpdateBatteryPercent>().listen((event) async {
      print("eventBus.on<UpdateBatteryPercent>() + ${event.battery}");
      percent = event.battery;
      update();
    });
    // initData();
    eventBus.on<RefreshTabEvent>().listen((event) async {
      if(event.tab == 0) {
        isAgree.value = false;
        if (BaseData().findRefresh) {
          print('--------开始刷新RefreshFindEvent------------');
          BaseData().findRefresh = false;
          if (UserData().defaultCollarInfo != null) {
            initData();
            update();
          }
        }
        //进入页面在开始轮询
        _timer();
      } else {
        timer?.cancel();
      }
    });
  }

  @override
  onClose() async {
    socket1.close();
    socket2.close();
    final GoogleMapController mapCtrl = await gmapCtrl.future;
    mapCtrl.dispose();
    timer?.cancel();
    timer = null;
  }

  onSocketEvent(RawSocketEvent e, RawDatagramSocket _bindSocket){
    switch(e){
      case RawSocketEvent.read:
        {
          Datagram dg = _bindSocket.receive();
          var decoder = Utf8Decoder();
          String msg = decoder.convert(dg.data); // 将UTF8数据解码
          print('收到来自${dg.address.toString()}:${dg.port}的数据：${dg.data.length}字节数据 内容:$msg');
        }
        break;
      case RawSocketEvent.write:
        {
          print('RawSocketEvent.write');
        }
        break;
      case RawSocketEvent.readClosed:
        {
          print('RawSocketEvent.readClosed');
        }
        break;
      case RawSocketEvent.closed:
        {
          print('RawSocketEvent.closed');
        }
        break;
    }
  }

  void UDPToP() async {
    RawDatagramSocket.bind(InternetAddress.ANY_IP_V4, portIListenOn).then((RawDatagramSocket udpSocket) {
      udpSocket.broadcastEnabled = true;
      if (areWeInOfflineMode == false) {
        udpSocket.close();
        FTips.toast("关闭 udpSocket1");
      }
      udpSocket.listen((e) {
        Datagram dg = udpSocket.receive();
        if (dg != null) {
          // FTips.toast("得到广播地址 ${String.fromCharCodes(dg.data)} from ${dg.address}: ${dg.port}");
          if(String.fromCharCodes(dg.data).contains("follow cat broadCast data")) {
            FTips.toast("得到followcat设备的地址 ${String.fromCharCodes(dg.data)} from ${dg.address}: ${dg.port}");
            secondUDPPort = dg;
            udpSocket.close();
            FTips.toast("得到广播地址后关闭第一个 socketClosed udpsocket");
          }
        }
      });
      List<int> data =utf8.encode('TEST');
      udpSocket.send(data, InternetAddress.ANY_IP_V4, portIListenOn);
      // udpSocket.send(data, InternetAddress.anyIPv4, portIListenOn);
      print("send ${udpSocket.address} ${udpSocket.port}");
    });
  }

  void isConnectedType() async {
    //获取网络连接类型
    var connectivityResult = await (Connectivity().checkConnectivity());

    if (connectivityResult == ConnectivityResult.mobile) {
      // 网络类型为移动网络
      _netType = "4G";
    } else if (connectivityResult == ConnectivityResult.wifi) {
      // 网络类型为WIFI
      _netType = "WIFI";
    }else{
      _netType = "未联接";
    }
    print(_netType);
  }

  void getDistance() {
    distance.value = FUtil.getDistance(
        UserData().defaultCollarInfo.la,
        UserData().defaultCollarInfo.lo,
        UserData().currentPosition.latitude,
        UserData().currentPosition.longitude);
  }

  void initData() async {
    await UserData().getCurrentPosition();
    polylines.clear();
    markers.clear();
    catInfo.clear();
    currentType.value = FindType.finish;
    update();
    //不延迟的话执行绘制可能会出错
    getDistance();
    Future.delayed(Duration(seconds: 2),(){
      _updateLatLng();
      addPolyline();
    });
    _timer();
  }

  _timer(){
    return;
    timer?.cancel();
    timer = Timer.periodic(Duration(seconds: 5), (timer) async{
      if(currentType.value == FindType.focusing || currentType.value == FindType.voice){
        //重新获取位置
        await UserData().getCurrentPosition();
        //计算距离
        getDistance();
        //重新绘制
        await addPolyline();
        getInfoList();
        update();
      }
    });
  }

  clickAgree() {
    isAgree.value = true;
    initData();
    update();
    print('oldMode = ${UserData().defaultCollarInfo.mode}');
    StorageManager.sharedPreferences.setInt(FStorageKey.oldMode,UserData().defaultCollarInfo.mode);
    print('clickAgree2');
    setMode();
  }

  setMode() async {
    try{
      FLoading.show();
      await FComposer.compose(
          FService.collarMode(UserData().defaultCollarInfo.cid, 2),
          FRequestCallback(onSuccess: (data) async {
          }, parse: (data) {
            return data;
          }));
      FLoading.dismiss();
    }catch(e){
      FLoading.dismiss();
    }
  }

  buzz(open,{Function onSuccess}) async {
    try{
      FLoading.show();
      await FComposer.compose(
          FService.buzz(UserData().defaultCollarInfo.cid,open),
          FRequestCallback(
              onSuccess: (data) async {
                onSuccess?.call();
              },
              parse: (data) {
                return data;
              }));
      FLoading.dismiss();

    } catch(e) {
      FLoading.dismiss();
    }
  }

  selectType(FindType type,BuildContext context) async{
    if(type == FindType.voice && currentType.value != FindType.voice){
      await buzz(1, onSuccess: (){
        currentType.value = FindType.voice;
        update();
        Future.delayed(Duration(seconds: 60),()async{
          if(currentType.value == FindType.voice) {
            await buzz(0, onSuccess: () {
              currentType.value = FindType.voiceFinish;
              update();
            });
          }
        });
      });
    }else{
      if(currentType.value == FindType.voice){
        await buzz(0,onSuccess: (){
          currentType.value = FindType.voiceFinish;
          update();
        });
      }
    }

    switch(type){
      case FindType.init:
      case FindType.finish:
      case FindType.voiceFinish:
        break;
      case FindType.focusing:
        currentType.value = type;
        await _updateLatLng();
        await getInfoList();

        Future.delayed(Duration(seconds: 2),(){
          currentType.value = FindType.finish;
          update();
        });
        break;
      case FindType.voice:
        await getVoiceInfoList();
        break;
      case FindType.camera:
        currentType.value = type;
        snapshot();
        break;
      case FindType.hotspot:
        if(FUtil.isEmptyList(UserData().defaultCollarInfo.hotspots)){
          FTips.toast('set hotspot'.tr);
          return;
        }
        currentType.value = type;
        await getHotspotInfoList();
        markers.remove(MarkerId(userMapId));
        // FTips.toast("Make sure to turn on the hotspot".tr);
        break;
    }
    if(currentType.value != FindType.hotspot && !markers.containsKey(MarkerId(userMapId))){
      // addUser();
    }
  }

  addPolyline() async {
    polylines.clear();
    final PolylineId polylineId = PolylineId('polyline_id_$userMapId');
    final Polyline polyline = Polyline(
      polylineId: polylineId,
      consumeTapEvents: false,
      //  patterns: [PatternItem.dot],
      color: FColor.colorBlue6C8AF4,
      width: 10,
      points: _createPoints(),
    );
    polylines[polylineId] = polyline;
    await Future.delayed(Duration(milliseconds: 500),(){});
    // await getInfoList();
    update();
  }

  getInfoList() async {
    addPolyline();
    GPSInfo gpsInfo = await FComposer.compose(
        FService.myCatGps(UserData().defaultCollarInfo.petId),
        FRequestCallback(parse: (data) {
          return GPSInfo.fromJson(data);
        }));

    catInfo.value = [
      CatInfo(
          key: Key('${UserData().defaultCollarInfo.petId}'),
          info: UserData().defaultCollarInfo,
          getBitmapImage: (img) {
            print('CatInfo addMarker');
            LatLng latLng = LatLng(
              gpsInfo.gps.la,
              gpsInfo.gps.lo,
            );

            addMarker(latLng, UserData().defaultCollarInfo.petId, BitmapDescriptor.fromBytes(img));
          })
    ];
    update();
  }

  getVoiceInfoList() {
    print('getInfoList');
    catInfo.value = [
      VoiceCatInfo(
          key: Key('${UserData().defaultCollarInfo.petId}'),
          info: UserData().defaultCollarInfo,
          getBitmapImage: (img) {
            print('CatInfo addMarker');
            LatLng latLng = LatLng(
              UserData().defaultCollarInfo.la,
              UserData().defaultCollarInfo.lo,
            );

            addMarker(latLng, UserData().defaultCollarInfo.petId, BitmapDescriptor.fromBytes(img));
          })
    ];
    update();
  }

  getHotspotInfoList() {
    print('getInfoList');
    catInfo.value = [
      HotspotCatInfo(
          key: Key('${UserData().defaultCollarInfo.petId}'),
          info: UserData().defaultCollarInfo,
          getBitmapImage: (img) {
            print('CatInfo addMarker');
            LatLng latLng = LatLng(
              UserData().defaultCollarInfo.la,
              UserData().defaultCollarInfo.lo,
            );

            addMarker(latLng, UserData().defaultCollarInfo.petId, BitmapDescriptor.fromBytes(img));
          })
    ];
    update();
  }

  addCat() async {
    //添加猫
    LatLng latLng = LatLng(
      UserData().defaultCollarInfo.la,
      UserData().defaultCollarInfo.lo,
    );

    Image image = await ImageDraw.getImageFromPath(FUtil.getUrl(UserData().defaultCollarInfo.avt));
    BitmapDescriptor icon = await ImageDraw.getMarkerIcon(image, Size(120, 120));
    addMarker(latLng, UserData().defaultCollarInfo.petId, icon);
    //添加用户
    addUser();
  }

  void addUser() async {
    LatLng latLng = LatLng(
      UserData().currentPosition.latitude,
      UserData().currentPosition.longitude,
    );
    var bd = await rootBundle.load("assets/icons/my_location.png");

    BitmapDescriptor userIcon = BitmapDescriptor.fromBytes(bd.buffer.asUint8List());
    addMarker(latLng, userMapId, userIcon);
  }

  addMarker(LatLng latLng, String id, BitmapDescriptor icon) async {
    final MarkerId markerId = MarkerId(id);
    final Marker marker = Marker(
      markerId: markerId,
      position: latLng,
      anchor: Offset(0.5, 0.5),
      icon: icon,
    );
    markers[markerId] = marker;
    update();
  }

  List<LatLng> _createPoints() {
    final List<LatLng> points = <LatLng>[];
    points.add(LatLng(
      UserData().defaultCollarInfo.la,
      UserData().defaultCollarInfo.lo,
    ));
    points.add(LatLng(
      UserData().currentPosition.latitude,
      UserData().currentPosition.longitude,
    ));
    print('Number of points: ' + points.length.toString());
    return points;
  }

  onMapCreated(GoogleMapController mapCtrl) {
    mapCtrl.setMapStyle(FStyle.mapStyle);
    gmapCtrl = Completer();
    gmapCtrl.complete(mapCtrl);
  }

  //绘制地址范围
  _updateLatLng() async {
    print('_updateLatLng');
    final GoogleMapController mapCtrl = await gmapCtrl.future;
    num minLat = UserData().currentPosition.latitude;
    num minLng = UserData().currentPosition.longitude;
    num maxLat = UserData().currentPosition.latitude;
    num maxLng = UserData().currentPosition.longitude;
    if (minLng > UserData().defaultCollarInfo.lo) {
      minLng = UserData().defaultCollarInfo.lo;
    } else {
      maxLng = UserData().defaultCollarInfo.lo;
    }
    if (minLat > UserData().defaultCollarInfo.la) {
      minLat = UserData().defaultCollarInfo.la;
    } else {
      maxLat = UserData().defaultCollarInfo.la;
    }

    LatLngBounds bounds = LatLngBounds(
      southwest: LatLng(minLat?.toDouble(), minLng?.toDouble()),
      northeast: LatLng(maxLat?.toDouble(), maxLng?.toDouble()),
    );
    mapCtrl.animateCamera(
      CameraUpdate.newLatLngBounds(bounds, 30),
    );
    update();
  }

  //拍照
  snapshot({flash}) async {
    if(pngTimer != null){
      return;
    }
    picInfo.value = PicInfo();
    try{
      FLoading.show();
      String picId = await FComposer.compose(
          FService.snapshot(UserData().defaultCollarInfo.cid,flash: flash),
          FRequestCallback(
              onSuccess: (data) async {},
              parse: (data) {
                if (data != null) return data['picId'];
                return null;
              }));
      if (picId != null) {
        pngTimer?.cancel();
        pngTimer = null;
        pngTimerNum = 0;
        await Future.delayed(Duration(seconds: 4), () async {
          pngTimer = Timer.periodic(Duration(seconds: 2), (timer) async {
            if (pngTimerNum < 8 && FUtil.isEmptyString(picInfo.value?.path)) {
              pngTimerNum += 2;
              picInfo.value = await FComposer.compose<PicInfo>(
                  FService.getPic(picId),
                  FRequestCallback(
                      onSuccess: (data) async {},
                      showNetworkErrorToast: false,
                      parse: (data) {
                        return PicInfo.fromJson(data);
                      })) ?? PicInfo();
            } else {
              print('拍照到获取到照片时间 = ${pngTimerNum + 4}秒 picInfo = ${FUtil.isEmptyString(picInfo.value?.path) ? '获取不到照片':'获取到照片'}');
              if(FUtil.isEmptyString(picInfo.value?.path)){
                FTips.toast('Photo taking failed'.tr);
              }
              FLoading.dismiss();
              pngTimer?.cancel();
              pngTimer = null;
              pngTimerNum = 0;
            }
          });
          update();
        });
      }

    }catch(e){
    }
  }

  Future getBatteryPercentage(CollarInfo item) async {
    if(item == null)return;
    percent = await FComposer.compose(
        FService.particularCollar(item.cid),
        FRequestCallback(
          parse: (data) {
            // print("电池的电量是: " + data['battery'].toString());
            return data['battery'];
          },
        )
    );
  }
}

enum FindType {
  init,
  finish,
  focusing,
  voice,
  voiceFinish,
  camera,
  hotspot,
}
