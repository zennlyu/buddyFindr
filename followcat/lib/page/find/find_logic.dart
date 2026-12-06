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
import 'package:followcat/network/composer/f_composer.dart';
import 'package:followcat/network/composer/f_request_callback.dart';
import 'package:followcat/network/service/f_service.dart';
import 'package:followcat/util/event_bus_action.dart';
import 'package:followcat/util/f_util.dart';
import 'package:flutter/material.dart' hide Image;
import 'package:flutter/services.dart';
import 'package:followcat/common/language.dart';
import 'package:followcat/data/app_controller.dart';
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
import 'package:followcat/core/subscriptions.dart';

class FindLogic extends AppController with SubscriptionTracker {
  //地图相关
  Completer<GoogleMapController> gmapCtrl = Completer();
  final ValueNotifier<Map<MarkerId, Marker>> markers =
      ValueNotifier<Map<MarkerId, Marker>>(<MarkerId, Marker>{});
  CameraPosition mapCenter = CameraPosition(
    target: LatLng(LocationService().latitude, LocationService().longitude),
    // target: LatLng(22.766878,113.926744),
    zoom: 13,
  );
  final ValueNotifier<Map<PolylineId, Polyline>> polylines =
      ValueNotifier<Map<PolylineId, Polyline>>(<PolylineId, Polyline>{});

  String userMapId = 'UserFindLogicId';
  final ValueNotifier<bool> isAgree = ValueNotifier<bool>(false);
  final ValueNotifier<FindType> currentType =
      ValueNotifier<FindType>(FindType.finish);
  final ValueNotifier<double> distance = ValueNotifier<double>(0.0);
  final ValueNotifier<List<Widget>> catInfo =
      ValueNotifier<List<Widget>>(<Widget>[]);
  int? percent;

  // 离线找猫需求变量组
  var jsonBeep = {"beep": "on"};
  var jsonPhotos = {"AT+TAKINGPIC=0,2"};
  final info = NetworkInfo();
  bool areWeInOfflineMode = false;
  int portIListenOn = 8081; //0 is random
  String wifiName = "";
  String wifiIp = "";
  String wifiIpv6 = "";
  late String _netType;
  late int caller;

  late RawDatagramSocket socket1;
  late RawDatagramSocket socket2;

  @override
  onInit() async {
    getBatteryPercentage(PetStore().defaultCollarInfo).then(
      (value) => super.onInit(),
    );
    super.onInit();
    bind(eventBus.on<UpdateBatteryPercent>(), (event) async {
      AppLog.d("eventBus.on<UpdateBatteryPercent>() + ${event.battery}");
      percent = event.battery;
      update();
    });
    // initData();
    bind(eventBus.on<RefreshTabEvent>(), (event) async {
      if (event.tab == 0) {
        isAgree.value = false;
        if (AppUiState().findRefresh) {
          AppLog.d('-------- start RefreshFindEvent ------------');
          AppUiState().findRefresh = false;
          initData();
          update();
        }
        //进入页面在开始轮询
      } else {}
    });
  }

  @override
  onClose() async {
    cancelAll();
    socket1.close();
    socket2.close();
    final GoogleMapController mapCtrl = await gmapCtrl.future;
    mapCtrl.dispose();
  }

