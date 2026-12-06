import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:ui';
import 'package:connectivity_plus/connectivity_plus.dart';

import 'package:followcat/base_widget/f_tips.dart';
import 'package:followcat/base_widget/image_draw.dart';
import 'package:followcat/common/f_color.dart';
import 'package:followcat/common/storage_manager.dart';
import 'package:followcat/core/app_log.dart';
import 'package:followcat/model/pic_info.dart';
import 'package:followcat/network/composer/f_composer.dart';
import 'package:followcat/network/composer/f_request_callback.dart';
import 'package:followcat/network/service/f_service.dart';
import 'package:followcat/util/event_bus_action.dart';
import 'package:followcat/util/f_util.dart';
import 'package:flutter/material.dart' hide Image;
import 'package:flutter/services.dart';
import 'package:followcat/compat/getx_shim.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:network_info_plus/network_info_plus.dart';
import 'package:followcat/core/event_bus.dart';
import '../../model/collar_info.dart';
import '../../model/gps_info.dart';
import 'cat_info.dart';
import 'hotspot_cat_info.dart';
import 'voice_cat_info.dart';
import 'package:followcat/data/app_ui_state.dart';
import 'package:followcat/data/location_service.dart';
import 'package:followcat/data/pet_store.dart';

class FindLogic extends GetxController {
  //地图相关
  Completer<GoogleMapController> gmapCtrl = Completer();
  Map<MarkerId, Marker> markers = <MarkerId, Marker>{}.obs;
  CameraPosition mapCenter = CameraPosition(
    target: LatLng(LocationService().currentPosition.latitude,
        LocationService().currentPosition.longitude),
    // target: LatLng(22.766878,113.926744),
    zoom: 13,
  );
  Map<PolylineId, Polyline> polylines = <PolylineId, Polyline>{}.obs;

  int pngTimerNum = 0;
  String userMapId = 'UserFindLogicId';
  late Timer timer;
  late Timer pngTimer;
  var isAgree = false.obs;
  var currentType = FindType.finish.obs;
  var distance = 0.0.obs;
  var catInfo = <Widget>[].obs;
  var picInfo = PicInfo().obs; //抓拍图片
  var percent;

  // 离线找猫需求变量组
  var jsonBeep = {"beep": "on"};
  var jsonPhotos = {"AT+TAKINGPIC=0,2"};
  final info = NetworkInfo();
  bool areWeInOfflineMode = false;
  int portIListenOn = 8081; //0 is random
  String wifi_name = "";
  String wifi_ip = "";
  String wifi_ipv6 = "";
  late String _netType;
  late int caller;

  var addressAfterListen;
  var portAfterListen;

  var secondUDPSocket;
  var secondUDPPort;

  late RawDatagramSocket socket1;
  late RawDatagramSocket socket2;

  @override
  onInit() async {
    getBatteryPercentage(PetStore().defaultCollarInfo).then(
      (value) => super.onInit(),
    );
    super.onInit();
    eventBus.on<UpdateBatteryPercent>().listen((event) async {
      AppLog.d("eventBus.on<UpdateBatteryPercent>() + ${event.battery}");
      percent = event.battery;
      update();
    });
    // initData();
    eventBus.on<RefreshTabEvent>().listen((event) async {
      if (event.tab == 0) {
        isAgree.value = false;
        if (AppUiState().findRefresh) {
          AppLog.d('--------开始刷新RefreshFindEvent------------');
          AppUiState().findRefresh = false;
          initData();
          update();
        }
        //进入页面在开始轮询
        _timer();
      } else {
        timer.cancel();
      }
    });
  }

  @override
  onClose() async {
    socket1.close();
    socket2.close();
    final GoogleMapController mapCtrl = await gmapCtrl.future;
    mapCtrl.dispose();
    timer.cancel();
    timer = null!;
  }

