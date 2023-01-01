import 'dart:async';
import 'dart:convert';

import 'package:flutter/widgets.dart';
import 'package:flutter_svg/svg.dart';
import 'package:followcat/base_widget/chat_bottom_sheet.dart';
import 'package:followcat/base_widget/f_appbar.dart';
import 'package:followcat/base_widget/f_image.dart';
import 'package:followcat/base_widget/f_smart_refresher.dart';
import 'package:followcat/base_widget/remove_item.dart';
import 'package:followcat/common/f_color.dart';
import 'package:followcat/data/base_data.dart';
import 'package:followcat/data/user_data.dart';
import 'package:followcat/model/chat_info.dart';
import 'package:followcat/model/official_info.dart';
import 'package:followcat/util/event_bus_action.dart';
import 'package:followcat/util/f_route.dart';
import 'package:followcat/util/f_time.dart';
import 'package:followcat/util/f_util.dart';
import 'package:followcat/util/websocket_manager.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:percent_indicator/circular_percent_indicator.dart';
import 'package:pull_to_refresh/pull_to_refresh.dart';

import '../../common/storage_manager.dart';
import '../../main.dart';
import '../web_page.dart';
import 'message_logic.dart';
// import 'package:lifecycle/lifecycle.dart';

class MessagePage extends StatefulWidget {
  final Function openEndDrawer;

  MessagePage(this.openEndDrawer);

  @override
  _MessagePage createState() => new _MessagePage();
}

class _MessagePage extends State<MessagePage> {
  final logic = Get.put(MessageLogic());
  StreamSubscription getMsgList;
  StreamSubscription getMsgEventSubscription;
  RefreshController refreshController;

  List<ChatInfo> chatList = [];
  int page = 1;

  @override
  void initState() {
    refreshController = RefreshController();
    WidgetsBinding.instance.addPostFrameCallback((timeStamp) {
      _getMsg();
      logic.getOfficalList();
    });

    var chatHistory = StorageManager.sharedPreferences.getStringList(
        FStorageKey.chatListHistory + "${UserData().defaultPetInfo.petId}");
    if (chatHistory != null) {
      chatList = chatHistory.map((e) {
        return ChatInfo.fromJson(json.decode(e));
      }).toList();
    }
    _listenChatInfo();
    eventBus.on<NewMessageEvent>().listen((event) async {
      logic.update();
    });
    eventBus.on<SwitchPetChatEvent>().listen((event) async {
      _initChatList();
      _getMsg();
    });
    super.initState();
    eventBus.on<UpdateBatteryPercent>().listen((event) async {
      // setState(() {
      //   logic.percent = event.battery;
      //   print("Message Page: ${logic.percent}");
      // });
      Get.appUpdate();
    });
  }

  @override
  void dispose() {
    Get.delete<MessageLogic>();
    getMsgList?.cancel();
    getMsgEventSubscription?.cancel();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    print('state = $state');
  }

  _initChatList() {
    chatList.clear();
    var chatHistory = StorageManager.sharedPreferences.getStringList(
        FStorageKey.chatListHistory + "${UserData().defaultPetInfo.petId}");
    // print("本地缓存 chatHistory =========>${chatHistory.length}");
    if (chatHistory != null) {
      chatList = chatHistory.map((e) {
        return ChatInfo.fromJson(json.decode(e));
      }).toList();
    }
  }

  _getMsg() {
    // logic.getOfficalList();
    var data = {
      "cmd": WebSocketManager.getChatList,
      'pet_id': UserData().defaultPetInfo.petId,
      'size': 20,
      'page': page
    };
    WebSocketManager().send(data);
  }

  _listenChatInfo() {
    //监听他人发送的数据
    getMsgList = eventBus.on<GetChatListEvent>().listen((event) async {
      if (FUtil.isNotEmptyList(event.chatList)) {
        if (page == 1) {
          addDataFromEventList(event.chatList);
        } else {
          addDataFromEventList(event.chatList);
        }
        chatList = event.chatList;
        print('event.chatList.length = ${event.chatList.length}');
        if (event.chatList.length < 20) {
          refreshController.loadNoData();
        }
      } else {
        refreshController.loadNoData();
      }

      saveChatList();
      logic.update();
    });

    getMsgEventSubscription = eventBus.on<GetMsgEvent>().listen((event) async {
      BaseData().setHaveCatChat(false);
      if (FUtil.isNotEmptyList(event.chatList)) {
        addChatList(event.chatList);
      }
    });
  }

