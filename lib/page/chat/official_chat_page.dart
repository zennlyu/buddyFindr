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

class OfficialChatPage extends StatefulWidget {
  @override
  _OfficialChatPageState createState() => _OfficialChatPageState();
}

class _OfficialChatPageState extends State<OfficialChatPage> {
  final logic = Get.put(ChatPageLogic());
  String text;
  TextEditingController controller;
  List<String> chatList = ['Hello! Yes, there are kittens, Age 1.5months. will be ready to move in lateoctober or erly november','Your device has charged!'];
  ScrollController scrollController;

  @override
  void initState() {
    scrollController = ScrollController();

    controller = TextEditingController();

    init();
    super.initState();
  }

  @override
  void dispose() {

    super.dispose();
  }

  init() async {}

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: FAppBar(
        title: 'Followcat'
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
                          chatList[index],index
                        );
                      }))),
          // Container(
          //   color: FColor.colorGrayF5F5F5,
          //   padding: EdgeInsets.only(top: 10.w, bottom: 10.w),
          //   child: BorderWidget(
          //       decoration: BoxDecoration(
          //           borderRadius: BorderRadius.circular(20),
          //           color: Colors.white),
          //       child: TextFormField(
          //         textAlign: TextAlign.left,
          //         controller: controller,
          //         decoration: InputDecoration(
          //             border: InputBorder.none,
          //             focusedBorder: InputBorder.none,
          //             enabledBorder: InputBorder.none,
          //             contentPadding: EdgeInsets.only(left: 15),
          //             hintText: '',
          //             hintStyle: FStyle.getHTS(
          //               18.sp,
          //             ),
          //             isCollapsed: true),
          //         style: FStyle.getBTS(18.sp),
          //         onChanged: (t) {
          //           setState(() {
          //             text = t;
          //           });
          //         },
          //         onFieldSubmitted: (_) {},
          //       )),
          // ),
        ],
      ),
    );
  }

  Widget _item(String,index) {
    // print("============> ${item.isMy}, $nextMy");
    return Padding(
        padding: EdgeInsets.symmetric(vertical: 5),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            FImage( 'assets/icons_v2.1/maomao.png',
                url:'', width: 50, height: 50, radius: 100),
            Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Container(
                  constraints: BoxConstraints(
                    maxWidth: MediaQuery.of(context).size.width - 120,
                  ),
                  margin: EdgeInsets.only(bottom: 40),
                  padding: EdgeInsets.fromLTRB(15, 4.5, 15, 4.5),
                  decoration: BoxDecoration(
                    color:  index == 1? Color(0xFF1A1A1A):Color(0xFFF5F5F5),
                    borderRadius: BorderRadius.only(
                        topLeft: Radius.circular(15),
                        topRight: Radius.circular(15),
                        bottomRight: Radius.circular(15)),
                  ),
                  child: Text(
                    String,
                    textAlign: TextAlign.left,
                    style: FStyle.getHTS(16.sp, color:index==1? Color(0xFFB3FC03):Color(0xFFF13C03)),
                  ),
                ),
              ],
            )
          ],
        ));
  }
}
