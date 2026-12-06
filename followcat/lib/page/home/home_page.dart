import 'dart:async';

import 'package:followcat/base_widget/f_image.dart';
import 'package:followcat/base_widget/f_tips.dart';
import 'package:followcat/common/f_color.dart';
import 'package:followcat/page/end_drawer/end_drawer.dart';
import 'package:followcat/page/find/find_page.dart';
import 'package:followcat/page/home/home_logic.dart';
import 'package:followcat/page/message/message_page.dart';
import 'package:followcat/page/place/place_page.dart';
import 'package:followcat/page/setting_status_default/setting_status_default_page.dart';
import 'package:followcat/util/event_bus_action.dart';
import 'package:followcat/util/firebase_util.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:followcat/common/language.dart';
import 'package:followcat/core/event_bus.dart';
import 'package:followcat/data/app_ui_state.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePage();
}

class _HomePage extends State<HomePage> with SingleTickerProviderStateMixin {
  late TabController tabController;
  late DateTime _lastPressed;

  final HomeLogic logic = HomeLogic();
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  final List<StreamSubscription<dynamic>> _subscriptions = [];

  @override
  void dispose() {
    for (final subscription in _subscriptions) {
      subscription.cancel();
    }
    tabController.dispose();
    logic.dispose();
    super.dispose();
  }

  @override
  void initState() {
    FirebaseUtil().init();
    tabController = TabController(length: 4, vsync: this, initialIndex: 0);
    /*   tabController.addListener(() {
      logic.changeTabIndex(tabController.index);
    });*/
    _subscriptions.add(eventBus
        .on<NewMessageEvent>()
        .listen((event) async => logic.refresh()));
    _subscriptions.add(eventBus
        .on<SwitchPetChatEvent>()
        .listen((event) async => logic.refresh()));
    _subscriptions.add(eventBus
        .on<UpdateBatteryPercent>()
        .listen((event) async => logic.refresh()));
    _subscriptions.add(eventBus
        .on<UpdateCollarListEvent>()
        .listen((event) async => logic.refresh()));
    // eventBus.on<UpdateFrequencyEvent>().listen((event) async {
    //   AppLog.d("UpdateFrequencyEvent called");
    //   FTips.toast("UpdateFrequencyEvent called");
    //   logic.refresh();
    // });

    super.initState();
  }

  openEndDrawer() {
    _scaffoldKey.currentState?.openEndDrawer();
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) async {
        if (didPop) return;
        if (DateTime.now().difference(_lastPressed) >
            const Duration(milliseconds: 1500)) {
          FTips.toast('out_app'.tr);
          _lastPressed = DateTime.now();
          return;
        }
        await SystemChannels.platform.invokeMethod('SystemNavigator.pop');
      },
      child: AnimatedBuilder(
          animation: logic,
          builder: (context, _) => Builder(builder: (context) {
                return Scaffold(
                  key: _scaffoldKey,
                  endDrawerEnableOpenDragGesture: true,
                  endDrawer: const EndDrawerPage(),
                  body: TabBarView(
                    controller: tabController,
                    physics: const NeverScrollableScrollPhysics(),
                    children: [
                      PlacePage(openEndDrawer),
                      MessagePage(openEndDrawer),
                      SettingStatusDefaultPage(openEndDrawer),
                      // PetStore().isNotCollarPet(PetStore().defaultPetInfo.petId) || PetStore().collarList.length == 0
                      //     ? SettingStatusDefaultNoCollarPage(openEndDrawer)
                      //     : (PetStore().defaultCollarInfo!=null? (PetStore().defaultCollarInfo.online):true)
                      //     ? SettingStatusDefaultOfflinePage(openEndDrawer)
                      //     : SettingStatusDefaultPage(openEndDrawer),
                      FindPage(openEndDrawer),
                    ],
                  ),
                  bottomNavigationBar: SafeArea(
                    child: ValueListenableBuilder<int>(
                        valueListenable: logic.tabIndex,
                        builder: (context, tabIndex, _) => Container(
                              height: 65,
                              decoration: const BoxDecoration(
                                color: FColor.white,
                                borderRadius: BorderRadius.only(
                                    topLeft: Radius.circular(20),
                                    topRight: Radius.circular(20)),
                                boxShadow: [
                                  BoxShadow(
                                    color: FColor.textHint, //底色,阴影颜色
                                    offset: Offset(0, 0), //阴影位置,从什么位置开始
                                    blurRadius: 8, // 阴影模糊层度
                                    spreadRadius: 0,
                                  ) //阴影模糊大小
                                ],
                              ),
                              child: TabBar(
                                labelColor: FColor.primeColor,
                                indicatorColor: FColor.primeColor,
                                unselectedLabelColor: FColor.textHint,
                                controller: tabController,
                                onTap: (v) {
                                  logic.changeTabIndex(v);
                                },
                                tabs: [
                                  Tab(
                                    icon: FSvgImage(
                                        'assets/icons_v2.1/location.svg',
                                        color: logic.tabIndex.value == 0
                                            ? FColor.primeColor
                                            : FColor.textHint),
                                  ),
                                  Tab(
                                    icon: Stack(
                                      children: [
                                        FSvgImage('assets/icons_v2.1/bell.svg',
                                            color: logic.tabIndex.value == 1
                                                ? FColor.primeColor
                                                : FColor.textHint),
                                        if (AppUiState().haveCatChat)
                                          Positioned(
                                              right: 10,
                                              top: 10,
                                              child: Container(
                                                decoration: BoxDecoration(
                                                    borderRadius:
                                                        BorderRadius.circular(
                                                            100),
                                                    color: Colors.red),
                                                width: 7,
                                                height: 7,
                                              ))
                                      ],
                                    ),
                                  ),
                                  Tab(
                                    icon: FSvgImage(
                                        'assets/icons_v2.1/list.svg',
                                        color: logic.tabIndex.value == 2
                                            ? FColor.primeColor
                                            : FColor.textHint),
                                  ),
                                  Tab(
                                    icon: FSvgImage(
                                        'assets/icons_v2.1/search.svg',
                                        color: logic.tabIndex.value == 3
                                            ? FColor.primeColor
                                            : FColor.textHint),
                                  ),
                                ],
                              ),
                            )),
                  ),
                );
              })),
    );
  }
}
