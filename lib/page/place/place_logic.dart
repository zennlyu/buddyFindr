import 'dart:async';
import 'dart:ffi';
import 'dart:math';
import 'dart:typed_data';
import 'dart:ui';

import 'package:common_utils/common_utils.dart';
import 'package:flutter/material.dart' hide Image;
import 'package:flutter_datetime_picker/flutter_datetime_picker.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:followcat/page/place/start_mark.dart';
import 'package:geocoding/geocoding.dart';
import 'package:google_maps_cluster_manager/google_maps_cluster_manager.dart';
import '../../base_widget/chat_bottom_sheet.dart';
import '../../base_widget/f_tips.dart';
import '../../base_widget/image_draw.dart';
import '../../base_widget/simple_confirm_dialog.dart';
import '../../common/f_color.dart';
import '../../data/base_data.dart';
import '../../data/user_data.dart';
import '../../main.dart';
import '../../model/animal_type.dart';
import '../../model/collar_info.dart';
import '../../model/gps_info.dart';
import '../../model/pet_info.dart';
import '../../model/user_pet.dart';
import '../../network/composer/f_composer.dart';
import '../../network/composer/f_request_callback.dart';
import '../../network/service/f_service.dart';
import '../../util/date_time_util.dart';
import '../../util/event_bus_action.dart';
import '../../util/f_route.dart';
import '../../util/f_util.dart';
import 'package:fluster/fluster.dart';
import 'package:flutter/cupertino.dart' hide Image;
import 'package:flutter/services.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/get.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:intl/intl.dart';

import '../find/cat_info.dart';
import 'marker_info.dart';
import 'seek_help_marker.dart';
import '../../model/lost_pet_gps_info.dart';

class PlaceLogic extends GetxController {
  //地图相关
  // var pinPillPosition = (-300.0).obs;
  var catInfo = <Widget>[].obs;

  var markers_chat = <MarkerId, Marker>{}.obs;
  var markers_help = <MarkerId, Marker>{}.obs;
  var polylines = <PolylineId, Polyline>{}.obs;
  var hospital = false.obs;
  var chat = true.obs;
  var help = true.obs;
  var focusing = false.obs;
  var petList = <PetInfo>[].obs;
  var gpsInfo = GPSInfo().obs;
  var lostGpsInfo = LostPetGpsInfo().obs;
  var defaultGpsInfo = GPSInfo();
  var allGpsInfo = <GPSInfo>[].obs;
  var allHelpGpsInfo = <LostPetGpsInfo>[].obs;
  var selectId = ''.obs;
  var infoList = <Widget>[].obs;
  bool isFirstStart = false;

  List<Place> lostPetItems = [];
  List<Place> nearPetItems = [];

  var polyGpsList = <Gps>[].obs;
  var openSearch = false.obs;
  var animalType = <AnimalType>[].obs; //选择的类型
  var id = ''.obs;
  var showSelectedInfo = false.obs; //显示卡片
  var openFindLoveMode = 0.obs; //打开配种模式
  var selectedPetInfo = PetInfo().obs; //卡片显示的资料Model
  var selectedPetInfoAddress = "".obs;
  var lostPetInfoLostTs = 0.obs;
  var mapDisplayModeIndex = 0.obs; //地图头部三个标签
  var dateOfIndex = 0.obs;
  var stepNum = "0".obs;
  var genderStr = "".obs;
  var timerDate = TimePickerModel().obs;

  List<LostPetGpsInfo> collectionLostPetInfoItem = [];

  List<UserPet> followList = [];

  var followPetStatus = false.obs;
  var collectionLostStatus = false.obs;

  Map<String, BitmapDescriptor> iconMap = {};
  Map<String, BitmapDescriptor> iconLostMap = {};
  Map<String, BitmapDescriptor> iconLocationMap = {};
  //当前宠物或者定位的中心位置
  double _petLo = 0.0;
  double _petLa = 0.0;

  var isTouchMySelf = false.obs;

  ClusterManager manager;
  Set<Marker> markers = Set();
  var markers_main = <MarkerId, Marker>{}.obs;

  List<Place> items = [];
  final CameraPosition parisCameraPosition =
      CameraPosition(target: LatLng(48.856613, 2.352222), zoom: 12.0);

  var generatedMapMarkers = <MarkerId, Marker>{}.obs;

  final Map<int, String> tracktType = {
    0: "Last Day",
    1: "Last Week",
    2: "Last Month"
  };
  int isNew = 0;
  int currentPolylineId = 0;

