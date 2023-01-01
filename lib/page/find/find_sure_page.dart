// import 'package:followcat/base_widget/button_widget.dart';
// import 'package:followcat/common/f_color.dart';
// import 'package:followcat/data/user_data.dart';
// import 'package:followcat/util/f_route.dart';
// import 'package:flutter/material.dart';
// import 'package:get/get.dart';
// import 'package:flutter_screenutil/flutter_screenutil.dart';
//
// import 'find_logic.dart';
//
// class FindSurePage extends StatelessWidget {
//   final Function changeSet;
//   FindSurePage({this.changeSet});
//   final logic = Get.put(FindLogic());
//
//   @override
//   Widget build(BuildContext context) {
//     if(UserData().defaultCollarInfo == null || UserData().defaultCollarInfo.online == false){
//       return Scaffold(
//         body: Column(
//           children: [
//             Container(
//               alignment: Alignment.center,
//
//               padding: EdgeInsets.only(left: 57.w,right: 46.w,top: 239.w),
//               child: Text('Please bind the collar first'.tr,style: FStyle.getBTS(24.sp),textAlign: TextAlign.center),
//             ),
//             Expanded(child: SizedBox()),
//             ButtonWidget(
//               color: FColor.colorBlue6C8AF4,
//               radius: 31.w,
//               height: 48.w,
//               title: 'OK'.tr,
//               margin: EdgeInsets.symmetric(horizontal: 26),
//               onTap: (){
//                 changeSet();
//               },
//             ),
//             SizedBox(height: 20.w),
//           ],
//         ),
//       );
//     }
//
//     return Scaffold(
//       body: Column(
//         children: [
//           Container(
//             alignment: Alignment.center,
//
//             padding: EdgeInsets.only(left: 57.w,right: 46.w,top: 239.w),
//             child: Text('This mode consumes power \nvery fast !\nStill try it ?'.tr,style: FStyle.getBTS(24.sp),textAlign: TextAlign.center),
//           ),
//           Expanded(child: SizedBox()),
//           Container(
//             height: 65.w,
//             child: TextButton(
//
//                 onPressed: (){
//                   changeSet();
//                 }, child: Text('No'.tr,style: FStyle.getHTS(18.sp))),
//           ),
//           ButtonWidget(
//             radius: 31.w,
//             height: 48,
//             title: 'YES'.tr,
//             color: FColor.colorBlue6C8AF4,
//             margin: EdgeInsets.symmetric(horizontal: 26),
//             onTap:()=> logic.clickAgree(),
//           ),
//           SizedBox(height: 20.w),
//         ],
//       ),
//     );
//   }
// }
