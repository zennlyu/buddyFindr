import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:followcat/base_widget/border_widget.dart';
import 'package:followcat/base_widget/f_image.dart';
import 'package:followcat/base_widget/f_tips.dart';
import 'package:followcat/common/f_color.dart';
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

import '../main.dart';
import '../util/f_route.dart';
import 'bubble/bubble.dart';

class ChatBottomSheet extends StatefulWidget {
  final String friendPetId;
  final String friendUserId;
  final String friendPetAvt;
  final String friendPetName;
  final Function updateFollow;
  final ChatUser sendUser;

  ChatBottomSheet(
      this.friendPetId,
      this.friendUserId,
      this.friendPetAvt,
      this.friendPetName, {
        this.updateFollow,
        this.sendUser
      });

  static Future show(BuildContext context, String friendPetId,
      String friendUserId, String friendPetAvt, String friendPetName,
      {Function updateFollow, ChatUser sendUser}) async {
    FRoute.push(FRoute.chatPage, arguments: {
      "friendPetId": friendPetId,
      "friendUserId": friendUserId,
      "friendPetAvt": friendPetAvt,
      "friendPetName": friendPetName,
      "updateFollow": updateFollow,
      "sendUser": sendUser,
    });
    // return showModalBottomSheet(
    //     context: context,
    //     isScrollControlled: true,
    //     shape: RoundedRectangleBorder(
    //         borderRadius: BorderRadius.only(
    //             topRight: Radius.circular(10), topLeft: Radius.circular(10))),
    //     builder: (context) {
    //       return ChatBottomSheet(
    //           friendPetId, friendUserId, friendPetAvt, friendPetName,
    //           updateFollow: updateFollow, sendUser: sendUser);
    //
    //     });
  }

  @override
  _ChatBottomSheetState createState() => _ChatBottomSheetState();
}

class _ChatBottomSheetState extends State<ChatBottomSheet> {
  String text;
  TextEditingController controller;
  List<UserPet> petList = <UserPet>[];

  bool isFollow = false;
  List<ChatInfo> chatList = [];
  StreamSubscription sentMsgResultSubscription;
  StreamSubscription getMsgEventSubscription;
  ChatInfo chatInfo;
  ScrollController scrollController;

  @override
  void initState() {
    scrollController = ScrollController();
    WebSocketManager().printStatus();
    print('聊天用户id = ${widget.friendUserId} 猫id = ${widget.friendPetId}');
    controller = TextEditingController();
    _getMsg();
    _listenChatInfo();
    init();
    super.initState();
  }