  String get selectAnimalType {
    String t = '';
    animalType.forEach((element) {
      t = element.name;
    });
    return t;
  }

  String onTraceDraw = "";
  BuildContext context;
  Completer<GoogleMapController> gMapCtrl = Completer();
  LatLng _currentMapPosition;

  CameraPosition mapCenter = CameraPosition(
    target: LatLng(22.75398559, 113.9257981),
    zoom: 3,
  );

  GPSInfo get selectGPSInfo =>
      allGpsInfo.firstWhere((element) => element.pet.petId == selectId.value);

  LostPetGpsInfo get selectHelpInfo =>
      allHelpGpsInfo.firstWhere((element) => element.petId == selectId.value);

  inputId(v) {
    id.value = v;
  }
  var percent = 0;

  Future getBatteryPercentage(CollarInfo item) async {
    if(item == null) return;
    percent = await FComposer.compose(
        FService.particularCollar(item.cid),
        FRequestCallback(
          parse: (data) {
            // print("电池的电量是: " + data['battery'].toString());
            return data['battery'];
          },
        )
    );
    print("getBatteryPercentage(Collar 被调用了");
    return percent;
  }

  @override
  onInit() async {
    super.onInit();
    eventBus.on<SwitchPetChatEvent>().listen((event) async {
      openMapModeTapIndex(0);
      update();
      // getInfoList();
      // updateChatMark();
    });
    eventBus.on<UpdatePetInfoEvent>().listen((event)async{
      update();
    });
    eventBus.on<UploadLostMapPetEvent>().listen((event) async {
      openFindMode();
    });
    eventBus.on<UpdateBatteryPercent>().listen((event) async {
      percent = event.battery;
      update();
    });
    getBatteryPercentage(UserData().defaultCollarInfo);
    // manager = _initClusterManager();
    //   if(event.tab == 2) {
    //     if (BaseData().placeRefresh) {
    //       print('--------开始刷新RefreshPlaceEvent------------');
    //       BaseData().placeRefresh = false;
    //       // 初始进入时候就开始绘制 markers
    //       // await getData();
    //       // update();
    //     }
    //   }
    // });
    WidgetsBinding.instance.addPostFrameCallback((_) {
      getData();
    });
  }

  void updateMarkers(Set<Marker> markers) {
    print('Updated ${markers.length} markers');
    markers_main.clear();
    markers.forEach((element) {
      markers_main[element.markerId] = element;
    });
    update();
  }

  openMapModeTapIndex(int tapIndex) {
    //关闭当前显示的标签
    showSelectedInfo.value = false;
    mapDisplayModeIndex.value = tapIndex;

    //打开聊天
    if (tapIndex == 0) {
      openChatMode();
      polylines.clear();
    }

    //打开寻猫信息发布
    if (tapIndex == 1) {
      openFindMode();
      polylines.clear();
    }

    //打开路径规划
    if (tapIndex == 2) {
      openLineMode();
    }
  }

  openChatMode() {
    getData();

  }

  openFindMode() {
    getHelpData();
  }

  openLineMode() {


    manager.setItems(<Place>[]);
    dateOfIndex.value = 0;
    addPolyDayline();
  }

  onMapCreated(GoogleMapController controller) {
    controller.setMapStyle(FStyle.mapStyle);

    if (!isFirstStart) {
      isFirstStart = true;
      manager.setMapId(controller.mapId);
      gMapCtrl.complete(controller);
    }
  }

  //打开配种模式
  openFindLoveModeShow() async {
    if (openFindLoveMode.value == 2) {
      openFindLoveMode.value = 0;
    }

    if (UserData().defaultPetInfo.gender > 2) {
      FTips.toast("The current pet is spayed");
      return;
    }

    if (UserData().defaultPetInfo != null) {
      showSelectedInfo.value = false;
      openFindLoveMode.value = 1;
      PetInfo petInfo = UserData().defaultPetInfo;
      Map<String, dynamic> params = {
        'lo': _petLo,
        'la': _petLa,
        'family': petInfo.family,
        'breed_id': petInfo.breed_id,
        'gender': petInfo.gender == 1 ? 0 : 1,
      };

      List<GPSInfo> lovePetList = await FComposer.compose<List<GPSInfo>>(
          FService.neighbours(params),
          FRequestCallback(
              // 将周边所有猫的位置转化为 list，若 null 则空数组
              parse: (data) {
                    return GPSInfo.listFromJson(data['list']);
                  } ??
                  <GPSInfo>[]));
      Future.delayed(const Duration(seconds: 1), () async {
        openFindLoveMode.value = 2;
        GPSInfo gpsInfo = lovePetList.last;
        var la = gpsInfo.gps.la;
        var lo = gpsInfo.gps.lo;
        final GoogleMapController mapCtrl = await gMapCtrl.future;
        mapCtrl.animateCamera(
          CameraUpdate.newCameraPosition(CameraPosition(
            target: LatLng(la, lo),
            zoom: 20.0,
          )),
        );
      });
    } else {
      FTips.toast("The current pet does not exist");
    }
  }

