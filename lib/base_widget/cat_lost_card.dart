import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'dart:ui';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../data/user_data.dart';
import '../model/chat_info.dart';
import 'f_image.dart';


class CatLostCard extends StatefulWidget {
  final String friendPetId;
  final String friendUserId;
  final String friendPetAvt;
  final String friendPetName;
  final Function updateFollow;
  final ChatUser sendUser;
  CatLostCard (this.friendPetId,this.friendUserId,this.friendPetAvt,this.friendPetName,{this.updateFollow,this.sendUser});
  static Future show(BuildContext context, String friendPetId,String friendUserId,String friendPetAvt,String friendPetName,{Function updateFollow, ChatUser sendUser}) async {
    return showModalBottomSheet(
        context: context,
        isScrollControlled: true,
        shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.only(topRight: Radius.circular(10), topLeft: Radius.circular(10))),
        builder: (context) {
          return CatLostCard(friendPetId,friendUserId,friendPetAvt,friendPetName,updateFollow:updateFollow,sendUser:sendUser);
        });
  }
  @override
  State<CatLostCard> createState() => _CatLostCard();
}

class _CatLostCard extends State<CatLostCard> {
  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Container(
          width: 400, // 宽
          height: 150,	// 高
          decoration: BoxDecoration(
            color: Color.fromRGBO(208, 239, 232, 0), // 背景色
            borderRadius: BorderRadius.circular((30)), // 圆角
          ),
          child: Stack(
            children: [
              Center(
                child: ClipRRect(
                  borderRadius: BorderRadius.all(Radius.circular(35)),
                  child: BackdropFilter(
                    filter: ImageFilter.blur(
                      sigmaX: 10,
                      sigmaY: 10,
                    ),
                    child: Container(
                      color: Colors.white,
                      child: Column(
                        children: [
                          Container(
                            height: 40,
                            margin: EdgeInsets.all(10.0),
                            decoration: BoxDecoration(
                            color: Color.fromRGBO(123, 236, 200, 1), // 背景色
                            borderRadius: BorderRadius.circular((60)), // 圆角
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                              Text('JIMMY LOST',
                                    style: TextStyle(color: Colors.black, fontSize: 20, fontWeight: FontWeight.bold),
                                  ),
                              ],
                            ),
                          ),
                          Container(
                            height: 52,
                            margin: EdgeInsets.all(10.0),
                            decoration: BoxDecoration(
                              color: Color.fromRGBO(1, 1, 1, 0), // 背景色
                              borderRadius: BorderRadius.circular((60)), // 圆角
                            ),
                            child: Row(
                              children: [
                                Expanded(flex: 1,child: FImage('assets/icons/cat.png',
                                    width: 50.w, height: 50.w, url: UserData().defaultPetInfo?.avt, radius: 100),),
                                Expanded(
                                    flex: 1,
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      mainAxisAlignment: MainAxisAlignment.center,
                                      children: [
                                        Text("Call"),
                                        Text("Reward"),
                                        Text("Distance"),
                                      ],
                                    )
                                ),
                                Expanded(flex: 1,child: Text("")),
                                Expanded(
                                    flex: 1,
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.end,
                                      mainAxisAlignment: MainAxisAlignment.center,
                                      children: [
                                        Text("12345678"),
                                        Text("100\$"),
                                        Text("3km"),
                                      ],
                                    )
                                ),
                                SizedBox(width: 10.w),
                              ],
                            ),
                          ),

                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        )
      ]
    );
  }
}