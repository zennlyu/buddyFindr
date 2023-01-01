import 'package:flutter/cupertino.dart';
import 'package:followcat/base_widget/f_appbar.dart';
import 'package:followcat/base_widget/f_image.dart';
import 'package:followcat/common/f_color.dart';
import 'package:followcat/network/service/f_service.dart';
import 'package:followcat/util/f_route.dart';
import 'package:followcat/util/f_util.dart';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:photo_view/photo_view.dart';
import 'package:share_plus/share_plus.dart';
import 'album_logic.dart';

class AlbumPage extends StatefulWidget {
  const AlbumPage({Key key}) : super(key: key);

  @override
  State<AlbumPage> createState() => _AlbumPageState();
}

class _AlbumPageState extends State<AlbumPage> {
  @override
  void dispose() {
    Get.delete<AlbumLogic>();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GetBuilder<AlbumLogic>(
        init: AlbumLogic(),
        builder: (ctrl) => Scaffold(
              backgroundColor: Colors.black,
              appBar: AppBar(
                title: Text(
                  'Album',
                  style: FStyle.getBTS(18, color: Colors.white),
                ),
                centerTitle: true,
                backgroundColor: Colors.black,
                actions: [
                  IconButton(
                    onPressed: () {
                      FRoute.push(FRoute.albumPhotoTaking);
                    },
                    icon: FSvgImage('assets/icons/camera_shoot.svg',
                        color: Colors.white),
                  ),
                  SizedBox(
                    width: 10,
                  )
                ],
              ),
              body: Obx(() => Column(
                    children: [
                      Expanded(
                          child: PageView(
                        controller: ctrl.pageController,
                        // physics: NeverScrollableScrollPhysics(),
                        children: [
                          ...List.generate(
                            FUtil.lengthOfList(ctrl.picList),
                            (index) => PhotoView(
                              backgroundDecoration:
                                  BoxDecoration(color: Colors.black),
                              imageProvider: NetworkImage(FUtil.getUrl(
                                  ctrl.picList.reversed.toList()[index].path)),
                              enableRotation: false,
                              maxScale: PhotoViewComputedScale.covered * 0.8,
                              minScale: PhotoViewComputedScale.contained * 0.8,
                              controller: ctrl.controller,
                            ),
                          )
                        ],
                      )),
                      Container(
                        height: 59.w,
                        margin: EdgeInsets.only(top: 32.w),
                        child: SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          child: Row(
                            children: [
                              ...List.generate(
                                  FUtil.lengthOfList(ctrl.picList),
                                  (index) => GestureDetector(
                                        behavior: HitTestBehavior.opaque,
                                        onTap: () => ctrl.select(index),
                                        child: Container(
                                            margin: EdgeInsets.only(right: 1),
                                            child: FImage(
                                              null,
                                              url: FUtil.getUrl(ctrl
                                                  .picList.reversed
                                                  .toList()[index]
                                                  .path),
                                              width: 50.w,
                                              height: 40.w,
                                            )),
                                      ))
                            ],
                          ),
                        ),
                      ),
                      Row(
                        children: [
                          Expanded(
                              child: IconButton(
                            icon: FSvgImage(
                              'assets/icons/download.svg',
                              color: Colors.white,
                            ),
                            onPressed: () async {
                              print('sss');
                              await FService.savePic(FUtil.getUrl(ctrl
                                  .picList.reversed
                                  .toList()[ctrl.index.value]
                                  .path));
                            },
                          )),
                          Expanded(
                              child: IconButton(
                            icon: FSvgImage(
                              'assets/icons/sync.svg',
                              color: Colors.white,
                            ),
                            onPressed: () {
                              ctrl.controller.rotation =
                                  ctrl.controller.rotation + 1.57;
                            },
                          )),
                          Expanded(
                              child: IconButton(
                            icon: Icon(
                              Icons.delete,
                              color: Colors.white,
                            ),
                            onPressed: () {
                              ctrl.delete(ctrl.index.value);
                              // ctrl.select(ctrl.index.value + 1);
                            },
                          )),
                        ],
                      ),
                      SizedBox(height: 30.w)
                    ],
                  )),
            ));
  }
}
