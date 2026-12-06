import 'package:followcat/base_widget/f_image.dart';
import 'package:followcat/common/f_color.dart';
import 'package:followcat/util/media_saver.dart';
import 'package:followcat/util/f_route.dart';
import 'package:followcat/util/f_util.dart';

import 'package:flutter/material.dart';
import 'package:followcat/compat/getx_shim.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:photo_view/photo_view.dart';
import 'album_logic.dart';
import 'package:followcat/core/app_log.dart';

class AlbumPage extends StatefulWidget {
  const AlbumPage({Key? key}) : super(key: key);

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
              backgroundColor: FColor.black,
              appBar: AppBar(
                title: Text(
                  'Album',
                  style: FStyle.getBTS(18, color: FColor.white),
                ),
                centerTitle: true,
                backgroundColor: FColor.black,
                actions: [
                  IconButton(
                    onPressed: () {
                      FRoute.push(FRoute.albumPhotoTaking);
                    },
                    icon: const FSvgImage('assets/icons/camera_shoot.svg',
                        color: FColor.white),
                  ),
                  const SizedBox(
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
                                  const BoxDecoration(color: FColor.black),
                              imageProvider: NetworkImage(FUtil.getUrl(
                                  ctrl.picList.reversed.toList()[index].path ??
                                      '')),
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
                                            margin:
                                                const EdgeInsets.only(right: 1),
                                            child: FImage(
                                              '',
                                              url: FUtil.getUrl(ctrl
                                                      .picList.reversed
                                                      .toList()[index]
                                                      .path ??
                                                  ''),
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
                            icon: const FSvgImage(
                              'assets/icons/download.svg',
                              color: FColor.white,
                            ),
                            onPressed: () async {
                              AppLog.d('sss');
                              await MediaSaver.saveImageToGallery(FUtil.getUrl(
                                  ctrl.picList.reversed
                                          .toList()[ctrl.index.value]
                                          .path ??
                                      ''));
                            },
                          )),
                          Expanded(
                              child: IconButton(
                            icon: const FSvgImage(
                              'assets/icons/sync.svg',
                              color: FColor.white,
                            ),
                            onPressed: () {
                              ctrl.controller.rotation =
                                  ctrl.controller.rotation + 1.57;
                            },
                          )),
                          Expanded(
                              child: IconButton(
                            icon: const Icon(
                              Icons.delete,
                              color: FColor.white,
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
