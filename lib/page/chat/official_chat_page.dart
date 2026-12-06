import 'package:followcat/base_widget/f_image.dart';
import 'package:followcat/common/f_color.dart';
import 'package:followcat/util/f_util.dart';

import 'package:flutter/material.dart';
import 'package:followcat/compat/getx_shim.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../base_widget/f_appbar.dart';
import 'chat_page_logic.dart';

class OfficialChatPage extends StatefulWidget {
  const OfficialChatPage({super.key});

  @override
  State<OfficialChatPage> createState() => _OfficialChatPageState();
}

class _OfficialChatPageState extends State<OfficialChatPage> {
  final logic = Get.put(ChatPageLogic());
  late String text;
  late TextEditingController controller;
  List<String> chatList = [
    'Hello! Yes, there are kittens, Age 1.5months. will be ready to move in lateoctober or erly november',
    'Your device has charged!'
  ];
  late ScrollController scrollController;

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
      appBar: const FAppBar(title: 'Followcat'),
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
                        return _item(chatList[index], index);
                      }))),
          // Container(
          //   color: FColor.colorGrayF5F5F5,
          //   padding: EdgeInsets.only(top: 10.w, bottom: 10.w),
          //   child: BorderWidget(
          //       decoration: BoxDecoration(
          //           borderRadius: BorderRadius.circular(20),
          //           color: FColor.white),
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

  Widget _item(String text, int index) {
    // AppLog.d("============> ${item.isMy}, $nextMy");
    return Padding(
        padding: const EdgeInsets.symmetric(vertical: 5),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            const FImage('assets/icons_v2.1/maomao.png',
                url: '', width: 50, height: 50, radius: 100),
            Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Container(
                  constraints: BoxConstraints(
                    maxWidth: MediaQuery.of(context).size.width - 120,
                  ),
                  margin: const EdgeInsets.only(bottom: 40),
                  padding: const EdgeInsets.fromLTRB(15, 4.5, 15, 4.5),
                  decoration: BoxDecoration(
                    color: index == 1
                        ? const Color(0xFF1A1A1A)
                        : const Color(0xFFF5F5F5),
                    borderRadius: const BorderRadius.only(
                        topLeft: Radius.circular(15),
                        topRight: Radius.circular(15),
                        bottomRight: Radius.circular(15)),
                  ),
                  child: Text(
                    text,
                    textAlign: TextAlign.left,
                    style: FStyle.getHTS(16.sp,
                        color: index == 1
                            ? const Color(0xFFB3FC03)
                            : const Color(0xFFF13C03)),
                  ),
                ),
              ],
            )
          ],
        ));
  }
}