  _getMsg() {
    var data = {
      "cmd": WebSocketManager.getDialog,
      "sender": {
        'userid': '${UserData().userToken.userid}',
        'pet_id':
            '${widget.sendUser?.petId ?? UserData().defaultPetInfo.petId}',
        'name': '${widget.sendUser?.name ?? UserData().defaultPetInfo.name}',
        'avt': '${widget.sendUser?.avt ?? UserData().defaultPetInfo.avt}',
      }, //int64
      "recipient": {
        'userid': widget.friendUserId,
        'pet_id': widget.friendPetId,
        'name': widget.friendPetName,
        'avt': widget.friendPetAvt,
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
        chatInfo.mid = event.data['mid'];
        chatList.add(chatInfo);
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
        chatList.addAll(event.chatList);
        setState(() {});
      }
    });
  }

  @override
  void dispose() {
    sentMsgResultSubscription.cancel();
    getMsgEventSubscription.cancel();
    super.dispose();
  }

  init() async {
    FLoading.show();
    //获取关注列表
    petList = await FComposer.compose<List<UserPet>>(FService.followList(),
            FRequestCallback(parse: (data) {
          return UserPet.listFromJson(data['list']);
        })) ??
        [];
    //判断是否关注
    if (petList
        .map((element) => element.petId)
        .toList()
        .contains(widget.friendPetId)) {
      isFollow = true;
    }
    setState(() {});
    FLoading.dismiss();
  }

  //关注
  follow() async {
    FLoading.show();
    if (isFollow) {
      await FComposer.compose(
          FService.deleteFollow(widget.friendPetId),
          FRequestCallback(onSuccess: (d) {
            isFollow = false;
            setState(() {});
          }, parse: (data) {
            return data;
          }));
    } else {
      await FComposer.compose(
          FService.follow(widget.friendPetId),
          FRequestCallback(onSuccess: (d) {
            isFollow = true;
            setState(() {});
          }, parse: (data) {
            return data;
          }));
    }
    if (widget.updateFollow != null) {
      widget.updateFollow(isFollow);
    }
    FLoading.dismiss();
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
        height: MediaQuery.of(context).size.height * 0.8,
        child: Scaffold(
          body: Padding(
            padding: EdgeInsets.only(
                top: 33.w, left: 30.w, right: 30.w, bottom: 20.w),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  alignment: Alignment.centerLeft,
                  padding: EdgeInsets.only(bottom: 10.w),
                  child: Row(
                    children: [
                      Text(widget.friendPetName, style: FStyle.getBTS(17.sp)),
                      Expanded(child: SizedBox()),
                      GestureDetector(
                        behavior: HitTestBehavior.opaque,
                        onTap: () {
                          follow();
                        },
                        child: isFollow
                            ? FSvgImage('assets/icons/favorite.svg')
                            : FSvgImage('assets/icons/favorite_border.svg'),
                      )
                    ],
                  ),
                ),
                Expanded(
                    child: ListView.builder(
                        controller: scrollController,
                        itemCount: FUtil.lengthOfList(chatList),
                        itemBuilder: (context, index) {
                          return _item(chatList[index]);
                        })),
                SizedBox(height: 20.w),
                Row(
                  children: [
                    Expanded(
                      child: BorderWidget(
                          margin: EdgeInsets.only(right: 20.w),
                          child: TextFormField(
                            textAlign: TextAlign.center,
                            maxLength: 10,
                            controller: controller,
                            onChanged: (t) {
                              setState(() {
                                text = t;
                              });
                            },
                            decoration: InputDecoration(
                                border: InputBorder.none,
                                focusedBorder: InputBorder.none,
                                enabledBorder: InputBorder.none,
                                contentPadding: EdgeInsets.only(left: 10),
                                counterText: '',
                                hintStyle: TextStyle(
                                    fontSize: 14.sp, color: FColor.textHint),
                                isCollapsed: true),
                            style: FStyle.getBTS(14.sp),
                          )),
                    ),
                    GestureDetector(
                      onTap: () {
                        print('发送');
                        chatInfo = ChatInfo(
                            sender: ChatUser(
                                userid: UserData().userToken.userid,
                                petId: widget.sendUser?.petId ??
                                    UserData().defaultPetInfo.petId,
                                name: widget.sendUser?.name ??
                                    UserData().defaultPetInfo.name,
                                avt: widget.sendUser?.avt ??
                                    UserData().defaultPetInfo.avt),
                            recipient: ChatUser(
                              userid: widget.friendUserId,
                              petId: widget.friendPetId,
                              name: widget.friendPetName,
                              avt: widget.friendPetAvt,
                            ),
                            msg: Msg(text: text),
                            msgType: 'text');
                        var data = {
                          "cmd": WebSocketManager.sendMsg,
                          "sender": {
                            'userid': UserData().userToken.userid,
                            'pet_id': widget.sendUser?.petId ??
                                UserData().defaultPetInfo.petId,
                            // 'name':'${UserData().defaultPetInfo.name}',
                            // 'avt':'${UserData().defaultPetInfo.avt}',
                          }, //int64
                          "recipient": {
                            'userid': widget.friendUserId,
                            'pet_id': widget.friendPetId,
                            // 'name':widget.friendPetName,
                            // 'avt':widget.friendPetAvt,
                          }, //int64
                          "msg_type": "text", //消息类型，text，image
                          "msg": {'text': text} //格式如下
                        };
                        WebSocketManager().send(data);
                      },
                      behavior: HitTestBehavior.opaque,
                      child: Container(
                        decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(3.w),
                            color: FColor.colorBlue4D5DFA),
                        height: 36.w,
                        padding: EdgeInsets.symmetric(horizontal: 5.w),
                        alignment: Alignment.center,
                        child: Text("Send".tr,
                            style: FStyle.getBTS(18.sp, color: Colors.white)),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ));
  }

  Widget _item(ChatInfo item) {
    if (!item.isMy) {
      //他人
      return Padding(
          padding: EdgeInsets.symmetric(vertical: 5),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              FImage(null,
                  url: widget.friendPetAvt,
                  width: 36.w,
                  height: 36.w,
                  radius: 100),
              SizedBox(width: 5),
              Bubble('${item.msg.text ?? ''}',
                  fBubbleType: FBubbleType.left,
                  backGroundColor: FColor.primeColor),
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
            Bubble('${item.msg.text ?? ''}', fBubbleType: FBubbleType.right),
            SizedBox(width: 5),
            FImage(null,
                url: widget.sendUser?.avt ?? UserData().defaultPetInfo.avt,
                width: 36.w,
                height: 36.w,
                radius: 100),
          ],
        ));
  }
}