  getInfoList()  {
    List userPet = UserData().petInfoList.map((e) => e.petId).toList();

    GPSInfo defaultPetInfo =  allGpsInfo.where((element) {
      return (element.pet.petId ==  UserData().defaultPetInfo.petId);
    }).toList().first;


    allGpsInfo.removeWhere((element) {
      return userPet.contains(element.pet.petId);
    });

    manager.setItems(<Place>[]);
    nearPetItems = allGpsInfo.map((element) {
      element.pet.la = element.gps.la;
      element.pet.lo = element.gps.lo;
      return Place(
          icon: element.pet.avt,
          name: element.pet.name,
          petId: element.pet.petId,
          status: element.pet.status,
          isChatItem: true,
          isHelpItem: false,
          latLng: LatLng(element.gps.la, element.gps.lo));
    }).toList();
    // infoList.clear();

    if (UserData().defaultCollarInfo == null) {
      nearPetItems.add(Place(
          icon: UserData().defaultPetInfo.avt,
          name: UserData().defaultPetInfo.name,
          petId: UserData().defaultPetInfo.petId,
          status: UserData().defaultPetInfo.status,
          isChatItem: true,
          isHelpItem: false,
          latLng: LatLng(UserData().currentPosition.latitude, UserData().currentPosition.longitude)));
    }else{
      if(defaultPetInfo !=null){
        nearPetItems.add(Place(
            icon: defaultPetInfo.pet.avt,
            name: defaultPetInfo.pet.name,
            petId: defaultPetInfo.pet.petId,
            status: defaultPetInfo.pet.status,
            isChatItem: true,
            isHelpItem: false,
            latLng: LatLng(defaultPetInfo.gps.la, defaultPetInfo.gps.lo)));
      }
    }

    items =  defraggingArrayDuplication(nearPetItems);


    //  items.removeWhere((element) {
    //   return  element.name == 'tyy6';
    // });
    for(Place place in items){
      print("=============>地图定位点"+place.name + place.latLng.toString());
    }


    updateChatMark();
    // await Future.delayed(Duration(milliseconds: 500));
    manager.setItems(items);
  }


  List<Place> defraggingArrayDuplication(List<Place> list){
    Map location = {};
    return list.map((e) {
      // 114.0262049
      String key = e.latLng.toString();
      if(location.keys.contains(key)){
       int index  = list.indexOf(e) *4;
      String la =  (NumUtil.getNumByValueDouble(e.latLng.latitude, 5)).toString() + index.toString();
       String lo = (NumUtil.getNumByValueDouble(e.latLng.longitude, 5)).toString() + index.toString();
       // LatLng lat =
       return Place(
           icon: e.icon,
           name: e.name,
           petId: e.petId,
           status:e.status,
           isChatItem: true,
           isHelpItem: false,
           latLng: LatLng(double.parse(la),  double.parse(lo)));
      }else{
        location[key] = "1";
        return Place(
            icon: e.icon,
            name: e.name,
            petId: e.petId,
            status:e.status,
            isChatItem: true,
            isHelpItem: false,
            latLng: LatLng( NumUtil.getNumByValueDouble(e.latLng.latitude, 8),  NumUtil.getNumByValueDouble(e.latLng.longitude, 8)));
      }


    }).toList();
  }