  Future<void> saveChatList() async {
    //缓存聊天记录
    await StorageManager.sharedPreferences.setStringList(
        FStorageKey.chatListHistory + "${UserData().defaultPetInfo.petId}",
        chatList.map((e) {
          var a = e.toJson();
          return json.encode(a);
        }).toList());
  }

  void addDataFromEventList(List<ChatInfo> list) {
    for (ChatInfo infoJ in list) {
      bool isHas = false;
      for (ChatInfo infoK in chatList) {
        if(infoJ.recipient.petId == UserData().defaultPetInfo.petId || infoJ.sender.petId == UserData().defaultPetInfo.petId){
          String petIdK =  infoK.recipient.petId == UserData().defaultPetInfo.petId ? infoK.sender.petId: infoK.recipient.petId;
          String petIdJ =  infoJ.recipient.petId == UserData().defaultPetInfo.petId ? infoJ.sender.petId: infoJ.recipient.petId;
          if (petIdK == petIdJ) {
            if (infoK.ts < infoJ.ts) {
              infoK.latestMsg = infoJ.latestMsg;
              infoK.ts = infoJ.ts;
              infoK.unreadFlag = infoJ.unreadFlag;
            }
            isHas = true;
            break;
          }
        }
      }
      if (!isHas) {
        print("缓存新数据====>${infoJ.latestMsg}");
        chatList.add(infoJ);
      }
    }

  }


  void addChatList(List<ChatInfo> list) {
    for (ChatInfo infoJ in list) {
      for (ChatInfo infoK in chatList) {
        if(infoJ.recipient.petId == UserData().defaultPetInfo.petId || infoJ.sender.petId == UserData().defaultPetInfo.petId){
          String petIdK =  infoK.recipient.petId == UserData().defaultPetInfo.petId ? infoK.sender.petId: infoK.recipient.petId;
          String petIdJ =  infoJ.recipient.petId == UserData().defaultPetInfo.petId ? infoJ.sender.petId: infoJ.recipient.petId;
          if (petIdK == petIdJ) {
            if (infoK.ts < infoJ.ts) {
              infoK.latestMsg = infoJ.msg.text;
              infoK.ts = infoJ.ts;
              infoK.unreadFlag = true;
            }
            break;
          }
        }
      }
    }
    Get.appUpdate();
  }

