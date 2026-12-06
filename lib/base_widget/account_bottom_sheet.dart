// import 'dart:async';
//
// import 'package:followcat/base_widget/f_image.dart';
// import 'package:followcat/common/f_color.dart';
// import 'package:followcat/data/user_data.dart';
// import 'package:followcat/model/collar_info.dart';
// import 'package:followcat/network/composer/f_composer.dart';
// import 'package:followcat/network/composer/f_request_callback.dart';
// import 'package:followcat/network/service/f_service.dart';
// import 'package:followcat/util/f_route.dart';
// import 'package:followcat/util/f_util.dart';
// import 'package:flutter/cupertino.dart';
// import 'package:flutter/material.dart';
// import 'package:followcat/compat/getx_shim.dart';
// import 'package:flutter_screenutil/flutter_screenutil.dart';
//
// import 'border_widget.dart';
// import 'button_widget.dart';
// import 'f_tips.dart';
//
// class DetachDeviceBottomSheet extends StatefulWidget {
//   final CollarInfo collarInfo;
//   final String type;
//   DetachDeviceBottomSheet(this.collarInfo, this.type);
//   static Future show(
//       BuildContext context, CollarInfo collarInfo, String type) async {
//     return showModalBottomSheet(
//         context: context,
//         isScrollControlled: true,
//         isDismissible: false,
//         shape: RoundedRectangleBorder(
//             borderRadius: BorderRadius.only(
//                 topRight: Radius.circular(10), topLeft: Radius.circular(10))),
//         builder: (context) {
//           return DetachDeviceBottomSheet(collarInfo, type);
//         });
//   }
//
//   @override
//   _DetachDeviceBottomSheetState createState() =>
//       _DetachDeviceBottomSheetState();
// }
//
// class _DetachDeviceBottomSheetState extends State<DetachDeviceBottomSheet> {
//   String code;
//   @override
//   Widget build(BuildContext context) {
//     return SizedBox(
//         height: MediaQuery.of(context).size.height * 0.5,
//         child: Scaffold(
//           body: SingleChildScrollView(
//             child: Column(
//               mainAxisSize: MainAxisSize.min,
//               mainAxisAlignment: MainAxisAlignment.center,
//               children: [
//                 GestureDetector(
//                   onTap: () => Get.back(),
//                   behavior: HitTestBehavior.opaque,
//                   child: Container(
//                     alignment: Alignment.center,
//                     height: 20.w,
//                     child:
//                     Icon(Icons.keyboard_arrow_up, color: FColor.primeColor),
//                   ),
//                 ),
//                 Container(
//                   alignment: Alignment.centerLeft,
//                   height: 36,
//                   margin: EdgeInsets.only(bottom: 47.w, left: 31.w),
//                   child: Text('Detach Device'.tr, style: FStyle.getBTS(20.sp)),
//                 ),
//                 Text('Enter the confirmation Code'.tr,
//                     style: FStyle.getBTS(14.sp, color: FColor.textClick)),
//                 SizedBox(height: 6.w),
//                 BorderWidget(
//                   child: TextFormField(
//                     textAlign: TextAlign.center,
//                     decoration: InputDecoration(
//                         border: InputBorder.none,
//                         focusedBorder: InputBorder.none,
//                         enabledBorder: InputBorder.none,
//                         hintStyle:
//                         FStyle.getHTS(16.sp,),
//                         hintText: 'Confirmation code'.tr,
//                         contentPadding: EdgeInsets.all(0),
//                         isCollapsed: true),
//                     style: FStyle.getBTS(14.sp),
//                     onChanged: (v) {
//                       code = v;
//                     },
//                   ),
//                 ),
//                 SizedBox(height: 10.w),
//                 Text(
//                     '${'We’ve send a confirmation code to'.tr}\n${UserData().userInfo.email ?? ''}',
//                     style: FStyle.getHTS(12.sp),
//                     textAlign: TextAlign.center),
//                 SizedBox(height: 100.w),
//                 ButtonWidget(
//                   title: 'Next'.tr,
//                   onTap: () async {
//                     if (FUtil.isNotEmptyString(code)) {
//                       FocusScope.of(context).requestFocus(FocusNode());
//                       FLoading.show();
//                       try {
//                         await FComposer.compose(
//                             FService.deleteCollar(widget.collarInfo.cid, code),
//                             FRequestCallback(onSuccess: (data) async {
//                               await UserData()
//                                   .updateCollars(deleteC: widget.collarInfo);
//                               Get.back();
//                               if (widget.type == ChangeCollarType.edit) {
//                                 FRoute.push(FRoute.pair,
//                                     arguments: {
//                                       'form': FRoute.pairWifi,
//                                       'petId': widget.collarInfo.petId
//                                     },
//                                     result: (v) {});
//                               }
//                             }, parse: (data) {
//                               return data;
//                             }));
//                         FLoading.dismiss();
//                       } catch (e) {
//                         FLoading.dismiss();
//                       }
//                     }
//                   },
//                 ),
//               ],
//             ),
//           ),
//         ));
//     return AnimatedPadding(
//         padding: MediaQuery.of(context).viewInsets,
//         duration: const Duration(milliseconds: 100),
//         child: SizedBox(
//             height: MediaQuery.of(context).size.height * 0.45,
//             child: Scaffold(
//               body: Column(
//                 mainAxisSize: MainAxisSize.min,
//                 mainAxisAlignment: MainAxisAlignment.center,
//                 children: [
//                   GestureDetector(
//                     onTap: () => Get.back(),
//                     behavior: HitTestBehavior.opaque,
//                     child: Container(
//                       alignment: Alignment.center,
//                       height: 20.w,
//                       child: Icon(Icons.keyboard_arrow_up,
//                           color: FColor.primeColor),
//                     ),
//                   ),
//                   Container(
//                     alignment: Alignment.centerLeft,
//                     height: 36,
//                     margin: EdgeInsets.only(bottom: 47.w, left: 31.w),
//                     child:
//                     Text('Detach Device'.tr, style: FStyle.getBTS(20.sp)),
//                   ),
//                   Text('Enter the confirmation Code'.tr,
//                       style: FStyle.getBTS(14.sp, color: FColor.textClick)),
//                   SizedBox(height: 6.w),
//                   BorderWidget(
//                     child: TextFormField(
//                       textAlign: TextAlign.center,
//                       decoration: InputDecoration(
//                           border: InputBorder.none,
//                           focusedBorder: InputBorder.none,
//                           enabledBorder: InputBorder.none,
//                           hintStyle: FStyle.getHTS(16.sp,),
//                           hintText: 'Confirmation code'.tr,
//                           contentPadding: EdgeInsets.all(0),
//                           isCollapsed: true),
//                       style: FStyle.getBTS(14.sp),
//                       onChanged: (v) {
//                         code = v;
//                       },
//                     ),
//                   ),
//                   SizedBox(height: 10.w),
//                   Text(
//                       '${'We’ve send a confirmation code to'.tr}\n${UserData().userInfo.email ?? ''}',
//                       style: FStyle.getHTS(12.sp),
//                       textAlign: TextAlign.center),
//                   SizedBox(height: 100.w),
//                   ButtonWidget(
//                     title: 'Next'.tr,
//                     onTap: () async {
//                       if (FUtil.isNotEmptyString(code)) {
//                         FocusScope.of(context).requestFocus(FocusNode());
//                         FLoading.show();
//                         try {
//                           await FComposer.compose(
//                               FService.deleteCollar(
//                                   widget.collarInfo.cid, code),
//                               FRequestCallback(onSuccess: (data) async {
//                                 await UserData()
//                                     .updateCollars(deleteC: widget.collarInfo);
//                                 Get.back();
//                                 if (widget.type == ChangeCollarType.edit) {
//                                   FRoute.push(FRoute.pair,
//                                       arguments: {
//                                         'form': FRoute.pairWifi,
//                                         'petId': widget.collarInfo.petId
//                                       },
//                                       result: (v) {});
//                                 }
//                               }, parse: (data) {
//                                 return data;
//                               }));
//                           FLoading.dismiss();
//                         } catch (e) {
//                           FLoading.dismiss();
//                         }
//                       }
//                     },
//                   ),
//                 ],
//               ),
//             )));
//   }
// }
