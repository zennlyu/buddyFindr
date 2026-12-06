import 'package:followcat/data/app_state.dart';
import 'package:followcat/common/pet_labels.dart';
import 'dart:async';

import 'package:followcat/compat/cluster_compat.dart';
import 'package:percent_indicator/circular_percent_indicator.dart';
import '../../base_widget/f_image.dart';
import '../../base_widget/image_draw.dart';
import '../../common/f_color.dart';
import 'package:followcat/core/event_bus.dart';
import '../../util/date_time_util.dart';
import '../../util/event_bus_action.dart';
import '../../util/f_util.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import 'package:google_maps_flutter/google_maps_flutter.dart'
    hide Cluster, ClusterManager;
import '../../util/f_route.dart';

import '../delect_cat/set_pet_state/set_pet_page.dart';
import 'place_logic.dart';
import 'package:followcat/core/app_log.dart';
import 'package:followcat/data/pet_store.dart';

class PlacePage extends StatefulWidget {
  final Function openEndDrawer;

  const PlacePage(this.openEndDrawer, {super.key});

  @override
  State<PlacePage> createState() => _PlacePage();
}

class _PlacePage extends State<PlacePage> with TickerProviderStateMixin {
  final List<StreamSubscription<dynamic>> _subscriptions = [];

  bool get wantKeepAlive => true; //关键代码：重写get wantKeepAlive并设置为true
  final PlaceLogic logic = PlaceLogic();
  GlobalKey rootWidgetKey = GlobalKey();
  List<String> items = [
    'assets/icons_v2.1/map_chat.svg',
    'assets/icons_v2.1/map_search.svg',
    'assets/icons_v2.1/map_trace.svg',
  ];

  @override
  void initState() {
    logic.start();
    logic.manager = _initClusterManager();
    // eventBus.on<UpdateMapPetInfoEvent>().listen((event) async {
    //   logic.manager = _initClusterManager();
    // });
    super.initState();
    _subscriptions
        .add(eventBus.on<UpdateBatteryPercent>().listen((event) async {
      // setState(() {
      //   logic.percent = event.battery;
      //   AppLog.d("Place Page: ${logic.percent}");
      // });
      AppState().notifyAppChanged();
    }));
  }

  void chatInit() {}
  void lineInit() {
    logic.manager = _initLineClusterManager();
  }

  @override
  void dispose() {
    logic.close();
    for (final subscription in _subscriptions) {
      subscription.cancel();
    }
    super.dispose();
  }

  ClusterManager _initClusterManager() {
    return ClusterManager<Place>(logic.items, logic.updateMarkers,
        markerBuilder: _markerBuilder);
  }

  ClusterManager _initLineClusterManager() {
    return ClusterManager<Place>(logic.items, logic.updateMarkers,
        markerBuilder: _markerBuilder, stopClusteringZoom: 1);
  }

  Future<Marker> Function(Cluster<Place>) get _markerBuilder =>
      (cluster) async {
        BitmapDescriptor icon = await ImageDraw.getMarkerBitmap(
            (cluster.count) == 1 ? 70 : 180,
            subTitle: logic.mapDisplayModeIndex.value == 0 ? "pets" : "Losts",
            hexColor: logic.mapDisplayModeIndex.value == 0
                ? FColor.colorBlue6C8AF4
                : FColor.colorYellowFDBE1E,
            text: (cluster.count) == 1 ? "" : (cluster.count).toString());

        if ((cluster.count) == 1) {
          BitmapDescriptor img = logic.iconMap[cluster.items.last.petId]!;
          if (logic.mapDisplayModeIndex.value == 0) {
            img = logic.iconMap[cluster.items.last.petId]!;
          } else if (logic.mapDisplayModeIndex.value == 1) {
            img = logic.iconLostMap[cluster.items.last.petId]!;
          } else if (logic.mapDisplayModeIndex.value == 2) {
            img = logic.iconLocationMap[cluster.items.last.petId]!;
          }
          icon = img;
        }

        return Marker(
            markerId: MarkerId(cluster.getId()),
            position: cluster.location,
            anchor: const Offset(0.5, 0.7),
            onTap: () {
              if (cluster.items.length == 1) {
                if (logic.mapDisplayModeIndex.value == 0) {
                  logic
                      .onMarkerTapped(MarkerId(cluster.items.last.petId ?? ''));
                } else if (logic.mapDisplayModeIndex.value == 1) {
                  logic.onHelpMarkerTapped(
                      MarkerId(cluster.items.last.petId ?? ''));
                }
              }
              AppLog.d('cluster---- $cluster');
              for (var p in cluster.items) {
                AppLog.d(p);
              }
            },
            icon: icon);
      };

