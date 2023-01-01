import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:flutter_datetime_picker/flutter_datetime_picker.dart';
import 'package:followcat/base_widget/f_image.dart';
import 'package:followcat/base_widget/f_tips.dart';
import 'package:followcat/common/f_color.dart';
import 'package:followcat/common/storage_manager.dart';
import 'package:followcat/data/base_data.dart';
import 'package:followcat/data/user_data.dart';
import 'package:followcat/model/chat_info.dart';
import 'package:followcat/model/collar_info.dart';
import 'package:followcat/model/user_pet.dart';
import 'package:followcat/network/composer/f_composer.dart';
import 'package:followcat/network/composer/f_request_callback.dart';
import 'package:followcat/network/service/f_service.dart';
import 'package:followcat/util/event_bus_action.dart';
import 'package:followcat/util/f_util.dart';
import 'package:followcat/util/websocket_manager.dart';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:oktoast/oktoast.dart';

import '../../base_widget/border_widget.dart';
import '../../base_widget/f_appbar.dart';
import '../../main.dart';
import '../../base_widget/bubble/bubble.dart';
import 'chat_page_logic.dart';

class ChatPage extends StatefulWidget {
  @override
  _ChatPageState createState() => _ChatPageState();
}

class _ChatPageState extends State<ChatPage> with WidgetsBindingObserver{
  final logic = Get.put(ChatPageLogic());
  String text;
  TextEditingController controller;
  List<UserPet> petList = <UserPet>[];

  bool isFollow = false;
  List<ChatInfo> chatList = [];
  StreamSubscription sentMsgResultSubscription;
  StreamSubscription getMsgEventSubscription;
  ChatInfo chatInfo;
  ScrollController scrollController;

  // 输入框的焦点实例
  FocusNode _focusNode;
  // 当前键盘是否是激活状态
  bool isKeyboardActived = false;