  updateChatMark() async {
    infoList.value = allGpsInfo
        .map((element) => MarkerInfo(
            key: Key(
                'MarkerInfo${selectId.value} ${chat.value} ${element.pet.petId} $isNew'),
            info: element,
            isChat: chat.value,
            isSelect: (selectedPetInfo.value.petId ?? "") == element.pet.petId,
            getBitmapImage: (img) {
              print('addMarker');
              iconMap[element.pet.petId] = BitmapDescriptor.fromBytes(img);
            }))
        .toList();
    if(UserData().defaultCollarInfo ==null){
      infoList.add(MarkerInfo(
          key: Key(
              'MarkerInfo${selectId.value} ${chat.value} ${GPSInfo(pet: UserData().defaultPetInfo).pet.petId} $isNew'),
          info: GPSInfo(pet: UserData().defaultPetInfo),
          isChat: chat.value,
          isSelect: (selectedPetInfo.value.petId ?? "") == GPSInfo(pet: UserData().defaultPetInfo).pet.petId,
          getBitmapImage: (img) {
            print('addMarker');
            iconMap[GPSInfo(pet: UserData().defaultPetInfo).pet.petId] = BitmapDescriptor.fromBytes(img);
          }));
    }


    update();
    await Future.delayed(Duration(milliseconds: 500));
    // manager.updateMarkers;
    manager.updateMap();
  }

  updateHelpMark() {
    infoList.value = allHelpGpsInfo
        .map((element) => SeekHelpMarker(
            key: Key('SeekHelpMarker${element.petId}'),
            isSelect: (selectedPetInfo.value.petId ?? "") == element.petId,
            info: element,
            getBitmapImage: (img) {
              print('addMarker');
              // 添加头像 markers
              iconLostMap[element.petId] = BitmapDescriptor.fromBytes(img);
            }))
        .toList();
    update();
    manager.updateMap();
  }

  getLostInfoList() {
    manager.setItems(<Place>[]);
    lostPetItems = allHelpGpsInfo
        .map((element) => Place(
            icon: element.avt,
            name: element.name,
            petId: element.petId,
            isHelpItem: true,
            isChatItem: false,
            title: element.title,
            reward: element.reward,
            latLng: LatLng(element.la, element.lo)))
        .toList();
    updateHelpMark();
    items = lostPetItems;
    manager.setItems(lostPetItems);
  }

  //获取附近的宠物的位置
  getData({Map<String, dynamic> data}) async {
    FLoading.show();
    double lo, la;
    print(UserData().defaultCollarInfo);
    if (UserData().defaultCollarInfo != null &&
        UserData().defaultCollarInfo.cid != null) {
      gpsInfo.value = await FComposer.compose(
          FService.myCatGps(UserData().defaultPetInfo.petId),
          FRequestCallback(parse: (data) {
        return GPSInfo.fromJson(data);
      }));
      print(gpsInfo.value);
      Gps gps = gpsInfo.value.gps;
      if (gps != null) {
        lo = gpsInfo.value.gps.lo;
        la = gpsInfo.value.gps.la;
      } else {
        lo = UserData().currentPosition.longitude;
        la = UserData().currentPosition.latitude;
      }
    } else {
      lo = UserData().currentPosition.longitude;
      la = UserData().currentPosition.latitude;
      print('项圈不存在，或者用户当前位置下的猫 lo = $lo la = $la');
    }

    Map<String, dynamic> params = {
      'lo': lo,
      'la': la,
    };

    //当前位置赋值
    _petLo = lo;
    _petLa = la;

    if (data != null) {
      params.addAll(data);
    }

    allGpsInfo.value = await FComposer.compose<List<GPSInfo>>(
        FService.neighbours(params),
        FRequestCallback(
            // 将周边所有猫的位置转化为 list，若 null 则空数组
            parse: (data) {
                  return GPSInfo.listFromJson(data['list']);
                } ??
                <GPSInfo>[]));



    print(allGpsInfo.value);
    print("Breakpoint Test ?????????");

    if (FUtil.isNotEmptyList(allGpsInfo)) {
      // 如果 allGpsInfo 不是空数组，则绘制每一个 marker；else 空地图自动定位
      getInfoList();
      final GoogleMapController mapCtrl = await gMapCtrl.future;
      mapCtrl.animateCamera(
        CameraUpdate.newCameraPosition(CameraPosition(
          target: LatLng(la, lo),
          zoom: 17,
        )),
      );
    } else {
      final GoogleMapController mapCtrl = await gMapCtrl.future;
      mapCtrl.animateCamera(
        CameraUpdate.newCameraPosition(CameraPosition(
          target: LatLng(UserData().currentPosition.latitude,
              UserData().currentPosition.longitude),
          zoom: 12,
        )),
      );
    }
    // await addSelfMarker();
    FLoading.dismiss();
  }

