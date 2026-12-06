import 'package:followcat/common/pet_labels.dart';
import 'dart:async';

import 'package:common_utils/common_utils.dart';
import 'package:flutter/material.dart' hide Image;
import 'package:flutter_datetime_picker_plus/flutter_datetime_picker_plus.dart';
import 'package:followcat/page/place/start_mark.dart';
import 'package:geocoding/geocoding.dart';
import 'package:followcat/compat/cluster_compat.dart';
import 'package:followcat/page/chat/chat_bottom_sheet.dart';
import '../../base_widget/f_tips.dart';
import '../../base_widget/simple_confirm_dialog.dart';
import '../../common/f_color.dart';
import 'package:followcat/core/event_bus.dart';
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
import 'package:flutter/cupertino.dart' hide Image;
import 'package:followcat/data/app_controller.dart';
import 'package:followcat/data/observable.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart'
    hide Cluster, ClusterManager;

import 'marker_info.dart';
import 'seek_help_marker.dart';
import '../../model/lost_pet_gps_info.dart';
import 'package:followcat/core/subscriptions.dart';
import 'package:followcat/data/social_store.dart';
import 'package:followcat/data/location_service.dart';
import 'package:followcat/data/pet_store.dart';

class PlaceLogic extends AppController with SubscriptionTracker {
  //地图相关
  // var pinPillPosition = (-300.0).obs;
  final ObservableList<Widget> catInfo = ObservableList<Widget>();

  final ObservableMap<MarkerId, Marker> markersChat =
      ObservableMap<MarkerId, Marker>();
  final ObservableMap<MarkerId, Marker> markersHelp =
      ObservableMap<MarkerId, Marker>();
  final ObservableMap<PolylineId, Polyline> polylines =
      ObservableMap<PolylineId, Polyline>();
  final Observable<bool> hospital = Observable<bool>(false);
  final Observable<bool> chat = Observable<bool>(true);
  final Observable<bool> help = Observable<bool>(true);
  final Observable<bool> focusing = Observable<bool>(false);
  final ObservableList<PetInfo> petList = ObservableList<PetInfo>();
  final Observable<GPSInfo> gpsInfo = Observable<GPSInfo>(GPSInfo());
  final Observable<LostPetGpsInfo> lostGpsInfo =
      Observable<LostPetGpsInfo>(LostPetGpsInfo());
  var defaultGpsInfo = GPSInfo();
  final ObservableList<GPSInfo> allGpsInfo = ObservableList<GPSInfo>();
  final ObservableList<LostPetGpsInfo> allHelpGpsInfo =
      ObservableList<LostPetGpsInfo>();
  final Observable<String> selectId = Observable<String>('');
  final ObservableList<Widget> infoList = ObservableList<Widget>();
  bool isFirstStart = false;

  List<Place> lostPetItems = [];
  List<Place> nearPetItems = [];

  final ObservableList<Gps> polyGpsList = ObservableList<Gps>();
  final Observable<bool> openSearch = Observable<bool>(false);
  final ObservableList<AnimalType> animalType =
      ObservableList<AnimalType>(); //选择的类型
  final Observable<String> id = Observable<String>('');
  final Observable<bool> showSelectedInfo = Observable<bool>(false); //显示卡片
  final Observable<int> openFindLoveMode = Observable<int>(0); //打开配种模式
  final Observable<PetInfo> selectedPetInfo =
      Observable<PetInfo>(PetInfo()); //卡片显示的资料Model
  final Observable<String> selectedPetInfoAddress = Observable<String>("");
  final Observable<int> lostPetInfoLostTs = Observable<int>(0);
  final Observable<int> mapDisplayModeIndex = Observable<int>(0); //地图头部三个标签
  final Observable<int> dateOfIndex = Observable<int>(0);
  final Observable<String> stepNum = Observable<String>("0");
  final Observable<String> genderStr = Observable<String>("");
  final Observable<TimePickerModel> timerDate =
      Observable<TimePickerModel>(TimePickerModel());

  List<LostPetGpsInfo> collectionLostPetInfoItem = [];