  onSocketEvent(RawSocketEvent e, RawDatagramSocket _bindSocket) {
    switch (e) {
      case RawSocketEvent.read:
        {
          Datagram dg = _bindSocket.receive()!;
          var decoder = Utf8Decoder();
          String msg = decoder.convert(dg.data); // 将UTF8数据解码
          AppLog.d(
              '收到来自${dg.address.toString()}:${dg.port}的数据：${dg.data.length}字节数据 内容:$msg');
        }
        break;
      case RawSocketEvent.write:
        {
          AppLog.d('RawSocketEvent.write');
        }
        break;
      case RawSocketEvent.readClosed:
        {
          AppLog.d('RawSocketEvent.readClosed');
        }
        break;
      case RawSocketEvent.closed:
        {
          AppLog.d('RawSocketEvent.closed');
        }
        break;
    }
  }

  void UDPToP() async {
    RawDatagramSocket.bind(InternetAddress.anyIPv4, portIListenOn)
        .then((RawDatagramSocket udpSocket) {
      udpSocket.broadcastEnabled = true;
      if (areWeInOfflineMode == false) {
        udpSocket.close();
        FTips.toast("关闭 udpSocket1");
      }
      udpSocket.listen((e) {
        Datagram dg = udpSocket.receive()!;
        // FTips.toast("得到广播地址 ${String.fromCharCodes(dg.data)} from ${dg.address}: ${dg.port}");
        if (String.fromCharCodes(dg.data)
            .contains("follow cat broadCast data")) {
          FTips.toast(
              "得到followcat设备的地址 ${String.fromCharCodes(dg.data)} from ${dg.address}: ${dg.port}");
          secondUDPPort = dg;
          udpSocket.close();
          FTips.toast("得到广播地址后关闭第一个 socketClosed udpsocket");
        }
      });
      List<int> data = utf8.encode('TEST');
      udpSocket.send(data, InternetAddress.anyIPv4, portIListenOn);
      // udpSocket.send(data, InternetAddress.anyIPv4, portIListenOn);
      AppLog.d("send ${udpSocket.address} ${udpSocket.port}");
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
    } else {
      _netType = "未联接";
    }
    AppLog.d(_netType);
  }

  void getDistance() {
    distance.value = FUtil.getDistance(
        PetStore().defaultCollarInfo.la ?? 0.0,
        PetStore().defaultCollarInfo.lo ?? 0.0,
        LocationService().currentPosition.latitude,
        LocationService().currentPosition.longitude);
  }

  void initData() async {
    await LocationService().getCurrentPosition();
    polylines.clear();
    markers.clear();
    catInfo.clear();
    currentType.value = FindType.finish;
    update();
    //不延迟的话执行绘制可能会出错
    getDistance();
    Future.delayed(Duration(seconds: 2), () {
      _updateLatLng();
      addPolyline();
    });
    _timer();
  }

  _timer() {
    return;
    timer.cancel();
    timer = Timer.periodic(Duration(seconds: 5), (timer) async {
      if (currentType.value == FindType.focusing ||
          currentType.value == FindType.voice) {
        //重新获取位置
        await LocationService().getCurrentPosition();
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
    AppLog.d('oldMode = ${PetStore().defaultCollarInfo.mode}');
    StorageManager.sharedPreferences
        .setInt(FStorageKey.oldMode, PetStore().defaultCollarInfo.mode ?? 0);
    AppLog.d('clickAgree2');
    setMode();
  }

  setMode() async {
    try {
      FLoading.show();
      await FComposer.compose(
          FService.collarMode(PetStore().defaultCollarInfo.cid, 2),
          FRequestCallback(
              onSuccess: (data) async {},
              parse: (data) {
                return data;
              }));
      FLoading.dismiss();
    } catch (e) {
      FLoading.dismiss();
    }
  }

  buzz(open, {Function? onSuccess}) async {
    try {
      FLoading.show();
      await FComposer.compose(
          FService.buzz(PetStore().defaultCollarInfo.cid, open),
          FRequestCallback(onSuccess: (data) async {
            onSuccess?.call();
          }, parse: (data) {
            return data;
          }));
      FLoading.dismiss();
    } catch (e) {
      FLoading.dismiss();
    }
  }

  selectType(FindType type, BuildContext context) async {
    if (type == FindType.voice && currentType.value != FindType.voice) {
      await buzz(1, onSuccess: () {
        currentType.value = FindType.voice;
        update();
        Future.delayed(Duration(seconds: 60), () async {
          if (currentType.value == FindType.voice) {
            await buzz(0, onSuccess: () {
              currentType.value = FindType.voiceFinish;
              update();
            });
          }
        });
      });
    } else {
      if (currentType.value == FindType.voice) {
        await buzz(0, onSuccess: () {
          currentType.value = FindType.voiceFinish;
          update();
        });
      }
    }

    switch (type) {
      case FindType.init:
      case FindType.finish:
      case FindType.voiceFinish:
        break;
      case FindType.focusing:
        currentType.value = type;
        await _updateLatLng();
        await getInfoList();

        Future.delayed(Duration(seconds: 2), () {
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
        if (FUtil.isEmptyList(PetStore().defaultCollarInfo.hotspots ?? [])) {
          FTips.toast('set hotspot'.tr);
          return;
        }
        currentType.value = type;
        await getHotspotInfoList();
        markers.remove(MarkerId(userMapId));
        // FTips.toast("Make sure to turn on the hotspot".tr);
        break;
    }
    if (currentType.value != FindType.hotspot &&
        !markers.containsKey(MarkerId(userMapId))) {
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
    await Future.delayed(Duration(milliseconds: 500), () {});
    // await getInfoList();
    update();
  }

  getInfoList() async {
    addPolyline();
    GPSInfo gpsInfo = await FComposer.compose(
            FService.myCatGps(PetStore().defaultCollarInfo.petId),
            FRequestCallback(parse: (data) {
          return GPSInfo.fromJson(data);
        })) ??
        GPSInfo();

    catInfo.value = [
      CatInfo(
          key: Key('${PetStore().defaultCollarInfo.petId}'),
          info: PetStore().defaultCollarInfo,
          getBitmapImage: (img) {
            AppLog.d('CatInfo addMarker');
            LatLng latLng = LatLng(
              gpsInfo.gps?.la ?? 0.0,
              gpsInfo.gps?.lo ?? 0.0,
            );

            addMarker(latLng, PetStore().defaultCollarInfo.petId ?? '',
                BitmapDescriptor.fromBytes(img));
          })
    ];
    update();
  }

  getVoiceInfoList() {
    AppLog.d('getInfoList');
    catInfo.value = [
      VoiceCatInfo(
          key: Key('${PetStore().defaultCollarInfo.petId ?? ''}'),
          info: PetStore().defaultCollarInfo,
          getBitmapImage: (img) {
            AppLog.d('CatInfo addMarker');
            LatLng latLng = LatLng(
              (PetStore().defaultCollarInfo.la ?? 0.0).toDouble(),
              (PetStore().defaultCollarInfo.lo ?? 0.0).toDouble(),
            );

            addMarker(latLng, PetStore().defaultCollarInfo.petId ?? '',
                BitmapDescriptor.fromBytes(img));
          })
    ];
    update();
  }

  getHotspotInfoList() {
    AppLog.d('getInfoList');
    catInfo.value = [
      HotspotCatInfo(
          key: Key('${PetStore().defaultCollarInfo.petId ?? ''}'),
          info: PetStore().defaultCollarInfo,
          getBitmapImage: (img) {
            AppLog.d('CatInfo addMarker');
            LatLng latLng = LatLng(
              (PetStore().defaultCollarInfo.la ?? 0.0).toDouble(),
              (PetStore().defaultCollarInfo.lo ?? 0.0).toDouble(),
            );

            addMarker(latLng, PetStore().defaultCollarInfo.petId ?? '',
                BitmapDescriptor.fromBytes(img));
          })
    ];
    update();
  }

  addCat() async {
    //添加猫
    LatLng latLng = LatLng(
      (PetStore().defaultCollarInfo.la ?? 0.0).toDouble(),
      (PetStore().defaultCollarInfo.lo ?? 0.0).toDouble(),
    );

    Image image = await ImageDraw.getImageFromPath(
        FUtil.getUrl(PetStore().defaultCollarInfo.avt ?? ''));
    BitmapDescriptor icon =
        await ImageDraw.getMarkerIcon(image, Size(120, 120));
    addMarker(latLng, PetStore().defaultCollarInfo.petId ?? '', icon);
    //添加用户
    addUser();
  }

  void addUser() async {
    LatLng latLng = LatLng(
      LocationService().currentPosition.latitude,
      LocationService().currentPosition.longitude,
    );
    var bd = await rootBundle.load("assets/icons/my_location.png");

    BitmapDescriptor userIcon =
        BitmapDescriptor.fromBytes(bd.buffer.asUint8List());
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
      (PetStore().defaultCollarInfo.la ?? 0.0).toDouble(),
      (PetStore().defaultCollarInfo.lo ?? 0.0).toDouble(),
    ));
    points.add(LatLng(
      LocationService().currentPosition.latitude,
      LocationService().currentPosition.longitude,
    ));
    AppLog.d('Number of points: ' + points.length.toString());
    return points;
  }

  onMapCreated(GoogleMapController mapCtrl) {
    mapCtrl.setMapStyle(FStyle.mapStyle);
    gmapCtrl = Completer();
    gmapCtrl.complete(mapCtrl);
  }

  //绘制地址范围
  _updateLatLng() async {
    AppLog.d('_updateLatLng');
    final GoogleMapController mapCtrl = await gmapCtrl.future;
    num minLat = LocationService().currentPosition.latitude;
    num minLng = LocationService().currentPosition.longitude;
    num maxLat = LocationService().currentPosition.latitude;
    num maxLng = LocationService().currentPosition.longitude;
    final collarLo = PetStore().defaultCollarInfo.lo;
    final collarLa = PetStore().defaultCollarInfo.la;
    if (collarLo != null && minLng > collarLo) {
      minLng = collarLo;
    } else if (collarLo != null) {
      maxLng = collarLo;
    }
    if (collarLa != null && minLat > collarLa) {
      minLat = collarLa;
    } else if (collarLa != null) {
      maxLat = collarLa;
    }

    LatLngBounds bounds = LatLngBounds(
      southwest: LatLng(minLat.toDouble(), minLng.toDouble()),
      northeast: LatLng(maxLat.toDouble(), maxLng.toDouble()),
    );
    mapCtrl.animateCamera(
      CameraUpdate.newLatLngBounds(bounds, 30),
    );
    update();
  }

  //拍照
  snapshot({flash}) async {
    return;
    picInfo.value = PicInfo();
    try {
      FLoading.show();
      String picId = await FComposer.compose(
          FService.snapshot(PetStore().defaultCollarInfo.cid, flash: flash),
          FRequestCallback(
              onSuccess: (data) async {},
              parse: (data) {
                if (data != null) return data['picId'];
                return null!;
              }));
      pngTimer.cancel();
      pngTimer = null!;
      pngTimerNum = 0;
      await Future.delayed(Duration(seconds: 4), () async {
        pngTimer = Timer.periodic(Duration(seconds: 2), (timer) async {
          if (pngTimerNum < 8 && FUtil.isEmptyString(picInfo.value.path!)) {
            pngTimerNum += 2;
            picInfo.value = await FComposer.compose<PicInfo>(
                    FService.getPic(picId),
                    FRequestCallback(
                        onSuccess: (data) async {},
                        showNetworkErrorToast: false,
                        parse: (data) {
                          return PicInfo.fromJson(data);
                        })) ??
                PicInfo();
          } else {
            AppLog.d(
                '拍照到获取到照片时间 = ${pngTimerNum + 4}秒 picInfo = ${FUtil.isEmptyString(picInfo.value.path!) ? '获取不到照片' : '获取到照片'}');
            if (FUtil.isEmptyString(picInfo.value.path!)) {
              FTips.toast('Photo taking failed'.tr);
            }
            FLoading.dismiss();
            pngTimer.cancel();
            pngTimer = null!;
            pngTimerNum = 0;
          }
        });
        update();
      });
    } catch (e) {}
  }

  Future getBatteryPercentage(CollarInfo item) async {
    percent = await FComposer.compose(FService.particularCollar(item.cid),
        FRequestCallback(
      parse: (data) {
        // AppLog.d("电池的电量是: " + data['battery'].toString());
        return data['battery'];
      },
    ));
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
