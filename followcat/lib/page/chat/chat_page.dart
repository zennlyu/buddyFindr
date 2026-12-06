import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:followcat/base_widget/f_image.dart';
import 'package:followcat/base_widget/f_tips.dart';
import 'package:followcat/common/f_color.dart';
import 'package:followcat/common/storage_manager.dart';
import 'package:followcat/model/chat_info.dart';
import 'package:followcat/model/user_pet.dart';
import 'package:followcat/util/event_bus_action.dart';
import 'package:followcat/util/f_util.dart';
import 'package:followcat/util/websocket_manager.dart';

import 'package:flutter/material.dart';
import 'package:followcat/common/language.dart';
import 'package:followcat/util/nav.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../base_widget/border_widget.dart';
import '../../base_widget/f_appbar.dart';
import 'package:followcat/core/event_bus.dart';
import 'package:followcat/core/app_log.dart';
import 'package:followcat/data/app_ui_state.dart';
import 'package:followcat/data/session_store.dart';
import 'package:followcat/data/pet_store.dart';

class ChatPage extends StatefulWidget {
  const ChatPage({super.key});

  @override
  State<ChatPage> createState() => _ChatPageState();
}

class _ChatPageState extends State<ChatPage> with WidgetsBindingObserver {
  late String friendPetId;
  late String friendUserId;
  late String friendPetAvt;
  late String friendPetName;
  late ChatUser sendUser;
  late String text;
  late TextEditingController controller;
  List<UserPet> petList = <UserPet>[];

  List<ChatInfo> chatList = [];
  late StreamSubscription sentMsgResultSubscription;
  late StreamSubscription getMsgEventSubscription;
  late ChatInfo chatInfo;
  late ScrollController scrollController;

  // 输入框的焦点实例
  late FocusNode _focusNode;
  // 当前键盘是否是激活状态
  bool isKeyboardActived = false;

  @override
  void initState() {
    final args = Nav.arguments;
    if (args is Map) {
      friendPetId = args["friendPetId"];
      friendUserId = args["friendUserId"];
      friendPetAvt = args["friendPetAvt"];
      friendPetName = args["friendPetName"];
      sendUser = args["sendUser"];
    }
    scrollController = ScrollController();
    _focusNode = FocusNode();
    // 监听输入框焦点变化
    _focusNode.addListener(_onFocus);
    // 创建一个界面变化的观察者
    WidgetsBinding.instance.addObserver(this);
    WebSocketManager().printStatus();
    AppLog.d('chat user id = $friendUserId pet id = $friendPetId');
    controller = TextEditingController();
    var chatHistory = StorageManager.sharedPreferences.getStringList(
        "${FStorageKey.chatMessageListHistory}${PetStore().defaultPetInfo.petId ?? ''}$friendUserId$friendPetId");
    if (chatHistory != null) {
      chatList = chatHistory.map((e) {
        return ChatInfo.fromJson(json.decode(e));
      }).toList();
    }

    _getMsg();
    _listenChatInfo();
    WidgetsBinding.instance.addPostFrameCallback((timeStamp) {
      Future.delayed(
          const Duration(milliseconds: 100),
          () => scrollController
              .jumpTo(scrollController.position.maxScrollExtent));
    });
    super.initState();
  }

  _onFocus() {
    if (_focusNode.hasFocus) {
      // 聚焦时候的操作

      return;
    }

    // 失去焦点时候的操作
    isKeyboardActived = false;
  }