  List<UserPet> followList = [];

  final Observable<bool> followPetStatus = Observable<bool>(false);
  final Observable<bool> collectionLostStatus = Observable<bool>(false);

  Map<String, BitmapDescriptor> iconMap = {};
  Map<String, BitmapDescriptor> iconLostMap = {};
  Map<String, BitmapDescriptor> iconLocationMap = {};
  //当前宠物或者定位的中心位置
  double _petLo = 0.0;
  double _petLa = 0.0;

  final Observable<bool> isTouchMySelf = Observable<bool>(false);

  late ClusterManager manager;
  Set<Marker> markers = {};
  final ObservableMap<MarkerId, Marker> markersMain =
      ObservableMap<MarkerId, Marker>();

  List<Place> items = [];
  CameraPosition parisCameraPosition =
      const CameraPosition(target: LatLng(48.856613, 2.352222), zoom: 12.0);

  final ObservableMap<MarkerId, Marker> generatedMapMarkers =
      ObservableMap<MarkerId, Marker>();

  final Map<int, String> tracktType = {
    0: "Last Day",
    1: "Last Week",
    2: "Last Month"
  };
  int isNew = 0;
  int currentPolylineId = 0;

  String get selectAnimalType {
    String t = '';
    for (var element in animalType) {
      t = element.name!;
    }
    return t;
  }

  String onTraceDraw = "";
  late BuildContext context;
  Completer<GoogleMapController> gMapCtrl = Completer();

  CameraPosition mapCenter = const CameraPosition(
    target: LatLng(22.75398559, 113.9257981),
    zoom: 3,
  );

  GPSInfo get selectGPSInfo =>
      allGpsInfo.firstWhere((element) => element.pet?.petId == selectId.value);

  LostPetGpsInfo get selectHelpInfo =>
      allHelpGpsInfo.firstWhere((element) => element.petId == selectId.value);

  inputId(v) {
    id.value = v;
  }

  var percent = 0;

  Future getBatteryPercentage(CollarInfo item) async {
    percent = await FComposer.compose(FService.particularCollar(item.cid),
        FRequestCallback(
      parse: (data) {
        // AppLog.d("电池的电量是: " + data['battery'].toString());
        return data['battery'];
      },
    ));
    return percent;
  }

  /// Every observable the page reads; Obx tracked these individually, the page
  /// now listens to this merged list instead.
  late final Listenable listenable = Listenable.merge(<Listenable>[
    catInfo,
    markersChat,
    markersHelp,
    polylines,
    hospital,
    chat,
    help,
    focusing,
    petList,
    gpsInfo,
    lostGpsInfo,
    allGpsInfo,
    allHelpGpsInfo,
    selectId,
    infoList,
    polyGpsList,
    openSearch,
    animalType,
    id,
    showSelectedInfo,
    openFindLoveMode,
    selectedPetInfo,
    selectedPetInfoAddress,
    lostPetInfoLostTs,
    mapDisplayModeIndex,
    dateOfIndex,
    stepNum,
    genderStr,
    timerDate,
    followPetStatus,
    collectionLostStatus,
    isTouchMySelf,
    markersMain,
    generatedMapMarkers
  ]);

  @override
  onInit() async {
    super.onInit();
    bind(eventBus.on<SwitchPetChatEvent>(), (event) async {
      openMapModeTapIndex(0);
      update();
      // getInfoList();
      // updateChatMark();
    });
    bind(eventBus.on<UpdatePetInfoEvent>(), (event) async {
      update();
    });
    bind(eventBus.on<UploadLostMapPetEvent>(), (event) async {
      openFindMode();
    });
    bind(eventBus.on<UpdateBatteryPercent>(), (event) async {
      percent = event.battery;
      update();
    });
    getBatteryPercentage(PetStore().defaultCollarInfo);
    // manager = _initClusterManager();
    //   if(event.tab == 2) {
    //     if (AppUiState().placeRefresh) {
    //       AppLog.d('--------开始刷新RefreshPlaceEvent------------');
    //       AppUiState().placeRefresh = false;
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
    markersMain.clear();
    for (var element in markers) {
      markersMain[element.markerId] = element;
    }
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
    if (isFirstStart) {
      isFirstStart = true;
      manager.setMapId(controller);
      gMapCtrl.complete(controller);
    }
  }