  onMarkerTapped(MarkerId markerId) async {
    print('onMarkerTapped markerId = $markerId');
    selectId.value = markerId.value;
    isTouchMySelf.value = false;
    if (selectId.value != UserData().defaultPetInfo.petId) {
      focusing.value = false;
    }
    if (chat.value && selectId.value != UserData().defaultPetInfo.petId) {
      selectedPetInfo.value = selectGPSInfo.pet;
      showSelectedInfo.value = true;
      genderStr.value = selectedPetInfo.value.genderString;
      getUserFollowStatus(selectGPSInfo.pet.petId);
      addressGeocoder();
    } else {
      isTouchMySelf.value = true;


      if(selectId ==  UserData().defaultPetInfo.petId){
        selectedPetInfo.value =  UserData().defaultPetInfo;
      }else{
        selectedPetInfo.value = selectGPSInfo.pet;
      }

      addressGeocoder();
      showSelectedInfo.value = true;
    }
    updateChatMark();
  }

  onHelpMarkerTapped(MarkerId markerId) async {
    print('onHelpMarkerTapped markerId = $markerId');
    selectId.value = markerId.value;
    isTouchMySelf.value = false;
    // if (chat.value && selectId.value != UserData().defaultPetInfo.petId) {
      LostPetGpsInfo lostPet = selectHelpInfo;
      selectedPetInfo.value = PetInfo(
          petId: lostPet.petId,
          name: lostPet.name,
          family: lostPet.family,
          avt: lostPet.avt,
          breed: lostPet.breed,
          lo: lostPet.lo,
          la: lostPet.la,
          lostTs:  (double.parse(lostPet.lostTs)*1000).toString(),
          reward: lostPet.reward,
          userId: lostPet.userId,
          gender: lostPet.gender);
      showSelectedInfo.value = true;
      genderStr.value = selectedPetInfo.value.genderString;
      lostPetInfoLostTs.value = (double.parse(lostPet.lostTs)*1000).toInt();
      getUserLostFollowStatus(lostPet.petId);
      addressGeocoder();
    // } else {
    //   showSelectedInfo.value = false;
    // }
    updateHelpMark();
  }

  getHelpData({Map<String, dynamic> data}) async {
    FLoading.show();
    if (UserData().currentPosition == null) {
      FTips.toast("Failed to obtain the latitude and longitude");
      return;
    }

    double lo, la;
    lo = UserData().currentPosition.longitude;
    la = UserData().currentPosition.latitude;

    allHelpGpsInfo.value = await FComposer.compose<List<LostPetGpsInfo>>(
        FService.getNeighborLost(lo.toString(), la.toString()),
        FRequestCallback(
            // 将周边所有猫的位置转化为 list，若 null 则空数组
            parse: (data) {
                  return LostPetGpsInfo.listFromJson(data['list']);
                } ??
                <GPSInfo>[]));
    print(allHelpGpsInfo.value);
    print("Breakpoint Test ?????????");
    print('allHelpGpsInfo = ${allHelpGpsInfo?.length}');
    if (FUtil.isNotEmptyList(allHelpGpsInfo)) {
      // 如果 allGpsInfo 不是空数组，则绘制每一个 marker；else 空地图自动定位
      getLostInfoList();
      final GoogleMapController mapCtrl = await gMapCtrl.future;
      mapCtrl.animateCamera(
        CameraUpdate.newCameraPosition(CameraPosition(
          target: LatLng(la, lo),
          zoom: 12.0,
        )),
      );
    }
    FLoading.dismiss();
  }

  clickFocusing() async {
    await UserData().getCurrentPosition();
    if (UserData().currentPosition == null) {
      FTips.toast("Failed to obtain the latitude and longitude");
      return;
    }

    if (focusing.value) {
      return;
    }
    focusing.value = true;
    final GoogleMapController mapCtrl = await gMapCtrl.future;

    if (UserData().defaultCollarInfo != null && UserData().defaultCollarInfo .lo!= 0 &&UserData().defaultCollarInfo .la!= 0)  {
      selectId.value = UserData().defaultCollarInfo.petId;
      mapCtrl.animateCamera(CameraUpdate.newCameraPosition(CameraPosition(
          target: LatLng(
              UserData().defaultCollarInfo.la, UserData().defaultCollarInfo.lo),
          zoom: 20)));
    } else {
      FTips.toast("The device is offline.");
      mapCtrl.animateCamera(CameraUpdate.newCameraPosition(CameraPosition(
          target: LatLng(UserData().currentPosition.latitude,
              UserData().currentPosition.longitude),
          zoom: 20)));
    }

    Future.delayed(Duration(seconds: 2), () => focusing.value = false);
    //getInfoList();
    print('openSearch.value = ${openSearch.value}');
  }