  @override
  void initState() {
    scrollController = ScrollController();
    _focusNode = FocusNode();
    // 监听输入框焦点变化
    _focusNode.addListener(_onFocus);
    // 创建一个界面变化的观察者
    WidgetsBinding.instance.addObserver(this);
    WebSocketManager().printStatus();
    print('聊天用户id = ${logic.friendUserId} 猫id = ${logic.friendPetId}');
    controller = TextEditingController();
    var chatHistory = StorageManager.sharedPreferences.getStringList(
        FStorageKey.chatMessageListHistory + UserData().defaultPetInfo.petId+
            "${logic.friendUserId}" +
            "${logic.friendPetId}");
    if (chatHistory != null) {
      chatList = chatHistory.map((e) {
        return ChatInfo.fromJson(json.decode(e));
      }).toList();
    }

    _getMsg();
    _listenChatInfo();
    init();
    WidgetsBinding.instance.addPostFrameCallback((timeStamp) {
      Future.delayed(
          Duration(milliseconds: 100),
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
              Duration(milliseconds: 100),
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
        'userid': '${UserData().userToken.userid}',
        'pet_id': '${logic.sendUser?.petId ?? UserData().defaultPetInfo.petId}',
        'name': '${logic.sendUser?.name ?? UserData().defaultPetInfo.name}',
        'avt': '${logic.sendUser?.avt ?? UserData().defaultPetInfo.avt}',
      }, //int64
      "recipient": {
        'userid': logic.friendUserId,
        'pet_id': logic.friendPetId,
        'name': logic.friendPetName,
        'avt': logic.friendPetAvt,
      }, //int64
    };
    WebSocketManager().send(data);
  }

  _listenChatInfo() {
    //监听发送结果
    sentMsgResultSubscription =
        eventBus.on<SentMsgResultEvent>().listen((event) async {
      if (event.result) {
        controller.clear();
        text = '';
        chatInfo.mid = event.data['mid'];
        chatList.add(chatInfo);
        saveChatList();
        setState(() {});
        Future.delayed(
            Duration(milliseconds: 200),
            () => scrollController
                .jumpTo(scrollController.position.maxScrollExtent));
      } else {
        FTips.toast('Send Fail'.tr);
      }
    });
    //监听他人发送的数据
    getMsgEventSubscription = eventBus.on<GetMsgEvent>().listen((event) async {
      BaseData().setHaveCatChat(false);
      if (FUtil.isNotEmptyList(event.chatList)) {
        addDataFromEventList(event.chatList);
        saveChatList();
        setState(() {});
        Future.delayed(
            Duration(milliseconds: 200),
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
      if (!isHas) {
        print("缓存新数据====>${infoJ.latestMsg}");
        chatList.add(infoJ);
      }
    }
  }

  Future<void> saveChatList() async {
    //缓存聊天记录
    await StorageManager.sharedPreferences.setStringList(
        FStorageKey.chatMessageListHistory + UserData().defaultPetInfo.petId+
            "${logic.friendUserId}" +
            "${logic.friendPetId}",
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

  init() async {
    // FLoading.show();
    //获取关注列表
    // petList = await FComposer.compose<List<UserPet>>(FService.followList(),
    //         FRequestCallback(parse: (data) {
    //       return UserPet.listFromJson(data['list']);
    //     })) ??
    //     [];
    // //判断是否关注
    // if (petList
    //     .map((element) => element.petId)
    //     .toList()
    //     .contains(logic.friendPetId)) {
    //   isFollow = true;
    // }
    // setState(() {});
    // FLoading.dismiss();
  }

  //关注
  follow() async {
    FLoading.show();
    if (isFollow) {
      await FComposer.compose(
          FService.deleteFollow(logic.friendPetId),
          FRequestCallback(onSuccess: (d) {
            isFollow = false;
            setState(() {});
          }, parse: (data) {
            return data;
          }));
    } else {
      await FComposer.compose(
          FService.follow(logic.friendPetId),
          FRequestCallback(onSuccess: (d) {
            isFollow = true;
            setState(() {});
          }, parse: (data) {
            return data;
          }));
    }
    if (logic.updateFollow != null) {
      logic.updateFollow(isFollow);
    }
    FLoading.dismiss();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: FAppBar(
        title: logic.friendPetName,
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
      backgroundColor: Colors.white,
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
                                  .isMy,
                        );
                      }))),
          Container(
            color: FColor.colorGrayF5F5F5,
            padding: EdgeInsets.only(top: 10.w, bottom: 10.w),
            child: BorderWidget(
                decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(20),
                    color: Colors.white),
                child: TextFormField(
                  focusNode: _focusNode,
                  textAlign: TextAlign.left,
                  controller: controller,
                  decoration: InputDecoration(
                      border: InputBorder.none,
                      focusedBorder: InputBorder.none,
                      enabledBorder: InputBorder.none,
                      contentPadding: EdgeInsets.only(left: 15),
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
    print('发送');
    chatInfo = ChatInfo(
        sender: ChatUser(
            userid: UserData().userToken.userid,
            petId: logic.sendUser?.petId ?? UserData().defaultPetInfo.petId,
            name: logic.sendUser?.name ?? UserData().defaultPetInfo.name,
            avt: logic.sendUser?.avt ?? UserData().defaultPetInfo.avt),
        recipient: ChatUser(
          userid: logic.friendUserId,
          petId: logic.friendPetId,
          name: logic.friendPetName,
          avt: logic.friendPetAvt,
        ),
        msg: Msg(text: text),
        msgType: 'text');
    var data = {
      "cmd": WebSocketManager.sendMsg,
      "sender": {
        'userid': UserData().userToken.userid,
        'pet_id': logic.sendUser?.petId ?? UserData().defaultPetInfo.petId,
        // 'name':'${UserData().defaultPetInfo.name}',
        // 'avt':'${UserData().defaultPetInfo.avt}',
      }, //int64
      "recipient": {
        'userid': logic.friendUserId,
        'pet_id': logic.friendPetId,
        // 'name':logic.friendPetName,
        // 'avt':logic.friendPetAvt,
      }, //int64
      "msg_type": "text", //消息类型，text，image
      "msg": {'text': text} //格式如下
    };
    WebSocketManager().send(data);
  }

  Widget _item(ChatInfo item, bool nextMy) {
    // print("============> ${item.isMy}, $nextMy");
    if (!item.isMy) {
      //他人
      return Padding(
          padding: EdgeInsets.symmetric(vertical: 5),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              FImage(null,
                  url: logic.friendPetAvt, width: 50, height: 50, radius: 100),
              Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Container(
                    constraints: BoxConstraints(
                      maxWidth: MediaQuery.of(context).size.width - 180,
                    ),
                    margin: EdgeInsets.only(bottom: 40),
                    padding: EdgeInsets.fromLTRB(15, 4.5, 15, 4.5),
                    decoration: BoxDecoration(
                      color: FColor.colorBlueE9ECFF,
                      borderRadius: BorderRadius.only(
                          topLeft: Radius.circular(15),
                          topRight: Radius.circular(15),
                          bottomRight: Radius.circular(15)),
                    ),
                    child: Text(
                      '${item.msg.text ?? ''}',
                      textAlign: TextAlign.right,
                      style: FStyle.getHTS(16.sp, color: Colors.black),
                    ),
                  ),
                ],
              )
            ],
          ));
    }
    //自己
    return Padding(
        padding: EdgeInsets.symmetric(vertical: 5),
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
                  margin: EdgeInsets.only(bottom: 40),
                  padding: EdgeInsets.fromLTRB(15, 4.5, 15, 4.5),
                  decoration: BoxDecoration(
                    color: FColor.colorBlue6C7AF4,
                    borderRadius: BorderRadius.only(
                      topLeft: Radius.circular(15),
                      bottomLeft: Radius.circular(15),
                      topRight: Radius.circular(15),
                    ),
                  ),
                  child: Text(
                    '${item.msg.text ?? ''}',
                    textAlign: TextAlign.left,
                    style: FStyle.getHTS(16.sp, color: Colors.white),
                  ),
                ),
              ],
            ),
            FImage(null,
                url: logic.sendUser?.avt ?? UserData().defaultPetInfo.avt,
                width: 50,
                height: 50,
                radius: 100)
          ],
        ));
  }
}