  //打开配种模式
  openFindLoveModeShow() async {
    if (openFindLoveMode.value == 2) {
      openFindLoveMode.value = 0;
    }

    if ((PetStore().defaultPetInfo.gender ?? 0) > 2) {
      FTips.toast("The current pet is spayed");
      return;
    }

    showSelectedInfo.value = false;
    openFindLoveMode.value = 1;
    PetInfo petInfo = PetStore().defaultPetInfo;
    Map<String, dynamic> params = {
      'lo': _petLo,
      'la': _petLa,
      'family': petInfo.family,
      'breed_id': petInfo.breedId,
      'gender': petInfo.gender == 1 ? 0 : 1,
    };

    List<GPSInfo> lovePetList = await FComposer.compose<List<GPSInfo>>(
            FService.neighbours(params), FRequestCallback(
                // 将周边所有猫的位置转化为 list，若 null 则空数组
                parse: (data) {
          return GPSInfo.listFromJson(data['list']);
        })) ??
        <GPSInfo>[];
    Future.delayed(const Duration(seconds: 1), () async {
      openFindLoveMode.value = 2;
      GPSInfo gpsInfo = lovePetList.last;
      var la = gpsInfo.gps?.la;
      var lo = gpsInfo.gps?.lo;
      final GoogleMapController mapCtrl = await gMapCtrl.future;
      mapCtrl.animateCamera(
        CameraUpdate.newCameraPosition(CameraPosition(
          target: LatLng(la!, lo!),
          zoom: 20.0,
        )),
      );
    });
  }

  getInfoList() {
    List userPet = PetStore().petInfoList.map((e) => e.petId).toList();

    GPSInfo defaultPetInfo = allGpsInfo
        .where((element) {
          return (element.pet?.petId == PetStore().defaultPetInfo.petId);
        })
        .toList()
        .first;

    allGpsInfo.removeWhere((element) {
      return userPet.contains(element.pet?.petId);
    });

    manager.setItems(<Place>[]);
    nearPetItems = allGpsInfo.map((element) {
      element.pet?.la = element.gps?.la;
      element.pet?.lo = element.gps?.lo;
      return Place(
          icon: element.pet?.avt,
          name: element.pet?.name,
          petId: element.pet?.petId,
          status: element.pet?.status,
          isChatItem: true,
          isHelpItem: false,
          latLng: LatLng(element.gps?.la ?? 0.0, element.gps?.lo ?? 0.0));
    }).toList();
    // infoList.clear();

    nearPetItems.add(Place(
        icon: defaultPetInfo.pet?.avt,
        name: defaultPetInfo.pet?.name,
        petId: defaultPetInfo.pet?.petId,
        status: defaultPetInfo.pet?.status,
        isChatItem: true,
        isHelpItem: false,
        latLng: LatLng(
            defaultPetInfo.gps?.la ?? 0.0, defaultPetInfo.gps?.lo ?? 0.0)));

    items = defraggingArrayDuplication(nearPetItems);

    //  items.removeWhere((element) {
    //   return  element.name == 'tyy6';
    // });
    updateChatMark();
    // await Future.delayed(Duration(milliseconds: 500));
    manager.setItems(items);
  }