  clickChat() async {
    polylines.clear();
    chat.value = !chat.value;
    openSearch.value = false;
    hospital.value = false;
    // getInfoList();
    update();
  }

  void onCameraMove(CameraPosition position) {
    _currentMapPosition = position.target;
  }

  void cameraIdle() {
    manager.updateMap;
    print(
        'onCameraMove = ${_currentMapPosition?.latitude} ${_currentMapPosition?.longitude}');
  }


  addPolyDayline() async {
    manager.setItems(<Place>[]);
    FLoading.show();
    int duration = 24;
    polylines.clear();
    Map res = await FComposer.compose<Map>(
            FService.track(UserData().defaultCollarInfo.petId, duration),
            FRequestCallback( parse: (data) {
              return data;
            })) ??
        {};
    stepNum.value =  res['step'].toString();
    polyGpsList.value = Gps.listFromJson(res['list']);
    currentPolylineId++;
    List<LatLng> list =
        polyGpsList.map((element) => LatLng(element.la, element.lo)).toList();
    _updateLatLng(list);
    final PolylineId polylineId = PolylineId('polyline_id_$currentPolylineId');
    final Polyline polyline = polylineSource(polylineId, list);
    polylines[polylineId] = polyline;
    DateTime dateTime= DateTime.now();
    DateTime dateTime1= DateTime.now().subtract(Duration(days: 1));
    if (list.isNotEmpty) {
      infoList.clear();
      infoList.value =
      [
        StartMark(
            key: Key(
                'MarkerInfo${selectId.value} ${chat.value} ${"888"} $isNew $dateTime1'),
            date:DateTimeUtil.timeShowLocationStr(dateTime1) ,
            image:"",
            getBitmapImage: (img) {
              print('addMarker');
              iconLocationMap["888"] = BitmapDescriptor.fromBytes(img);
            }),
        StartMark(
            key: Key(
                'MarkerInfo${selectId.value} ${chat.value} ${"999"} $isNew $dateTime'),
            date:DateTimeUtil.timeShowLocationStr(dateTime) ,
            image:UserData().defaultPetInfo.avt,
            getBitmapImage: (img) {
              print('addMarker');
              iconLocationMap["999"] = BitmapDescriptor.fromBytes(img);
            })
      ];
      manager.setItems(<Place>[
        Place(
          latLng: list.first,
          petId:"888",
        ),
        Place(
          latLng: list.last,
          petId: "999",
        ),
      ]);
    }
    update();
    FLoading.dismiss();
  }

  addPolyWeekline() async {
    manager.setItems(<Place>[]);
    FLoading.show();
    polylines.clear();
    int duration = 24 * 7;
    Map res = await FComposer.compose<Map>(
        FService.track(UserData().defaultCollarInfo.petId, duration),
        FRequestCallback( parse: (data) {
          return data;
        })) ??
        {};
    stepNum.value =  res['step'].toString();
    polyGpsList.value = Gps.listFromJson(res['list']);

    print('polyGpsList = ${polyGpsList.length}');
    currentPolylineId++;
    List<LatLng> list =
        polyGpsList.map((element) => LatLng(element.la, element.lo)).toList();
    _updateLatLng(list);
    final PolylineId polylineId = PolylineId('polyline_id_$currentPolylineId');
    final Polyline polyline = polylineSource(polylineId, list);
    polylines[polylineId] = polyline;
    DateTime dateTime= DateTime.now();
    DateTime dateTime1= DateTime.now().subtract(Duration(days: 7));
    if (list.isNotEmpty) {
      infoList.clear();
      infoList.value =
          [
            StartMark(
                key: Key(
                    'MarkerInfo${selectId.value} ${chat.value} ${"18888"} $isNew $dateTime1'),
                date:DateTimeUtil.timeShowLocationStr(dateTime1) ,
                image:"",
                getBitmapImage: (img) {
                  print('addMarker');
                  iconLocationMap["18888"] = BitmapDescriptor.fromBytes(img);
                }),
            StartMark(
                key: Key(
                    'MarkerInfo${selectId.value} ${chat.value} ${"19999"} $isNew $dateTime'),
                date:DateTimeUtil.timeShowLocationStr(dateTime) ,
                image:UserData().defaultPetInfo.avt,
                getBitmapImage: (img) {
                  print('addMarker');
                  iconLocationMap["19999"] = BitmapDescriptor.fromBytes(img);
                })
          ];
      // await Future.delayed(Duration(milliseconds: 500));
      manager.setItems(<Place>[
        Place(
          latLng: list.first,
          petId:"18888",
        ),
        Place(
          latLng: list.last,
          petId: "19999",
        ),
      ]);
    }
    update();
    FLoading.dismiss();
  }

