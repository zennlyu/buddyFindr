import 'package:followcat/common/f_color.dart';
import 'package:followcat/data/user_data.dart';
import 'package:followcat/model/pet_info.dart';
import 'package:followcat/base_widget/f_image.dart';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import '../util/f_route.dart';

class LogoutBottomSheet {
  static Future openModalBottomSheet({@required BuildContext context}) async {
    return await showModalBottomSheet(
        context: context,
        builder: (BuildContext context) {
          return Container(
            height: 256.0,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Container(
                  margin: EdgeInsets.only(left: 32.w, top: 29.w),
                  height: 24.w,
                  alignment: Alignment.centerLeft,
                  child: Text('Account'.tr,
                      textAlign: TextAlign.center, style: FStyle.getBTS(20.sp)),
                ),
                Container(
                    height: 24.w,
                    alignment: Alignment.centerLeft,
                    margin: EdgeInsets.only(left: 32.w, bottom: 20.w),
                    child: Text(
                      '@${UserData().userInfo.name}',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: Color(0xff979797)),
                    )),
                GestureDetector(
                  onTap: () {
                    Navigator.pop(context);
                    UserData().logout();
                  },
                  behavior: HitTestBehavior.opaque,
                  child: Container(
                      margin: EdgeInsets.only(left: 32.w),
                      height: 80,
                      alignment: Alignment.centerLeft,
                      width: MediaQuery.of(context).size.width,
                      child: Text('Logout'.tr,
                          textAlign: TextAlign.center,
                          style:
                              FStyle.getHTS(16.sp, color: Color(0xff3333CC)))),
                ),
                GestureDetector(
                  onTap: () {
                    UserData().logout(jumpController: false);
                    FRoute.offAll(FRoute.createAccountPage);
                  },
                  behavior: HitTestBehavior.opaque,
                  child: Container(
                      margin: EdgeInsets.only(left: 32.w),
                      alignment: Alignment.centerLeft,
                      width: MediaQuery.of(context).size.width,
                      child: Text('Creat a new account'.tr,
                          textAlign: TextAlign.center,
                          style:
                              FStyle.getHTS(16.sp, color: Color(0xff3333CC)))),
                ),
              ],
            ),
          );
        });
  }
}

class AddPetBottomSheet {
  Future openModalBottomSheet({@required BuildContext context}) async {
    return await showModalBottomSheet(
        context: context,
        builder: (BuildContext context) {
          return Container(
            height: 256.0,
            child: ListView(
              children: <Widget>[
                ...UserData().removeDefaultList.map((e) => _item(e)),
              ],
            ),
          );
        });
  }

  List<Widget> content() {
    return UserData().removeDefaultList.map((e) => _item(e));
  }

  Widget _item(PetInfo info) {
    return Row(
      children: [
        FImage(
          'assets/icons/cat.png',
          width: 35.w,
          height: 35.w,
          radius: 100,
          url: info.avt,
        ),
        Text(
          info.name,
          style: FStyle.getPTS(12),
        ),
        Image.asset(
          'assets/icons_v2.1/pet_check.png',
        )
      ],
    );
  }

// _item(BuildContext context, int index) {
//   if (FUtil.lengthOfList(UserData().removeDefaultList) > index)
//     return GestureDetector(
//         behavior: HitTestBehavior.opaque,
//         onTap: () {
//           UserData().setDefaultPetInfo(UserData().removeDefaultList[index]);
//           // setState(() {});
//         },
//         child: Container(
//           padding: EdgeInsets.only(bottom: 12.w),
//           alignment: Alignment.centerRight,
//           child: Row(
//             mainAxisAlignment: MainAxisAlignment.end,
//             children: [
//               // FSvgImage('assets/icons/sync_alt_black.svg', width: 20, height: 20),
//               SizedBox(width: 10.w),
//               FImage(
//                 'assets/icons/cat.png',
//                 width: 35.w,
//                 height: 35.w,
//                 radius: 100,
//                 url: UserData().removeDefaultList[index].avt,
//               )
//             ],
//           ),
//         )
//     );
//   return GestureDetector(
//     onTap: () {
//       SimpleConfirmDialog.show(context: context, content: '',title: 'Add a pet'.tr,cancelButtonString: 'Cat'.tr,okButtonString: 'Dog'.tr,onOK: (){
//         FRoute.push(FRoute.catInfo, arguments: {'form': FRoute.home,'petType':PetType.dog});
//       },onCancel: (){
//         FRoute.push(FRoute.catInfo, arguments: {'form': FRoute.home,'petType':PetType.cat});
//       });
//     },
//     behavior: HitTestBehavior.opaque,
//     child: Container(
//       padding: EdgeInsets.only(bottom: 12.w),
//       alignment: Alignment.centerRight,
//       child: Row(
//         mainAxisAlignment: MainAxisAlignment.end,
//         children: [
//           Container(
//             width: 35.w,
//             height: 35.w,
//             decoration: BoxDecoration(color: FColor.borderBg, borderRadius: BorderRadius.circular(100)),
//             alignment: Alignment.center,
//             child: FSvgImage('assets/icons_v2.1/add.svg', width: 17, height: 17),
//           )
//         ],
//       ),
//     ),
//   );
// }
}
