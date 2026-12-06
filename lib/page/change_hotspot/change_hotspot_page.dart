import 'package:followcat/base_widget/border_widget.dart';
import 'package:followcat/base_widget/button_widget.dart';
import 'package:followcat/base_widget/f_appbar.dart';
import 'package:followcat/common/f_color.dart';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:followcat/compat/getx_shim.dart';

import '../../base_widget/f_image.dart';
import 'change_hotspot_logic.dart';

class ChangeHotspotPage extends StatefulWidget {
  const ChangeHotspotPage({super.key});

  @override
  State<ChangeHotspotPage> createState() => _ChangeHotspotPage();
}

class _ChangeHotspotPage extends State<ChangeHotspotPage> {
  final logic = Get.put(ChangeHotspotLogic());

  @override
  Widget build(BuildContext context) {
    return GetBuilder<ChangeHotspotLogic>(
        init: ChangeHotspotLogic(),
        builder: (ctrl) => Scaffold(
              appBar: FAppBar(title: 'Change Hotspot'.tr),
              bottomNavigationBar: SafeArea(
                child: Padding(
                    padding: const EdgeInsets.only(bottom: 50),
                    child: ButtonWidget(
                      color: FColor.colorBlue6C8AF4,
                      radius: 70,
                      height: 50.w,
                      margin: EdgeInsets.symmetric(horizontal: 26.w),
                      title: 'Ok'.tr,
                      onTap: ctrl.okHotspot,
                    )),
              ),
              body: SingleChildScrollView(
                child: Column(
                  children: [
                    SizedBox(height: 50.w),
                    BorderWidget(
                      margin: EdgeInsets.only(
                          left: 36.w, right: 36.w, bottom: 18.w),
                      decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(20),
                          color: FColor.borderBg),
                      child: TextFormField(
                        textAlign: TextAlign.center,
                        initialValue: ctrl.hotspot.value,
                        decoration: InputDecoration(
                            border: InputBorder.none,
                            focusedBorder: InputBorder.none,
                            enabledBorder: InputBorder.none,
                            contentPadding: const EdgeInsets.only(left: 10),
                            isCollapsed: true,
                            hintText: 'First Hotspot'.tr,
                            hintStyle: FStyle.getHTS(
                              14.sp,
                            )),
                        style: FStyle.getBTS(14.sp),
                        onChanged: (v) => logic.inputHotspot(v, 1),
                      ),
                    ),
                    Obx(() => BorderWidget(
                          margin: EdgeInsets.only(
                              left: 36.w, right: 36.w, bottom: 10.w),
                          decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(20),
                              color: FColor.borderBg),
                          child: TextFormField(
                            textAlign: TextAlign.center,
                            initialValue: ctrl.pswdHotspot1.value,
                            obscureText: ctrl.eyesHotspot1.value,
                            decoration: InputDecoration(
                                border: InputBorder.none,
                                focusedBorder: InputBorder.none,
                                enabledBorder: InputBorder.none,
                                contentPadding: const EdgeInsets.only(left: 10),
                                hintText: 'Password'.tr,
                                hintStyle: FStyle.getHTS(
                                  14.sp,
                                ),
                                prefixIcon: const Padding(
                                    padding:
                                        EdgeInsets.symmetric(horizontal: 10)),
                                suffixIcon: GestureDetector(
                                  onTap: () {
                                    ctrl.clickHotspotEye(1);
                                  },
                                  child: Padding(
                                      padding: const EdgeInsets.symmetric(
                                          horizontal: 10),
                                      child: SizedBox(
                                        width: 20,
                                        height: 20,
                                        child: FSvgImage(
                                          'assets/icons_v2.1/pwd_eyes.svg',
                                          color: ctrl.eyesHotspot1.value
                                              ? FColor.color9
                                              : FColor.textClick,
                                        ),
                                      )),
                                )),
                            style: FStyle.getBTS(14.sp),
                            onChanged: (v) => logic.inputHotspotPassword(v, 1),
                          ),
                        )),
                    // Container(height: 1,width: MediaQuery.of(context).size.width,color: Colors.grey,margin: EdgeInsets.only(bottom: 10.w)),
                    const SizedBox(
                      height: 20,
                    ),

                    const SizedBox(
                      height: 20,
                    ),
                    BorderWidget(
                      margin: EdgeInsets.only(
                          left: 36.w, right: 36.w, bottom: 18.w),
                      decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(20),
                          color: FColor.borderBg),
                      child: TextFormField(
                        textAlign: TextAlign.center,
                        initialValue: ctrl.hotspot2.value,
                        decoration: InputDecoration(
                            border: InputBorder.none,
                            focusedBorder: InputBorder.none,
                            enabledBorder: InputBorder.none,
                            contentPadding: const EdgeInsets.only(left: 10),
                            isCollapsed: true,
                            hintText: 'Second Hotspot'.tr,
                            hintStyle: FStyle.getHTS(
                              14.sp,
                            )),
                        style: FStyle.getBTS(14.sp),
                        onChanged: (v) => logic.inputHotspot(v, 2),
                      ),
                    ),
                    Obx(() => BorderWidget(
                          margin: EdgeInsets.only(
                              left: 36.w, right: 36.w, bottom: 10.w),
                          decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(20),
                              color: FColor.borderBg),
                          child: TextFormField(
                            textAlign: TextAlign.center,
                            initialValue: ctrl.pswdHotspot2.value,
                            obscureText: ctrl.eyesHotspot2.value,
                            decoration: InputDecoration(
                                border: InputBorder.none,
                                focusedBorder: InputBorder.none,
                                enabledBorder: InputBorder.none,
                                contentPadding: const EdgeInsets.only(left: 10),
                                hintText: 'Password'.tr,
                                hintStyle: FStyle.getHTS(
                                  14.sp,
                                ),
                                prefixIcon: const Padding(
                                    padding:
                                        EdgeInsets.symmetric(horizontal: 10)),
                                suffixIcon: GestureDetector(
                                  onTap: () {
                                    ctrl.clickHotspotEye(2);
                                  },
                                  child: Padding(
                                      padding: const EdgeInsets.symmetric(
                                          horizontal: 10),
                                      child: SizedBox(
                                        width: 20,
                                        height: 20,
                                        child: FSvgImage(
                                          'assets/icons_v2.1/pwd_eyes.svg',
                                          color: ctrl.eyesHotspot2.value
                                              ? FColor.color9
                                              : FColor.textClick,
                                        ),
                                      )),
                                )),
                            style: FStyle.getBTS(14.sp),
                            onChanged: (v) => logic.inputHotspotPassword(v, 2),
                          ),
                        )),
                    const SizedBox(
                      height: 20,
                    ),

                    const SizedBox(
                      height: 20,
                    ),
                    BorderWidget(
                      margin: EdgeInsets.only(
                          left: 36.w, right: 36.w, bottom: 18.w),
                      decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(20),
                          color: FColor.borderBg),
                      child: TextFormField(
                        textAlign: TextAlign.center,
                        initialValue: ctrl.hotspot3.value,
                        decoration: InputDecoration(
                            border: InputBorder.none,
                            focusedBorder: InputBorder.none,
                            enabledBorder: InputBorder.none,
                            contentPadding: const EdgeInsets.only(left: 10),
                            isCollapsed: true,
                            hintText: 'Third Hotspot'.tr,
                            hintStyle: FStyle.getHTS(
                              14.sp,
                            )),
                        style: FStyle.getBTS(14.sp),
                        onChanged: (v) => logic.inputHotspot(v, 3),
                      ),
                    ),
                    Obx(() => BorderWidget(
                          margin: EdgeInsets.only(
                              left: 36.w, right: 36.w, bottom: 10.w),
                          decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(20),
                              color: FColor.borderBg),
                          child: TextFormField(
                            textAlign: TextAlign.center,
                            initialValue: ctrl.pswdHotspot3.value,
                            obscureText: ctrl.eyesHotspot3.value,
                            decoration: InputDecoration(
                                border: InputBorder.none,
                                focusedBorder: InputBorder.none,
                                enabledBorder: InputBorder.none,
                                contentPadding: const EdgeInsets.only(left: 10),
                                hintText: 'Password'.tr,
                                hintStyle: FStyle.getHTS(
                                  14.sp,
                                ),
                                prefixIcon: const Padding(
                                    padding:
                                        EdgeInsets.symmetric(horizontal: 10)),
                                suffixIcon: GestureDetector(
                                  onTap: () {
                                    ctrl.clickHotspotEye(3);
                                  },
                                  child: Padding(
                                      padding: const EdgeInsets.symmetric(
                                          horizontal: 10),
                                      child: SizedBox(
                                        width: 20,
                                        height: 20,
                                        child: FSvgImage(
                                          'assets/icons_v2.1/pwd_eyes.svg',
                                          color: ctrl.eyesHotspot3.value
                                              ? FColor.color9
                                              : FColor.textClick,
                                        ),
                                      )),
                                )),
                            style: FStyle.getBTS(14.sp),
                            onChanged: (v) => logic.inputHotspotPassword(v, 3),
                          ),
                        )),
                  ],
                ),
              ),
            ));
  }
}