  addPolyMonthline() async {
    FLoading.show();
    polylines.clear();
    int duration = 24 * 30;
    polylines.clear();
    Map res = await FComposer.compose<Map>(
        FService.track(UserData().defaultCollarInfo.petId, duration),
        FRequestCallback( parse: (data) {
          return data;
        })) ??
        {};
    stepNum.value =  res['step'].toString();
    polyGpsList.value = Gps.listFromJson(res['list']);
    print('polyGpsList = ${polyGpsList.length}');
    currentPolylineId++;
    List<LatLng> list =
        polyGpsList.map((element) => LatLng(element.la, element.lo)).toList();
    _updateLatLng(list);
    final PolylineId polylineId = PolylineId('polyline_id_$currentPolylineId');
    final Polyline polyline = polylineSource(polylineId, list);
    polylines[polylineId] = polyline;
    DateTime dateTime= DateTime.now();
    DateTime dateTime1= DateTime.now().subtract(Duration(days: 30));
    if (list.isNotEmpty) {
      infoList.clear();
      infoList.value =
      [
        StartMark(
            key: Key(
                'MarkerInfo${selectId.value} ${chat.value} ${"8888"} $isNew $dateTime1'),
            date:DateTimeUtil.timeShowLocationStr(dateTime1) ,
            image:"",
            getBitmapImage: (img) {
              print('addMarker');
              iconLocationMap["8888"] = BitmapDescriptor.fromBytes(img);
            }),
        StartMark(
            key: Key(
                'MarkerInfo${selectId.value} ${chat.value} ${"9999"} $isNew $dateTime'),
            date:DateTimeUtil.timeShowLocationStr(dateTime) ,
            image:UserData().defaultPetInfo.avt,
            getBitmapImage: (img) {
              print('addMarker');
              iconLocationMap["9999"] = BitmapDescriptor.fromBytes(img);
            })
      ];

      manager.setItems(<Place>[
        Place(
          latLng: list.first,
          petId:"8888",
        ),
        Place(
          latLng: list.last,
          petId: "9999",
        ),
      ]);
    }
    update();
    FLoading.dismiss();
  }

  polylineSource(PolylineId polylineId, List<LatLng> list) {
    return Polyline(
      polylineId: polylineId,
      consumeTapEvents: false,
      //  patterns: [PatternItem.dot],
      color: FColor.colorBlue6C8AF4,
      width: 10,
      points: list,
    );
  }

  setContext(BuildContext context) {
    this.context = context;
  }

  _updateLatLng(List<LatLng> list) async {
    if (list.isEmpty) return;
    print('_updateLatLng');
    final GoogleMapController mapCtrl = await gMapCtrl.future;
    double minLat = list[0].latitude;
    double minLng = list[0].longitude;
    double maxLat = list[0].latitude;
    double maxLng = list[0].longitude;
    list.forEach((element) {
      if (minLat > element.latitude) {
        minLat = element.latitude;
      }
      if (maxLat < element.latitude) {
        maxLat = element.latitude;
      }
      if (minLng > element.longitude) {
        minLng = element.longitude;
      }
      if (maxLng < element.longitude) {
        maxLng = element.longitude;
      }
    });
    print(
        'minLat = $minLat minLng = $minLng maxLat = $maxLat maxLng = $maxLng');
    LatLngBounds bounds = LatLngBounds(
      southwest: LatLng(minLat, minLng),
      northeast: LatLng(maxLat, maxLng),
    );
    if (FUtil.lengthOfList(list) == 1) {
      print('------CameraPosition------');

      mapCtrl.animateCamera(CameraUpdate.newCameraPosition(CameraPosition(
        target: LatLng(minLat, minLng),
        zoom: 16,
      )));
    } else {
      print('------bounds------');

      mapCtrl.animateCamera(
        CameraUpdate.newLatLngBounds(bounds, 100),
      );
    }
    print('------------');
    update();
  }