  @override
  void didChangeMetrics() {
    super.didChangeMetrics();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      // 当前是安卓系统并且在焦点聚焦的情况下
      if (Platform.isAndroid && _focusNode.hasFocus) {
        if (isKeyboardActived) {
          Future.delayed(
              const Duration(milliseconds: 100),
              () => scrollController
                  .jumpTo(scrollController.position.maxScrollExtent));
          // isKeyboardActived = false;
          // // 使输入框失去焦点
          // _focusNode.unfocus();
          return;
        }
        isKeyboardActived = true;
      }
    });
  }

  _getMsg() {
    var data = {
      "cmd": WebSocketManager.getDialog,
      "sender": {
        'userid': '${SessionStore().userToken.userid}',
        'pet_id': '${sendUser.petId ?? PetStore().defaultPetInfo.petId}',
        'name': '${sendUser.name ?? PetStore().defaultPetInfo.name}',
        'avt': '${sendUser.avt ?? PetStore().defaultPetInfo.avt}',
      }, //int64
      "recipient": {
        'userid': friendUserId,
        'pet_id': friendPetId,
        'name': friendPetName,
        'avt': friendPetAvt,
      }, //int64
    };
    WebSocketManager().send(data);
  }

  _listenChatInfo() {
    //监听发送结果
    sentMsgResultSubscription =
        eventBus.on<SentMsgResultEvent>().listen((event) async {
      if (event.result == true) {
        controller.clear();
        text = '';
        chatInfo.mid = event.data?['mid'];
        chatList.add(chatInfo);
        saveChatList();
        setState(() {});
        Future.delayed(
            const Duration(milliseconds: 200),
            () => scrollController
                .jumpTo(scrollController.position.maxScrollExtent));
      } else {
        FTips.toast('Send Fail'.tr);
      }
    });
    //监听他人发送的数据
    getMsgEventSubscription = eventBus.on<GetMsgEvent>().listen((event) async {
      AppUiState().setHaveCatChat(false);
      if (FUtil.isNotEmptyList(event.chatList!)) {
        addDataFromEventList(event.chatList!);
        saveChatList();
        setState(() {});
        Future.delayed(
            const Duration(milliseconds: 200),
            () => scrollController
                .jumpTo(scrollController.position.maxScrollExtent));
      }
    });
  }

  void addDataFromEventList(List<ChatInfo> list) {
    for (ChatInfo infoJ in list) {
      bool isHas = false;
      for (ChatInfo infoK in chatList) {
        if (infoK.mid == infoJ.mid) {
          isHas = true;
          break;
        }
      }
      if (isHas) {
        AppLog.d('cached new data====>${infoJ.latestMsg}');
        chatList.add(infoJ);
      }
    }
  }

  Future<void> saveChatList() async {
    //缓存聊天记录
    await StorageManager.sharedPreferences.setStringList(
        "${FStorageKey.chatMessageListHistory}${PetStore().defaultPetInfo.petId ?? ''}$friendUserId$friendPetId",
        chatList.map((e) {
          return json.encode(e.toJson());
        }).toList());
  }

  @override
  void dispose() {
    sentMsgResultSubscription.cancel();
    getMsgEventSubscription.cancel();
    _focusNode.dispose();
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: FAppBar(
        title: friendPetName,
        // actions: [
        //   Center(
        //     child: GestureDetector(
        //         behavior: HitTestBehavior.opaque,
        //         onTap: () {
        //           follow();
        //         },
        //         child: Container(
        //           width: 50,
        //           height: 50,
        //           alignment: Alignment.center,
        //           // color: Colors.red,
        //           child: isFollow
        //               ? FSvgImage(
        //                   'assets/icons/favorite.svg',
        //                   color: FColor.colorBlue4D5DFA,
        //                 )
        //               : FSvgImage('assets/icons/favorite_border.svg',
        //                   color: FColor.colorBlue4D5DFA),
        //         )),
        //   ),
        // ],
      ),
      backgroundColor: FColor.white,
      body: Column(
        // mainAxisSize: MainAxisSize.min,
        // crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
              child: Padding(
                  padding: EdgeInsets.only(
                    left: 30.w,
                    right: 30.w,
                  ),
                  child: ListView.builder(
                      controller: scrollController,
                      itemCount: FUtil.lengthOfList(chatList),
                      itemBuilder: (context, index) {
                        return _item(
                          chatList[index],
                          index == chatList.length - 1
                              ? false
                              : chatList[min(index + 1, chatList.length - 1)]
                                  .isMine(SessionStore().userToken.userid),
                        );
                      }))),
          Container(
            color: FColor.colorGrayF5F5F5,
            padding: EdgeInsets.only(top: 10.w, bottom: 10.w),
            child: BorderWidget(
                decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(20),
                    color: FColor.white),
                child: TextFormField(
                  focusNode: _focusNode,
                  textAlign: TextAlign.left,
                  controller: controller,
                  decoration: InputDecoration(
                      border: InputBorder.none,
                      focusedBorder: InputBorder.none,
                      enabledBorder: InputBorder.none,
                      contentPadding: const EdgeInsets.only(left: 15),
                      hintText: '',
                      hintStyle: FStyle.getHTS(
                        18.sp,
                      ),
                      isCollapsed: true),
                  style: FStyle.getBTS(18.sp),
                  onChanged: (t) {
                    setState(() {
                      text = t;
                    });
                  },
                  onFieldSubmitted: (_) {
                    _sendMsg();
                  },
                )),
          ),
        ],
      ),
    );
  }

  void _sendMsg() {
    if (text.isEmpty) {
      FTips.toast('The text cannot be empty');
      return;
    }
    AppLog.d('send');
    chatInfo = ChatInfo(
        sender: ChatUser(
            userid: SessionStore().userToken.userid,
            petId: sendUser.petId ?? PetStore().defaultPetInfo.petId,
            name: sendUser.name ?? PetStore().defaultPetInfo.name,
            avt: sendUser.avt ?? PetStore().defaultPetInfo.avt),
        recipient: ChatUser(
          userid: friendUserId,
          petId: friendPetId,
          name: friendPetName,
          avt: friendPetAvt,
        ),
        msg: Msg(text: text),
        msgType: 'text');
    var data = {
      "cmd": WebSocketManager.sendMsg,
      "sender": {
        'userid': SessionStore().userToken.userid,
        'pet_id': sendUser.petId ?? PetStore().defaultPetInfo.petId,
        // 'name':'${PetStore().defaultPetInfo.name}',
        // 'avt':'${PetStore().defaultPetInfo.avt}',
      }, //int64
      "recipient": {
        'userid': friendUserId,
        'pet_id': friendPetId,
        // 'name':friendPetName,
        // 'avt':friendPetAvt,
      }, //int64
      "msg_type": "text", //消息类型，text，image
      "msg": {'text': text} //格式如下
    };
    WebSocketManager().send(data);
  }

  Widget _item(ChatInfo item, bool nextMy) {
    // AppLog.d("============> ${item.isMy}, $nextMy");
    if (item.isMine(SessionStore().userToken.userid)) {
      //他人
      return Padding(
          padding: const EdgeInsets.symmetric(vertical: 5),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              FImage('', url: friendPetAvt, width: 50, height: 50, radius: 100),
              Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Container(
                    constraints: BoxConstraints(
                      maxWidth: MediaQuery.of(context).size.width - 180,
                    ),
                    margin: const EdgeInsets.only(bottom: 40),
                    padding: const EdgeInsets.fromLTRB(15, 4.5, 15, 4.5),
                    decoration: const BoxDecoration(
                      color: FColor.colorBlueE9ECFF,
                      borderRadius: BorderRadius.only(
                          topLeft: Radius.circular(15),
                          topRight: Radius.circular(15),
                          bottomRight: Radius.circular(15)),
                    ),
                    child: Text(
                      item.msg?.text ?? '',
                      textAlign: TextAlign.right,
                      style: FStyle.getHTS(16.sp, color: FColor.black),
                    ),
                  ),
                ],
              )
            ],
          ));
    }
    //自己
    return Padding(
        padding: const EdgeInsets.symmetric(vertical: 5),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Container(
                  constraints: BoxConstraints(
                    maxWidth: MediaQuery.of(context).size.width - 180,
                  ),
                  margin: const EdgeInsets.only(bottom: 40),
                  padding: const EdgeInsets.fromLTRB(15, 4.5, 15, 4.5),
                  decoration: const BoxDecoration(
                    color: FColor.colorBlue6C7AF4,
                    borderRadius: BorderRadius.only(
                      topLeft: Radius.circular(15),
                      bottomLeft: Radius.circular(15),
                      topRight: Radius.circular(15),
                    ),
                  ),
                  child: Text(
                    item.msg?.text ?? '',
                    textAlign: TextAlign.left,
                    style: FStyle.getHTS(16.sp, color: FColor.white),
                  ),
                ),
              ],
            ),
            FImage('',
                url: sendUser.avt ?? PetStore().defaultPetInfo.avt,
                width: 50,
                height: 50,
                radius: 100)
          ],
        ));
  }
}