  @override
  Widget build(BuildContext context) {
    logic.setContext(context);
    return AnimatedBuilder(
        animation: logic,
        builder: (context, _) => Builder(builder: (context) {
              return Scaffold(
                body: AnimatedBuilder(
                    animation: logic.listenable,
                    builder: (context, _) => Stack(
                          children: [
                            ...logic.infoList,
                            RepaintBoundary(
                              key: rootWidgetKey,
                              child: GoogleMap(
                                mapType: MapType.normal,
                                style: FStyle.mapStyle,
                                // myLocationEnabled: true,
                                myLocationButtonEnabled: false,
                                initialCameraPosition: logic.mapCenter,
                                compassEnabled: false,
                                zoomControlsEnabled: false,
                                tiltGesturesEnabled: false,
                                mapToolbarEnabled: false,
                                markers:
                                    Set<Marker>.of(logic.markersMain.values),
                                onMapCreated: (GoogleMapController controller) {
                                  if (logic.gMapCtrl.isCompleted) {
                                    logic.gMapCtrl.complete(controller);
                                  }
                                  logic.manager.setMapId(controller);
                                },
                                onCameraMove: (CameraPosition position) {
                                  logic.showSelectedInfo.value = false;
                                  logic.manager.onCameraMove(position);
                                },
                                onCameraIdle: logic.manager.updateMap,
                                polylines:
                                    Set<Polyline>.of(logic.polylines.values),
                                onTap: (LatLng location) {
                                  logic.showSelectedInfo.value = false;
                                  logic.openFindLoveMode.value = 0;
                                  // setState(() {
                                  //   logic.pinPillPosition.value = -200;
                                  // });
                                },
                              ),

                              // GoogleMap(
                              //   mapType: MapType.normal,
                              //   compassEnabled: false,
                              //   zoomControlsEnabled: false,
                              //   tiltGesturesEnabled: false,
                              //   initialCameraPosition: logic.mapCenter,
                              //   onMapCreated: logic.onMapCreated,
                              //   onCameraMove: logic.onCameraMove,
                              //   onCameraIdle: logic.onCameraIdle,
                              //   markers: Set<Marker>.of(logic.generatedMapMarkers.values),
                              //
                              //
                              //   // logic.mapDisplayModeIndex.value==0
                              //   //     ? Set<Marker>.of(logic.markers_chat.values) : logic.mapDisplayModeIndex.value==1
                              //   //     ? Set<Marker>.of(logic.markers_help.values) : logic.mapDisplayModeIndex.value==2
                              //   //     ? Set<Marker>():Set<Marker>(),
                              //   polylines: Set<Polyline>.of(
                              //       logic.polylines.values),
                              //   onTap: (LatLng location) {
                              //
                              //     logic.showSelectedInfo.value = false;
                              //     // setState(() {
                              //     //   logic.pinPillPosition.value = -200;
                              //     // });
                              //   },
                              // ),
                            ),
                            Positioned(
                                top: 35.h,
                                child: Stack(
                                  children: [
                                    Container(
                                      margin: const EdgeInsets.all(10.0),
                                      width: 210,
                                      height: 40,
                                      child: const FSvgImage(
                                        'assets/icons_v2.1/topBar.svg',
                                        height: 210,
                                        width: 40,
                                      ),
                                    ),
                                    Container(
                                        margin: const EdgeInsets.all(10.0),
                                        width: 210,
                                        decoration: BoxDecoration(
                                          borderRadius:
                                              BorderRadius.circular(50.w),
                                        ),
                                        child: Stack(
                                          children: [
                                            AnimatedContainer(
                                              duration: const Duration(
                                                  milliseconds: 230),
                                              margin: logic.mapDisplayModeIndex
                                                          .value ==
                                                      0
                                                  ? const EdgeInsets.only(
                                                      left: 5)
                                                  : logic.mapDisplayModeIndex
                                                              .value ==
                                                          1
                                                      ? const EdgeInsets.only(
                                                          left: 75)
                                                      : const EdgeInsets.only(
                                                          left: 145),
                                              child: Container(
                                                margin: const EdgeInsets.only(
                                                    top: 5),
                                                width: 60,
                                                height: 30,
                                                decoration: BoxDecoration(
                                                  color:
                                                      const Color(0xFF404040),
                                                  borderRadius:
                                                      BorderRadius.circular(20),
                                                ),
                                              ),
                                            ),
                                            Align(
                                              child: Row(
                                                mainAxisAlignment:
                                                    MainAxisAlignment.start,
                                                children: [
                                                  GestureDetector(
                                                      onTap: () {
                                                        // chatInit();
                                                        logic
                                                            .openMapModeTapIndex(
                                                                0);
                                                      },
                                                      child: Container(
                                                        margin: const EdgeInsets
                                                            .only(
                                                            top: 7.5, left: 5),
                                                        width: 60,
                                                        height: 25,
                                                        child: FSvgImage(
                                                          items[0],
                                                          height: 19,
                                                          width: 20,
                                                        ),
                                                      )),
                                                  GestureDetector(
                                                      onTap: () {
                                                        // chatInit();
                                                        logic
                                                            .openMapModeTapIndex(
                                                                1);
                                                      },
                                                      child: Container(
                                                        margin: const EdgeInsets
                                                            .only(
                                                            top: 7.5, left: 10),
                                                        width: 60,
                                                        height: 25,
                                                        // color: Colors.yellow,
                                                        child: FSvgImage(
                                                          items[1],
                                                          height: 19.7,
                                                          width: 16,
                                                        ),
                                                      )),
                                                  GestureDetector(
                                                      onTap: () {
                                                        // lineInit();
                                                        logic
                                                            .openMapModeTapIndex(
                                                                2);
                                                      },
                                                      child: Container(
                                                        margin: const EdgeInsets
                                                            .only(
                                                            top: 7.5, left: 10),
                                                        width: 60,
                                                        height: 25,
                                                        // color: Colors.green,
                                                        child: FSvgImage(
                                                          items[2],
                                                          height: 18,
                                                          width: 18,
                                                        ),
                                                      )),
                                                ],
                                              ),
                                            )
                                          ],
                                        ))

                                    // SizedBox(
                                    //   height: 40,
                                    //   child:ListView.builder(
                                    //       physics:
                                    //           const BouncingScrollPhysics(),
                                    //       itemCount: items.length,
                                    //       scrollDirection: Axis.horizontal,
                                    //       itemBuilder: (ctx, index) {
                                    //         return GestureDetector(
                                    //           onTap: () {
                                    //             setState(() {
                                    //               logic.openMapModeTapIndex(
                                    //                   index);
                                    //             });
                                    //           },
                                    //           child: AnimatedContainer(
                                    //             duration: const Duration(
                                    //                 milliseconds: 200),
                                    //             margin: EdgeInsets.all(5),
                                    //             width: 60,
                                    //             height: 25,
                                    //             decoration: BoxDecoration(
                                    //                 color:
                                    //                     logic.mapDisplayModeIndex
                                    //                                 .value ==
                                    //                             index
                                    //                         ? FColor
                                    //                             .colorBlack4D4D4D
                                    //                         : Colors
                                    //                             .transparent,
                                    //                  borderRadius:
                                    //                     BorderRadius.circular(
                                    //                         25)),
                                    //             child: Center(
                                    //                 child:),
                                    //           ),
                                    //         );
                                    //       }),
                                    // )),
                                  ],
                                )),
                            Positioned(
                              top: 35.h,
                              bottom: 40.h,
                              right: 34.w,
                              child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.center,
                                  mainAxisAlignment: MainAxisAlignment.start,
                                  children: [
                                    const SizedBox(height: 10),
                                    _headItem(logic),
                                    SizedBox(
                                        height:
                                            logic.mapDisplayModeIndex.value == 0
                                                ? 40.h
                                                : 348.h),
                                    _firstOptionItem(
                                        logic.mapDisplayModeIndex.value),
                                    SizedBox(height: 20.h),
                                    _secondOptionItem(
                                        logic.mapDisplayModeIndex.value),
                                    // SizedBox(height: 200.h),
                                    const Expanded(child: SizedBox()),
                                    GestureDetector(
                                        onTap: logic.clickFocusing,
                                        child: Container(
                                          decoration: BoxDecoration(
                                              borderRadius:
                                                  const BorderRadius.all(
                                                      Radius.circular(20)),
                                              boxShadow: <BoxShadow>[
                                                BoxShadow(
                                                    blurRadius: 10,
                                                    offset: Offset.zero,
                                                    color:
                                                        const Color(0xFF6C7AF4)
                                                            .withValues(
                                                                alpha: 0.5))
                                              ]),
                                          child: Image.asset(
                                            'assets/icons_v2.1/map_gps.png',
                                            width: 40,
                                          ),
                                        ))
                                  ]),
                            ),
                            Visibility(
                              visible: logic.mapDisplayModeIndex.value == 2
                                  ? true
                                  : false,
                              child: Positioned(
                                bottom: 30,
                                left: 10,
                                child: Container(
                                  height: 35,
                                  // width: 270,
                                  decoration: BoxDecoration(
                                      color: const Color.fromRGBO(0, 0, 0, 0.1),
                                      borderRadius:
                                          BorderRadius.circular(100.w)),
                                  padding: const EdgeInsets.all(4),
                                  child: Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceAround,
                                    crossAxisAlignment:
                                        CrossAxisAlignment.center,
                                    children: [
                                      GestureDetector(
                                          onTap: () {
                                            logic.dateOfIndex.value = 0;
                                            logic.addPolyDayline();
                                          },
                                          child: Container(
                                            width: 80,
                                            height: 26,
                                            alignment: Alignment.center,
                                            decoration: BoxDecoration(
                                                borderRadius:
                                                    BorderRadius.circular(20),
                                                color:
                                                    logic.dateOfIndex.value == 0
                                                        ? FColor.colorBlue5864CE
                                                        : Colors.transparent),
                                            child: const Text(
                                              "Last Day",
                                              textAlign: TextAlign.center,
                                              style: TextStyle(
                                                  fontSize: 12,
                                                  color: FColor.white),
                                            ),
                                          )),
                                      const SizedBox(
                                        width: 10,
                                      ),
                                      GestureDetector(
                                          onTap: () {
                                            logic.dateOfIndex.value = 1;
                                            logic.addPolyWeekline();
                                          },
                                          child: Container(
                                            width: 80,
                                            height: 26,
                                            alignment: Alignment.center,
                                            decoration: BoxDecoration(
                                                borderRadius:
                                                    BorderRadius.circular(20),
                                                color:
                                                    logic.dateOfIndex.value == 1
                                                        ? FColor.colorBlue5864CE
                                                        : Colors.transparent),
                                            child: const Text(
                                              "Last Week",
                                              textAlign: TextAlign.center,
                                              style: TextStyle(
                                                  fontSize: 12,
                                                  color: FColor.white),
                                            ),
                                          )),
                                      const SizedBox(
                                        width: 10,
                                      ),
                                      GestureDetector(
                                          onTap: () {
                                            logic.dateOfIndex.value = 2;
                                            logic.addPolyMonthline();
                                          },
                                          child: Container(
                                            width: 80,
                                            height: 26,
                                            alignment: Alignment.center,
                                            decoration: BoxDecoration(
                                                borderRadius:
                                                    BorderRadius.circular(20),
                                                color:
                                                    logic.dateOfIndex.value == 2
                                                        ? FColor.colorBlue5864CE
                                                        : Colors.transparent),
                                            child: const Text(
                                              "Last Month",
                                              textAlign: TextAlign.center,
                                              style: TextStyle(
                                                  fontSize: 12,
                                                  color: FColor.white),
                                            ),
                                          )),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                            Visibility(
                              visible: logic.showSelectedInfo.value,
                              child: Positioned(
                                  bottom: 30, child: _dataCardItem(logic)),
                            ),
                            Visibility(
                                visible: logic.mapDisplayModeIndex.value == 0 &&
                                    logic.openFindLoveMode.value == 2,
                                child: Align(
                                  child: Stack(
                                      alignment: Alignment.center,
                                      children: [
                                        Container(
                                          decoration: BoxDecoration(
                                            color: const Color(0xFFF96D64)
                                                .withValues(alpha: 0.2),
                                            borderRadius:
                                                BorderRadius.circular(100),
                                          ),
                                          width: 200,
                                          height: 200,
                                        ),
                                        Container(
                                          decoration: BoxDecoration(
                                            color: const Color(0xFFF96D64)
                                                .withValues(alpha: 0.2),
                                            borderRadius:
                                                BorderRadius.circular(50),
                                          ),
                                          width: 100,
                                          height: 100,
                                        ),
                                        Container(
                                          decoration: BoxDecoration(
                                            color: FColor.white,
                                            borderRadius:
                                                BorderRadius.circular(20),
                                          ),
                                          width: 40,
                                          height: 40,
                                          child: FImage(
                                            '',
                                            url:
                                                logic.selectedPetInfo.value.avt,
                                            width: 30,
                                            height: 30,
                                            radius: 15,
                                          ),
                                        )
                                      ]),
                                )),
                            Visibility(
                                visible: logic.mapDisplayModeIndex.value == 0 &&
                                    logic.openFindLoveMode.value == 1,
                                child: Align(
                                  child: Stack(
                                      alignment: Alignment.center,
                                      children: [
                                        Container(
                                          decoration: BoxDecoration(
                                            color: const Color(0xFFD264F9)
                                                .withValues(alpha: 0.2),
                                            borderRadius:
                                                BorderRadius.circular(100),
                                          ),
                                          width: 200,
                                          height: 200,
                                        ),
                                        Container(
                                          decoration: BoxDecoration(
                                            color: const Color(0xFFFD681B)
                                                .withValues(alpha: 0.2),
                                            borderRadius:
                                                BorderRadius.circular(50),
                                          ),
                                          width: 100,
                                          height: 100,
                                        ),
                                        Text(
                                          "Mating...",
                                          style: FStyle.getHTS(35,
                                              color: FColor.white,
                                              fontWeight: FontWeight.w800),
                                        )
                                      ]),
                                )),
                            Visibility(
                                visible: logic.mapDisplayModeIndex.value == 2,
                                child: Positioned(
                                  left: 30,
                                  right: 30,
                                  bottom: 120,
                                  child: RichText(
                                    textAlign: TextAlign.center,
                                    text: TextSpan(
                                        text: logic.stepNum.value,
                                        style: FStyle.getBTS(64,
                                            color: const Color(0xFF0000A4)),
                                        children: <TextSpan>[
                                          TextSpan(
                                            text: 'Steps',
                                            style: FStyle.getBTS(16,
                                                color: const Color(0xFF0000A4)),
                                          ),
                                        ]),
                                  ),
                                ))
                          ],
                        )),
              );
            }));
  }

  Widget _firstOptionItem(int ccurrent) {
    Widget widget;
    switch (ccurrent) {
      case 0:
        widget = GestureDetector(
            onTap: () =>
                FRoute.push(FRoute.catFriendsPage, arguments: {"catId": ""}),
            child: const SizedBox(
              height: 40,
              width: 40,
              child: FSvgImage(
                'assets/icons_v2.1/collect.svg',
              ),
            ));
        break;
      case 1:
        widget = GestureDetector(
            onTap: () => FRoute.push(FRoute.rescuePage),
            child: const SizedBox(
              height: 40,
              width: 40,
              child: FSvgImage(
                'assets/icons_v2.1/map_list.svg',
              ),
            ));
        break;
      default:
        widget = const SizedBox(
          width: 40,
          height: 40,
        );
        break;
    }
    return widget;
  }

  Widget _secondOptionItem(int ccurrent) {
    Widget widget;
    switch (ccurrent) {
      case 0:
        widget = GestureDetector(
            onTap: () {
              // logic.openFindLoveModeShow();
            },
            child: const SizedBox(
              height: 40,
              width: 40,
            ));
        break;
      case 1:
        widget = GestureDetector(
            onTap: () => FRoute.push(FRoute.catLostPublish),
            child: Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(boxShadow: <BoxShadow>[
                  BoxShadow(
                      blurRadius: 20,
                      offset: Offset.zero,
                      color: Colors.grey.withValues(alpha: 0.5))
                ]),
                child: const FSvgImage('assets/icons_v2.1/map_add.svg')));
        break;
      default:
        widget = const SizedBox(
          width: 40,
          height: 40,
        );
        break;
    }
    return widget;
  }

  Widget _headItem(logic) {
    return Stack(
      alignment: Alignment.center,
      children: [
        CircularPercentIndicator(
          radius: 28.0,
          lineWidth: 5.0,
          animation: true,
          percent: PetStore().defaultCollarInfo.online != false
              ? logic.percent * 0.01
              : 0,
          circularStrokeCap: CircularStrokeCap.round,
          progressColor: FColor.colorGreenBattery,
        ),
        GestureDetector(
          onTap: () {
            widget.openEndDrawer.call();
          },
          child: FImage('assets/icons/cat.png',
              width: 42.w,
              height: 42.w,
              url: PetStore().defaultPetInfo.avt,
              radius: 100),
        ),
      ],
    );
  }

  Widget _dataCardItem(PlaceLogic logic) {
    return GestureDetector(
      onTap: () {
        FRoute.push(FRoute.catFriendsDetailPage, arguments: {
          'petId': logic.selectedPetInfo.value.petId,
          'userId': logic.selectedPetInfo.value.userId,
          'follow': logic.collectionLostStatus.value ? 1 : 0
        });
      },
      child: Container(
        margin: const EdgeInsets.only(left: 23, right: 23),
        padding: const EdgeInsets.all(15),
        width: MediaQuery.of(context).size.width - 46,
        height: 150,
        decoration: BoxDecoration(
            color: FColor.white,
            borderRadius: BorderRadius.circular(20),
            boxShadow: <BoxShadow>[
              BoxShadow(
                  blurRadius: 10,
                  offset: Offset.zero,
                  color: FColor.black.withValues(alpha: 0.2))
            ]),
        child: Column(
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Stack(
                  children: [
                    Container(
                      margin: const EdgeInsets.only(right: 10),
                      alignment: Alignment.centerRight,
                      height: 70,
                      width: 70,
                      child: FImage(
                        '',
                        url: logic.selectedPetInfo.value.avt,
                        height: 70,
                        width: 70,
                        radius: 35,
                      ),
                    ),
                  ],
                ),
                const SizedBox(
                  width: 10,
                ),
                logic.mapDisplayModeIndex.value == 0
                    ? Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const SizedBox(
                            height: 5,
                          ),
                          Text(
                            logic.selectedPetInfo.value.name ?? "",
                            style: FStyle.getHTS(18,
                                color: FColor.black,
                                fontWeight: FontWeight.bold),
                          ),
                          const SizedBox(
                            height: 2,
                          ),
                          Text(
                            "${logic.selectedPetInfo.value.breed ?? ""} ,${PetLabels.gender(logic.selectedPetInfo.value)}",
                            style: FStyle.getHTS(12, color: FColor.textHint),
                          ),
                          const SizedBox(
                            height: 2,
                          ),
                          Container(
                            // margin: EdgeInsets.only(top: 5),
                            constraints: const BoxConstraints(
                                maxWidth: 180, minHeight: 30),
                            child: Text(
                              logic.selectedPetInfoAddress.value,
                              overflow: TextOverflow.ellipsis,
                              maxLines: 2,
                              style: FStyle.getHTS(12, color: FColor.textHint),
                            ),
                          )
                        ],
                      )
                    : Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // SizedBox(
                          //   height: 5,
                          // ),
                          Container(
                            constraints: const BoxConstraints(
                              maxWidth: 170,
                            ),
                            child: Text(
                              logic.selectedPetInfo.value.name ?? "",
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: FStyle.getHTS(18,
                                  color: FColor.black,
                                  fontWeight: FontWeight.bold),
                            ),
                          ),
                          const SizedBox(
                            height: 5,
                          ),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.start,
                            children: [
                              const FSvgImage(
                                'assets/icons_v2.1/colcok.svg',
                                width: 13,
                                height: 12,
                              ),
                              Text(" Lost at ", style: FStyle.getHTS(11)),
                              Text(
                                  DateTimeUtil.timeShowEnStr(
                                      DateTime.fromMicrosecondsSinceEpoch(
                                          logic.lostPetInfoLostTs.value)),
                                  style: FStyle.getHTS(12)),
                            ],
                          ),
                          const SizedBox(
                            height: 5,
                          ),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.start,
                            children: [
                              const FSvgImage(
                                'assets/icons_v2.1/location_d.svg',
                                width: 13,
                                height: 12,
                              ),
                              Container(
                                constraints: const BoxConstraints(
                                  maxWidth: 120,
                                ),
                                child: Text(
                                    " ${logic.getDistance(logic.selectedPetInfo.value.la ?? 0.0, logic.selectedPetInfo.value.lo ?? 0.0)} away",
                                    overflow: TextOverflow.ellipsis,
                                    maxLines: 1,
                                    style: FStyle.getHTS(12)),
                              )
                            ],
                          ),
                          const SizedBox(
                            height: 5,
                          ),
                          Text(
                            "\$ ${FUtil.rewardShow(logic.selectedPetInfo.value.reward!)}",
                            style: FStyle.getHTS(18,
                                color: FColor.colorYellowFFB40C,
                                fontWeight: FontWeight.bold),
                          ),
                        ],
                      ),
              ],
            ),
            const Expanded(child: SizedBox()),
            logic.isTouchMySelf.value
                ? Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      GestureDetector(
                        onTap: () {
                          SetPetStateBottomSheet.show(context, (v) {
                            logic.changeState(v);
                          });
                        },
                        child: Container(
                            decoration: const BoxDecoration(
                                color: FColor.colorBlue6C7EF4,
                                borderRadius: BorderRadius.only(
                                    bottomLeft: Radius.circular(30),
                                    bottomRight: Radius.circular(30),
                                    topRight: Radius.circular(30))),
                            width: 115.w,
                            height: 30,
                            child: Center(
                              child: Text(
                                "Edit Bubble",
                                style: FStyle.getBTS(14, color: FColor.white),
                              ),
                            )),
                      ),
                      GestureDetector(
                        onTap: () {
                          FRoute.push(FRoute.myDetailPage, arguments: {
                            "petId": logic.selectedPetInfo.value.petId
                          });
                        },
                        child: Container(
                          decoration: BoxDecoration(
                              color: FColor.colorBlueE9EEFF,
                              borderRadius: BorderRadius.circular(30)),
                          width: 170.w,
                          height: 30,
                          child: const SizedBox(
                            width: 16,
                            height: 12,
                            child: FSvgImage(
                              'assets/icons_v2.1/map_eyes.svg',
                              color: FColor.colorBlue6C8AF4,
                            ),
                          ),
                        ),
                      ),
                    ],
                  )
                : Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      GestureDetector(
                        onTap: () {
                          logic.mapDisplayModeIndex.value == 1
                              ? logic.focusLostInfo()
                              : logic.focusChatPet();
                        },
                        child: Container(
                          decoration: BoxDecoration(
                              color: FColor.colorBlueE9EEFF,
                              borderRadius: BorderRadius.circular(30)),
                          width: 150.w,
                          height: 30,
                          child: logic.mapDisplayModeIndex.value == 1
                              ? SizedBox(
                                  width: 15,
                                  height: 13.28,
                                  child: FSvgImage(
                                    (logic.collectionLostStatus.value
                                        ? 'assets/icons_v2.1/map_yishoucang.svg'
                                        : 'assets/icons_v2.1/map_shoucang.svg'),
                                  ),
                                )
                              : SizedBox(
                                  width: 15,
                                  height: 14,
                                  child: FSvgImage(
                                    (logic.followPetStatus.value
                                        ? 'assets/icons_v2.1/map_heart.svg'
                                        : 'assets/icons_v2.1/start_blue.svg'),
                                  ),
                                ),
                        ),
                      ),
                      GestureDetector(
                        onTap: () {
                          logic.itemChatClick(logic.selectedPetInfo.value);
                        },
                        child: Container(
                          decoration: BoxDecoration(
                              color: FColor.colorBlue6C8AF4,
                              borderRadius: BorderRadius.circular(30)),
                          width: 150.w,
                          height: 30,
                          child: logic.mapDisplayModeIndex.value == 1
                              ? const SizedBox(
                                  width: 16,
                                  height: 12,
                                  child: FSvgImage(
                                    'assets/icons_v2.1/map_eyes.svg',
                                  ),
                                )
                              : const SizedBox(
                                  width: 18,
                                  height: 18,
                                  child: FSvgImage(
                                    'assets/icons_v2.1/map_ichat.svg',
                                  ),
                                ),
                        ),
                      ),
                    ],
                  ),
          ],
        ),
      ),
    );
  }
}