  itemChatClick(PetInfo petInfo) {
    if(selectedPetInfo.value.busi == 1){
      FTips.toast("You can't do this with your own pet");
      return;
    }
    if (petInfo == null) return;
    if (mapDisplayModeIndex.value == 0) {
      ChatBottomSheet.show(
          context,
          selectGPSInfo.pet.petId,
          selectGPSInfo.pet.petId,
          selectGPSInfo.pet.avt,
          selectGPSInfo.pet.name);
    }
    if (mapDisplayModeIndex.value == 1) {
      FRoute.push(FRoute.catLostMain, arguments: {"petId": petInfo.petId});
    }
  }

  getUserFollowStatus(String id) {
    followPetStatus.value = UserData().followingList.contains(id);
  }

  getUserLostFollowStatus(String id) {
    collectionLostStatus.value = UserData().collectionLostPetInfo.contains(id);
  }

  focusChatPet() async {
    if(selectedPetInfo.value.busi == 1){
      FTips.toast("You can't do this with your own pet");
      return;
    }
    FLoading.show();
    if (followPetStatus.value) {
      SimpleConfirmDialog.show(
          context: context,
          content: 'Your friend will disappear from the list',
          onOK: () async {
            await FComposer.compose(
                FService.deleteFollow(selectedPetInfo.value.petId),
                FRequestCallback(onSuccess: (d) {
                  followPetStatus.value = false;
                  UserData().followingList.remove(selectedPetInfo.value.petId);
                }, parse: (data) {
                  return data;
                }));
          },
          title: 'Unfollow?');
    } else {
      await FComposer.compose(
          FService.follow(selectedPetInfo.value.petId),
          FRequestCallback(onSuccess: (d) {
            followPetStatus.value = true;
            UserData().followingList.add(selectedPetInfo.value.petId);
          }, parse: (data) {
            return data;
          }));
    }
    FLoading.dismiss();
  }

  //关注
  focusLostInfo() async {
    FLoading.show();
    if (collectionLostStatus.value) {
      await FComposer.compose(
          FService.cancelCollection(selectedPetInfo.value.petId),
          FRequestCallback(onSuccess: (d) {
            collectionLostStatus.value = false;
            UserData().collectionLostPetInfo.remove(selectedPetInfo.value.petId);
          }, parse: (data) {
            return data;
          }));
    } else {
      await FComposer.compose(
          FService.collectLost(selectedPetInfo.value.petId),
          FRequestCallback(onSuccess: (d) {
            collectionLostStatus.value = true;
            UserData().collectionLostPetInfo.add(selectedPetInfo.value.petId);
          }, parse: (data) {
            return data;
          }));
    }
    FLoading.dismiss();
  }

  addressGeocoder() async {
    List<Placemark> placemarks = await placemarkFromCoordinates(
        double.parse("${selectedPetInfo.value.la}"),
        double.parse("${selectedPetInfo.value.lo}"),
        localeIdentifier: "en");
    if (placemarks.isNotEmpty)
      (selectedPetInfoAddress.value =
          '${placemarks.first.name}, ${placemarks.first.administrativeArea}');
  }

  String getDistance(num la, num lo) {
    if (UserData().currentPosition == null) {
      FTips.toast("Failed to obtain the latitude and longitude");
      return "";
    }
    return FUtil.getDistanceUnit(la, lo, UserData().currentPosition.latitude,
        UserData().currentPosition.longitude);
  }

  changeState(String stas) async {
    upLocalStatus(stas);
    await FComposer.compose(
        FService.updatePetStatus(UserData().defaultPetInfo.petId, stas),
        FRequestCallback(onSuccess: (data) async {
          await UserData().updatePetInfoList();
          // eventBus.fire(UpdatePetInfoEvent());
        }, parse: (data) {
          return data;
        }));
  }

  upLocalStatus(String stas) async{
    UserData().defaultPetInfo.status = stas;
    GPSInfo element = allGpsInfo
        .firstWhere((e) => e.pet.petId == UserData().defaultPetInfo.petId);
    element.pet.status = stas;
    updateChatMark();
  }

  @override
  onClose() async {
    final GoogleMapController mapCtrl = await gMapCtrl.future;
    mapCtrl.dispose();
  }
}

class Place with ClusterItem {
  final String name;
  final LatLng latLng;
  final String icon;
  final String petId;
  final String status;
  final String title;
  final int reward;
  final bool isChatItem;
  final bool isHelpItem;
  final String color;

  Place(
      {this.isChatItem,
      this.isHelpItem,
      this.title,
      this.reward,
      this.icon,
      this.petId,
      this.name,
      this.latLng,
      this.color,
      this.status});

  @override
  LatLng get location => latLng;
}