  @override
  Widget build(BuildContext context) {
    return GetBuilder<MessageLogic>(
      init: MessageLogic(),
      builder: (ctrl) => Scaffold(
          body: Column(
        children: [
          Container(
              margin: EdgeInsets.only(left: 28.w, top: 56, right: 28.w),
              child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      "Feed",
                      style: FStyle.getBTS(32),
                    ),
                    Row(
                      children: [
                        GestureDetector(
                          onTap: () {
                            FRoute.push(FRoute.catFriendsPage,
                                arguments: {"catId": ""});
                          },
                          child: SizedBox(
                            width: 40,
                            height: 40,
                            child: FSvgImage(
                              'assets/icons_v2.1/collect.svg',
                            ),
                          ),
                        ),
                        SizedBox(
                          width: 16,
                        ),
                        GestureDetector(
                            onTap: () {
                              widget.openEndDrawer?.call();
                            },
                            child: Stack(
                              alignment: Alignment.center,
                              children: [
                                CircularPercentIndicator(
                                  radius: 28.0,
                                  lineWidth: 5.0,
                                  animation: true,
                                  percent: UserData().defaultCollarInfo != null && UserData().defaultCollarInfo.online != false
                                      ? ctrl.percent * 0.01
                                      : 0,
                                  circularStrokeCap: CircularStrokeCap.round,
                                  progressColor: FColor.colorGreenBattery,
                                ),
                                GestureDetector(
                                  onTap: () {
                                    widget.openEndDrawer?.call();
                                  },
                                  child: FImage('assets/icons/cat.png',
                                      width: 42.w,
                                      height: 42.w,
                                      url: UserData().defaultPetInfo?.avt,
                                      radius: 100),
                                ),
                              ],
                            ))
                      ],
                    )
                  ])),
          SizedBox(
            height: 10,
          ),
          Expanded(
              child: FSmartRefresher(
                  onLoading: () {
                    page += 1;
                    _getMsg();
                    refreshController.loadComplete();
                    setState(() {});
                  },
                  controller: refreshController,
                  onRefresh: () {
                    page = 1;
                    _getMsg();
                    refreshController.refreshCompleted();
                    setState(() {});
                  },
                  child: ListView.builder(
                      itemCount: chatList.length +1,
                      itemBuilder: (context, index) {
                        if(index==0)return _officialItem();
                        return _item(chatList[index-1], index-1);
                      })))
        ],
      )),
    );
  }

  Widget _officialItem(){
    return GestureDetector(
      onTap: () {
        FRoute.push(FRoute.officialChatPage, arguments: {

        });
        // item.unreadFlag = false;
        print('userId = ${UserData().userInfo.userid}');
        //
        // if (item.sender.userid == UserData().userInfo.userid) {
        //   ChatBottomSheet.show(context, chatUser.petId, chatUser.userid,
        //       chatUser.avt, chatUser.name,
        //       sendUser: my);
        // } else {
        //   ChatBottomSheet.show(context, chatUser.petId, chatUser.userid,
        //       chatUser.avt, chatUser.name,
        //       sendUser: my);
        // }
      },
      behavior: HitTestBehavior.opaque,
      child: Container(
        decoration: BoxDecoration(
            border: Border(
              bottom: BorderSide(width: 0.2, color: FColor.textHint),
            )),
        margin: EdgeInsets.symmetric(horizontal: 28),
        height: 70,
        alignment: Alignment.centerLeft,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
                margin: EdgeInsets.only(right: 10.w),
                alignment: Alignment.centerRight,
                height: 40,
                width: 40,
                child: Stack(
                  children: [
                    FImage(
                      'assets/icons_v2.1/maomao.png',
                      url: '',
                      width: 40,
                      height: 40,
                      radius: 20,
                    ),
                    Positioned(
                        top: 0,
                        right: 0,
                        child: Visibility(
                          visible:true,
                          child: Container(
                            alignment: Alignment.center,
                            width: 15,
                            height: 15,
                            decoration: BoxDecoration(
                              color: Colors.red,
                              borderRadius: BorderRadius.circular(7.5),
                            ),
                          ),
                        )),
                  ],
                )),
            Expanded(
                child: SizedBox(
                  // height: 70,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text("Followcat", style: FStyle.getBTS(16.sp)),
                      Container(
                        padding: EdgeInsets.symmetric(vertical: 5),
                        child: Text('Battery 10% remaining',
                            overflow: TextOverflow.ellipsis,
                            style: FStyle.getHTS(12.sp,color: Color(0xFFF13C03))),
                      )
                    ],
                  ),
                )),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(TimeUtil.convertTime(1668515834756),
                    style: FStyle.getHTS(12.sp)),
              ],
            )
          ],
        ),
      ),
    );
  }

  Widget _item(ChatInfo item, int index) {
    ChatUser chatUser, my;
    if (item.sender.userid == UserData().userInfo.userid) {
      chatUser = item.recipient;
      my = item.sender;
    } else {
      chatUser = item.sender;
      my = item.recipient;
    }
    return GestureDetector(
      onTap: () {
        item.unreadFlag = false;
        print('userId = ${UserData().userInfo.userid}');
        if (item.sender.userid == UserData().userInfo.userid) {
          ChatBottomSheet.show(context, chatUser.petId, chatUser.userid,
              chatUser.avt, chatUser.name,
              sendUser: my);
        } else {
          ChatBottomSheet.show(context, chatUser.petId, chatUser.userid,
              chatUser.avt, chatUser.name,
              sendUser: my);
        }
      },
      behavior: HitTestBehavior.opaque,
      child: Container(
        decoration: BoxDecoration(
            border: Border(
          bottom: BorderSide(width: 0.2, color: FColor.textHint),
        )),
        margin: EdgeInsets.symmetric(horizontal: 28),
        height: 70,
        alignment: Alignment.centerLeft,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
                margin: EdgeInsets.only(right: 10.w),
                alignment: Alignment.centerRight,
                height: 40,
                width: 40,
                child: Stack(
                  children: [
                    FImage(
                      '',
                      url: chatUser.avt,
                      width: 40,
                      height: 40,
                      radius: 20,
                    ),
                    Positioned(
                        top: 0,
                        right: 0,
                        child: Visibility(
                          visible: item.unreadFlag ?? false,
                          child: Container(
                            alignment: Alignment.center,
                            width: 15,
                            height: 15,
                            decoration: BoxDecoration(
                              color: Colors.red,
                              borderRadius: BorderRadius.circular(7.5),
                            ),
                          ),
                        )),
                  ],
                )),
            Expanded(
                child: SizedBox(
              // height: 70,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(chatUser.name ?? '', style: FStyle.getBTS(16.sp)),
                  Container(
                    padding: EdgeInsets.symmetric(vertical: 5),
                    child: Text(item?.latestMsg ?? '',
                        overflow: TextOverflow.ellipsis,
                        style: FStyle.getHTS(12.sp)),
                  )
                ],
              ),
            )),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(TimeUtil.convertTime(item.ts),
                    style: FStyle.getHTS(12.sp)),
              ],
            )
          ],
        ),
      ),
    );
  }

  _type(MessageLogic ctrl) {
    return Obx(() => Container(
          height: 45.w,
          child: Row(
            children: [
              Expanded(
                  child: GestureDetector(
                onTap: () => ctrl.setType(MessageType.official),
                behavior: HitTestBehavior.opaque,
                child: Container(
                  alignment: Alignment.center,
                  child: Text('Official'.tr,
                      style: ctrl.currentType.value == MessageType.official
                          ? FStyle.getBTS(14.sp)
                          : FStyle.getHTS(14.sp)),
                ),
              )),
              Expanded(
                  child: Stack(
                children: [
                  GestureDetector(
                    onTap: () => ctrl.setType(MessageType.cats),
                    behavior: HitTestBehavior.opaque,
                    child: Container(
                      alignment: Alignment.center,
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Expanded(child: SizedBox()),
                          Text('Cats'.tr,
                              style: ctrl.currentType.value == MessageType.cats
                                  ? FStyle.getBTS(14.sp)
                                  : FStyle.getHTS(14.sp)),
                          Expanded(
                              child: !BaseData().haveCatChat
                                  ? SizedBox()
                                  : Row(
                                      children: [
                                        Container(
                                          margin: EdgeInsets.only(
                                              right: 10, bottom: 20),
                                          decoration: BoxDecoration(
                                              borderRadius:
                                                  BorderRadius.circular(100),
                                              color: Colors.red),
                                          width: 7,
                                          height: 7,
                                        ),
                                        Spacer()
                                      ],
                                    )),
                        ],
                      ),
                    ),
                  ),
                ],
              )),
            ],
          ),
        ));
  }

  _oItem(OfficialInfo item, BuildContext context) {
    return Container(
      padding: EdgeInsets.only(top: 16),
      decoration: BoxDecoration(
          border: Border(
        bottom: BorderSide(width: 0.2, color: FColor.textHint),
      )),
      child: Column(
        children: [
          GestureDetector(
            onTap: () {
              // ForgotPasswordPage
              // FRoute.push(FRoute.forgotPassword);
              Navigator.of(context).push(CupertinoPageRoute(builder: (context) {
                return WebPage(
                  initialUrl: 'http://www.followcat.us',
                  title: 'Message',
                );
              }));
            },
            child: Container(
                margin: EdgeInsets.only(left: 28, right: 28),
                alignment: Alignment.center,
                child: FUtil.isEmptyString(item.imageUrl)
                    ? SizedBox()
                    : ClipRRect(
                        borderRadius: BorderRadius.circular(20),
                        child: FImage(
                          "",
                          url: item.imageUrl,
                          fit: BoxFit.fitWidth,
                        ))),
          ),
          Container(
            margin: EdgeInsets.only(left: 28, right: 28, top: 7, bottom: 7),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(item.title ?? '', style: FStyle.getBTS(16.sp)),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(TimeUtil.convertTime(int.parse(item.ts)),
                        textAlign: TextAlign.left, style: FStyle.getHTS(12.sp)),
                    SizedBox(height: 5),
                    Text("Followcat",
                        textAlign: TextAlign.left,
                        style: FStyle.getHTS(12.sp,
                            color: FColor.colorBlue4D5DFA)),
                  ],
                )
              ],
            ),
          )
        ],
      ),
    );
  }
}