  onSocketEvent(RawSocketEvent e, RawDatagramSocket bindSocket) {
    switch (e) {
      case RawSocketEvent.read:
        {
          Datagram dg = bindSocket.receive()!;
          var decoder = const Utf8Decoder();
          String msg = decoder.convert(dg.data); // Decode UTF-8.
          AppLog.d(
              'received ${dg.data.length} bytes from ${dg.address}:${dg.port}: $msg');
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

  void udpToP() async {
    RawDatagramSocket.bind(InternetAddress.anyIPv4, portIListenOn)
        .then((RawDatagramSocket udpSocket) {
      udpSocket.broadcastEnabled = true;
      if (areWeInOfflineMode == false) {
        udpSocket.close();
      }
      udpSocket.listen((e) {
        Datagram dg = udpSocket.receive()!;
        // FTips.toast("得到广播地址 ${String.fromCharCodes(dg.data)} from ${dg.address}: ${dg.port}");
        if (String.fromCharCodes(dg.data)
            .contains("follow cat broadCast data")) {
          AppLog.d('followcat device address '
              '${String.fromCharCodes(dg.data)} from ${dg.address}: ${dg.port}');
          udpSocket.close();
        }
      });
      List<int> data = utf8.encode('TEST');
      udpSocket.send(data, InternetAddress.anyIPv4, portIListenOn);
      // udpSocket.send(data, InternetAddress.anyIPv4, portIListenOn);
      AppLog.d("send ${udpSocket.address} ${udpSocket.port}");
    });
  }

  void isConnectedType() async {
    // Network connectivity type.
    var connectivityResult = await (Connectivity().checkConnectivity());

    if (connectivityResult == ConnectivityResult.mobile) {
      // mobile network
      _netType = "4G";
    } else if (connectivityResult == ConnectivityResult.wifi) {
      // wifi network
      _netType = "WIFI";
    } else {
      _netType = 'Not connected'.tr;
    }
    AppLog.d(_netType);
  }

  void getDistance() {
    distance.value = FUtil.getDistance(
        PetStore().defaultCollarInfo.la ?? 0.0,
        PetStore().defaultCollarInfo.lo ?? 0.0,
        LocationService().latitude,
        LocationService().longitude);
  }

  void initData() async {
    await LocationService().getCurrentPosition();
    polylines.value.clear();
    markers.value.clear();
    catInfo.value.clear();
    currentType.value = FindType.finish;
    update();
    //不延迟的话执行绘制可能会出错
    getDistance();
    Future.delayed(const Duration(seconds: 2), () {
      _updateLatLng();
      addPolyline();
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

  // Camera capture is disabled; kept as a no-op for the existing entry point.
  snapshot({flash}) async {}

  selectType(FindType type, BuildContext context) async {
    if (type == FindType.voice && currentType.value != FindType.voice) {
      await buzz(1, onSuccess: () {
        currentType.value = FindType.voice;
        update();
        Future.delayed(const Duration(seconds: 60), () async {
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

        Future.delayed(const Duration(seconds: 2), () {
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
        markers.value.remove(MarkerId(userMapId));
        // FTips.toast("Make sure to turn on the hotspot".tr);
        break;
    }
    if (currentType.value != FindType.hotspot &&
        !markers.value.containsKey(MarkerId(userMapId))) {
      // addUser();
    }
  }

  addPolyline() async {
    polylines.value.clear();
    final PolylineId polylineId = PolylineId('polyline_id_$userMapId');
    final Polyline polyline = Polyline(
      polylineId: polylineId,
      consumeTapEvents: false,
      //  patterns: [PatternItem.dot],
      color: FColor.colorBlue6C8AF4,
      width: 10,
      points: _createPoints(),
    );
    polylines.value[polylineId] = polyline;
    await Future.delayed(const Duration(milliseconds: 500), () {});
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
                BitmapDescriptor.bytes(img));
          })
    ];
    update();
  }

  getVoiceInfoList() {
    AppLog.d('getInfoList');
    catInfo.value = [
      VoiceCatInfo(
          key: Key(PetStore().defaultCollarInfo.petId ?? ''),
          info: PetStore().defaultCollarInfo,
          getBitmapImage: (img) {
            AppLog.d('CatInfo addMarker');
            LatLng latLng = LatLng(
              (PetStore().defaultCollarInfo.la ?? 0.0).toDouble(),
              (PetStore().defaultCollarInfo.lo ?? 0.0).toDouble(),
            );

            addMarker(latLng, PetStore().defaultCollarInfo.petId ?? '',
                BitmapDescriptor.bytes(img));
          })
    ];
    update();
  }

  getHotspotInfoList() {
    AppLog.d('getInfoList');
    catInfo.value = [
      HotspotCatInfo(
          key: Key(PetStore().defaultCollarInfo.petId ?? ''),
          info: PetStore().defaultCollarInfo,
          getBitmapImage: (img) {
            AppLog.d('CatInfo addMarker');
            LatLng latLng = LatLng(
              (PetStore().defaultCollarInfo.la ?? 0.0).toDouble(),
              (PetStore().defaultCollarInfo.lo ?? 0.0).toDouble(),
            );

            addMarker(latLng, PetStore().defaultCollarInfo.petId ?? '',
                BitmapDescriptor.bytes(img));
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
        await ImageDraw.getMarkerIcon(image, const Size(120, 120));
    addMarker(latLng, PetStore().defaultCollarInfo.petId ?? '', icon);
    //添加用户
    addUser();
  }

  void addUser() async {
    LatLng latLng = LatLng(
      LocationService().latitude,
      LocationService().longitude,
    );
    var bd = await rootBundle.load("assets/icons/my_location.png");

    BitmapDescriptor userIcon = BitmapDescriptor.bytes(bd.buffer.asUint8List());
    addMarker(latLng, userMapId, userIcon);
  }

  addMarker(LatLng latLng, String id, BitmapDescriptor icon) async {
    final MarkerId markerId = MarkerId(id);
    final Marker marker = Marker(
      markerId: markerId,
      position: latLng,
      anchor: const Offset(0.5, 0.5),
      icon: icon,
    );
    markers.value[markerId] = marker;
    update();
  }

  List<LatLng> _createPoints() {
    final List<LatLng> points = <LatLng>[];
    points.add(LatLng(
      (PetStore().defaultCollarInfo.la ?? 0.0).toDouble(),
      (PetStore().defaultCollarInfo.lo ?? 0.0).toDouble(),
    ));
    points.add(LatLng(
      LocationService().latitude,
      LocationService().longitude,
    ));
    AppLog.d('Number of points: ${points.length}');
    return points;
  }

  onMapCreated(GoogleMapController mapCtrl) {
    gmapCtrl = Completer();
    gmapCtrl.complete(mapCtrl);
  }

  //绘制地址范围
  _updateLatLng() async {
    AppLog.d('_updateLatLng');
    final GoogleMapController mapCtrl = await gmapCtrl.future;
    num minLat = LocationService().latitude;
    num minLng = LocationService().longitude;
    num maxLat = LocationService().latitude;
    num maxLng = LocationService().longitude;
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