  List<Place> defraggingArrayDuplication(List<Place> list) {
    Map location = {};
    return list.map((e) {
      // 114.0262049
      String key = e.latLng.toString();
      if (location.keys.contains(key)) {
        int index = list.indexOf(e) * 4;
        String la =
            (NumUtil.getNumByValueDouble(e.latLng?.latitude, 5)).toString() +
                index.toString();
        String lo =
            (NumUtil.getNumByValueDouble(e.latLng?.longitude, 5)).toString() +
                index.toString();
        // LatLng lat =
        return Place(
            icon: e.icon,
            name: e.name,
            petId: e.petId,
            status: e.status,
            isChatItem: true,
            isHelpItem: false,
            latLng: LatLng(double.parse(la), double.parse(lo)));
      } else {
        location[key] = "1";
        return Place(
            icon: e.icon,
            name: e.name,
            petId: e.petId,
            status: e.status,
            isChatItem: true,
            isHelpItem: false,
            latLng: LatLng(
                (NumUtil.getNumByValueDouble(e.latLng?.latitude, 8) ?? 0.0)
                    .toDouble(),
                (NumUtil.getNumByValueDouble(e.latLng?.longitude, 8) ?? 0.0)
                    .toDouble()));
      }
    }).toList();
  }

  updateChatMark() async {
    infoList.value = allGpsInfo
        .map((element) => MarkerInfo(
            key: Key(
                'MarkerInfo${selectId.value} ${chat.value} ${element.pet?.petId} $isNew'),
            info: element,
            isChat: chat.value,
            isSelect: (selectedPetInfo.value.petId ?? "") == element.pet?.petId,
            getBitmapImage: (img) {
              iconMap[element.pet?.petId ?? ''] = BitmapDescriptor.bytes(img);
            }))
        .toList();

    update();
    await Future.delayed(const Duration(milliseconds: 500));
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
              // 添加头像 markers
              iconLostMap[element.petId!] = BitmapDescriptor.bytes(img);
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
            latLng: LatLng(element.la!, element.lo!)))
        .toList();
    updateHelpMark();
    items = lostPetItems;
    manager.setItems(lostPetItems);
  }

  //获取附近的宠物的位置
  getData({Map<String, dynamic>? data}) async {
    FLoading.show();
    double lo, la;
    final result = await FComposer.compose(
        FService.myCatGps(PetStore().defaultPetInfo.petId),
        FRequestCallback(parse: (data) {
      return GPSInfo.fromJson(data);
    }));
    if (result?.gps == null) {
      FLoading.dismiss();
      return;
    }
    gpsInfo.value = result!;
    Gps gps = gpsInfo.value.gps!;
    lo = gps.lo ?? 0.0;
    la = gps.la ?? 0.0;

    Map<String, dynamic> params = {
      'lo': lo,
      'la': la,
    };

    //当前位置赋值
    _petLo = lo;
    _petLa = la;

    if (data != null) params.addAll(data);

    allGpsInfo.value = await FComposer.compose<List<GPSInfo>>(
            FService.neighbours(params), FRequestCallback(
                // 将周边所有猫的位置转化为 list，若 null 则空数组
                parse: (data) {
          return GPSInfo.listFromJson(data['list']);
        })) ??
        <GPSInfo>[];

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
          target:
              LatLng(LocationService().latitude, LocationService().longitude),
          zoom: 12,
        )),
      );
    }
    // await addSelfMarker();
    FLoading.dismiss();
  }

  onMarkerTapped(MarkerId markerId) async {
    selectId.value = markerId.value;
    isTouchMySelf.value = false;
    if (selectId.value != PetStore().defaultPetInfo.petId) {
      focusing.value = false;
    }
    if (chat.value && selectId.value != PetStore().defaultPetInfo.petId) {
      selectedPetInfo.value = selectGPSInfo.pet!;
      showSelectedInfo.value = true;
      genderStr.value = PetLabels.gender(selectedPetInfo.value);
      getUserFollowStatus(selectGPSInfo.pet?.petId ?? '');
      addressGeocoder();
    } else {
      isTouchMySelf.value = true;

      if (selectId.value == PetStore().defaultPetInfo.petId) {
        selectedPetInfo.value = PetStore().defaultPetInfo;
      } else {
        selectedPetInfo.value = selectGPSInfo.pet!;
      }

      addressGeocoder();
      showSelectedInfo.value = true;
    }
    updateChatMark();
  }

  onHelpMarkerTapped(MarkerId markerId) async {
    selectId.value = markerId.value;
    isTouchMySelf.value = false;
    // if (chat.value && selectId.value != PetStore().defaultPetInfo.petId) {
    LostPetGpsInfo lostPet = selectHelpInfo;
    selectedPetInfo.value = PetInfo(
        petId: lostPet.petId,
        name: lostPet.name,
        family: lostPet.family,
        avt: lostPet.avt,
        breed: lostPet.breed,
        lo: lostPet.lo,
        la: lostPet.la,
        lostTs: (double.parse(lostPet.lostTs!) * 1000).toString(),
        reward: lostPet.reward,
        userId: lostPet.userId,
        gender: lostPet.gender);
    showSelectedInfo.value = true;
    genderStr.value = PetLabels.gender(selectedPetInfo.value);
    lostPetInfoLostTs.value = (double.parse(lostPet.lostTs!) * 1000).toInt();
    getUserLostFollowStatus(lostPet.petId!);
    addressGeocoder();
    // } else {
    //   showSelectedInfo.value = false;
    // }
    updateHelpMark();
  }

  getHelpData({Map<String, dynamic>? data}) async {
    FLoading.show();

    double lo, la;
    lo = LocationService().longitude;
    la = LocationService().latitude;

    allHelpGpsInfo.value = await FComposer.compose<List<LostPetGpsInfo>>(
            FService.getNeighborLost(lo.toString(), la.toString()),
            FRequestCallback(
                // 将周边所有猫的位置转化为 list，若 null 则空数组
                parse: (data) {
          return LostPetGpsInfo.listFromJson(data['list']);
        })) ??
        <LostPetGpsInfo>[];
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
    await LocationService().getCurrentPosition();

    if (focusing.value) {
      return;
    }
    focusing.value = true;
    final GoogleMapController mapCtrl = await gMapCtrl.future;

    if (PetStore().defaultCollarInfo.lo != 0 &&
        PetStore().defaultCollarInfo.la != 0) {
      selectId.value = PetStore().defaultCollarInfo.petId!;
      mapCtrl.animateCamera(CameraUpdate.newCameraPosition(CameraPosition(
          target: LatLng((PetStore().defaultCollarInfo.la ?? 0.0).toDouble(),
              (PetStore().defaultCollarInfo.lo ?? 0.0).toDouble()),
          zoom: 20)));
    } else {
      FTips.toast("The device is offline.");
      mapCtrl.animateCamera(CameraUpdate.newCameraPosition(CameraPosition(
          target:
              LatLng(LocationService().latitude, LocationService().longitude),
          zoom: 20)));
    }

    Future.delayed(const Duration(seconds: 2), () => focusing.value = false);
    //getInfoList();
  }

  clickChat() async {
    polylines.clear();
    chat.value = !chat.value;
    openSearch.value = false;
    hospital.value = false;
    // getInfoList();
    update();
  }

  void onCameraMove(CameraPosition position) {}

  void cameraIdle() {
    manager.updateMap;
  }

  addPolyDayline() async {
    manager.setItems(<Place>[]);
    FLoading.show();
    int duration = 24;
    polylines.clear();
    Map res = await FComposer.compose<Map>(
            FService.track(PetStore().defaultCollarInfo.petId, duration),
            FRequestCallback(parse: (data) {
          return data;
        })) ??
        {};
    stepNum.value = res['step'].toString();
    polyGpsList.value = Gps.listFromJson(res['list']);
    currentPolylineId++;
    List<LatLng> list =
        polyGpsList.map((element) => LatLng(element.la!, element.lo!)).toList();
    _updateLatLng(list);
    final PolylineId polylineId = PolylineId('polyline_id_$currentPolylineId');
    final Polyline polyline = polylineSource(polylineId, list);
    polylines[polylineId] = polyline;
    DateTime dateTime = DateTime.now();
    DateTime dateTime1 = DateTime.now().subtract(const Duration(days: 1));
    if (list.isNotEmpty) {
      infoList.clear();
      infoList.value = [
        StartMark(
            key: Key(
                'MarkerInfo${selectId.value} ${chat.value} ${"888"} $isNew $dateTime1'),
            date: DateTimeUtil.timeShowLocationStr(dateTime1),
            image: "",
            getBitmapImage: (img) {
              iconLocationMap["888"] = BitmapDescriptor.bytes(img);
            }),
        StartMark(
            key: Key(
                'MarkerInfo${selectId.value} ${chat.value} ${"999"} $isNew $dateTime'),
            date: DateTimeUtil.timeShowLocationStr(dateTime),
            image: PetStore().defaultPetInfo.avt,
            getBitmapImage: (img) {
              iconLocationMap["999"] = BitmapDescriptor.bytes(img);
            })
      ];
      manager.setItems(<Place>[
        Place(
          latLng: list.first,
          petId: "888",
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
            FService.track(PetStore().defaultCollarInfo.petId, duration),
            FRequestCallback(parse: (data) {
          return data;
        })) ??
        {};
    stepNum.value = res['step'].toString();
    polyGpsList.value = Gps.listFromJson(res['list']);

    currentPolylineId++;
    List<LatLng> list =
        polyGpsList.map((element) => LatLng(element.la!, element.lo!)).toList();
    _updateLatLng(list);
    final PolylineId polylineId = PolylineId('polyline_id_$currentPolylineId');
    final Polyline polyline = polylineSource(polylineId, list);
    polylines[polylineId] = polyline;
    DateTime dateTime = DateTime.now();
    DateTime dateTime1 = DateTime.now().subtract(const Duration(days: 7));
    if (list.isNotEmpty) {
      infoList.clear();
      infoList.value = [
        StartMark(
            key: Key(
                'MarkerInfo${selectId.value} ${chat.value} ${"18888"} $isNew $dateTime1'),
            date: DateTimeUtil.timeShowLocationStr(dateTime1),
            image: "",
            getBitmapImage: (img) {
              iconLocationMap["18888"] = BitmapDescriptor.bytes(img);
            }),
        StartMark(
            key: Key(
                'MarkerInfo${selectId.value} ${chat.value} ${"19999"} $isNew $dateTime'),
            date: DateTimeUtil.timeShowLocationStr(dateTime),
            image: PetStore().defaultPetInfo.avt,
            getBitmapImage: (img) {
              iconLocationMap["19999"] = BitmapDescriptor.bytes(img);
            })
      ];
      // await Future.delayed(Duration(milliseconds: 500));
      manager.setItems(<Place>[
        Place(
          latLng: list.first,
          petId: "18888",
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
            FService.track(PetStore().defaultCollarInfo.petId, duration),
            FRequestCallback(parse: (data) {
          return data;
        })) ??
        {};
    stepNum.value = res['step'].toString();
    polyGpsList.value = Gps.listFromJson(res['list']);
    currentPolylineId++;
    List<LatLng> list =
        polyGpsList.map((element) => LatLng(element.la!, element.lo!)).toList();
    _updateLatLng(list);
    final PolylineId polylineId = PolylineId('polyline_id_$currentPolylineId');
    final Polyline polyline = polylineSource(polylineId, list);
    polylines[polylineId] = polyline;
    DateTime dateTime = DateTime.now();
    DateTime dateTime1 = DateTime.now().subtract(const Duration(days: 30));
    if (list.isNotEmpty) {
      infoList.clear();
      infoList.value = [
        StartMark(
            key: Key(
                'MarkerInfo${selectId.value} ${chat.value} ${"8888"} $isNew $dateTime1'),
            date: DateTimeUtil.timeShowLocationStr(dateTime1),
            image: "",
            getBitmapImage: (img) {
              iconLocationMap["8888"] = BitmapDescriptor.bytes(img);
            }),
        StartMark(
            key: Key(
                'MarkerInfo${selectId.value} ${chat.value} ${"9999"} $isNew $dateTime'),
            date: DateTimeUtil.timeShowLocationStr(dateTime),
            image: PetStore().defaultPetInfo.avt,
            getBitmapImage: (img) {
              iconLocationMap["9999"] = BitmapDescriptor.bytes(img);
            })
      ];

      manager.setItems(<Place>[
        Place(
          latLng: list.first,
          petId: "8888",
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
    final GoogleMapController mapCtrl = await gMapCtrl.future;
    double minLat = list[0].latitude;
    double minLng = list[0].longitude;
    double maxLat = list[0].latitude;
    double maxLng = list[0].longitude;
    for (var element in list) {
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
    }
    LatLngBounds bounds = LatLngBounds(
      southwest: LatLng(minLat, minLng),
      northeast: LatLng(maxLat, maxLng),
    );
    if (FUtil.lengthOfList(list) == 1) {
      mapCtrl.animateCamera(CameraUpdate.newCameraPosition(CameraPosition(
        target: LatLng(minLat, minLng),
        zoom: 16,
      )));
    } else {
      mapCtrl.animateCamera(
        CameraUpdate.newLatLngBounds(bounds, 100),
      );
    }
    update();
  }

  itemChatClick(PetInfo petInfo) {
    if (selectedPetInfo.value.busi == 1) {
      FTips.toast("You can't do this with your own pet");
      return;
    }
    if (mapDisplayModeIndex.value == 0) {
      ChatBottomSheet.show(
          context,
          selectGPSInfo.pet?.petId ?? '',
          selectGPSInfo.pet?.petId ?? '',
          selectGPSInfo.pet?.avt ?? '',
          selectGPSInfo.pet?.name ?? '');
    }
    if (mapDisplayModeIndex.value == 1) {
      FRoute.push(FRoute.catLostMain, arguments: {"petId": petInfo.petId});
    }
  }

  getUserFollowStatus(String id) {
    followPetStatus.value = SocialStore().followingPetIds.contains(id);
  }

  getUserLostFollowStatus(String id) {
    collectionLostStatus.value = SocialStore().savedLostPetIds.contains(id);
  }

  focusChatPet() async {
    if (selectedPetInfo.value.busi == 1) {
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
                  SocialStore()
                      .followingPetIds
                      .remove(selectedPetInfo.value.petId);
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
            SocialStore().followingPetIds.add(selectedPetInfo.value.petId!);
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
          FService.cancelCollection(selectedPetInfo.value.petId!),
          FRequestCallback(onSuccess: (d) {
            collectionLostStatus.value = false;
            SocialStore().savedLostPetIds.remove(selectedPetInfo.value.petId);
          }, parse: (data) {
            return data;
          }));
    } else {
      await FComposer.compose(
          FService.collectLost(selectedPetInfo.value.petId!),
          FRequestCallback(onSuccess: (d) {
            collectionLostStatus.value = true;
            SocialStore().savedLostPetIds.add(selectedPetInfo.value.petId!);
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
    if (placemarks.isNotEmpty) {
      (selectedPetInfoAddress.value =
          '${placemarks.first.name}, ${placemarks.first.administrativeArea}');
    }
  }

  String getDistance(num la, num lo) {
    return FUtil.getDistanceUnit(
        la, lo, LocationService().latitude, LocationService().longitude);
  }

  changeState(String stas) async {
    upLocalStatus(stas);
    await FComposer.compose(
        FService.updatePetStatus(PetStore().defaultPetInfo.petId, stas),
        FRequestCallback(onSuccess: (data) async {
          await PetStore().loadPets();
          // eventBus.fire(UpdatePetInfoEvent());
        }, parse: (data) {
          return data;
        }));
  }

  upLocalStatus(String stas) async {
    PetStore().defaultPetInfo.status = stas;
    GPSInfo element = allGpsInfo
        .firstWhere((e) => e.pet?.petId == PetStore().defaultPetInfo.petId);
    element.pet?.status = stas;
    updateChatMark();
  }

  @override
  void onClose() {
    cancelAll();
    gMapCtrl.future
        .then((controller) => controller.dispose())
        .catchError((_) {});
    super.onClose();
  }
}

class Place with ClusterItem {
  final String? name;
  final LatLng? latLng;
  final String? icon;
  final String? petId;
  final String? status;
  final String? title;
  final int? reward;
  final bool? isChatItem;
  final bool? isHelpItem;
  final String? color;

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
  LatLng get location => latLng!;
}
