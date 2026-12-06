import 'package:followcat/base_widget/f_image.dart';
import 'package:followcat/common/f_color.dart';
import 'package:followcat/util/media_saver.dart';
import 'package:followcat/util/f_route.dart';
import 'package:followcat/util/f_util.dart';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:photo_view/photo_view.dart';
import 'album_logic.dart';
import 'package:followcat/core/app_log.dart';

class AlbumPage extends StatefulWidget {
  const AlbumPage({super.key});

  @override
  State<AlbumPage> createState() => _AlbumPageState();
}

class _AlbumPageState extends State<AlbumPage> {
  final AlbumLogic logic = AlbumLogic();

  @override
  void initState() {
    super.initState();
    logic.start();
  }

  @override
  void dispose() {
    logic.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
        animation: logic,
        builder: (context, _) => Scaffold(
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
                      context.push(FRoute.albumPhotoTaking);
                    },
                    icon: const FSvgImage('assets/icons/camera_shoot.svg',
                        color: FColor.white),
                  ),
                  const SizedBox(
                    width: 10,
                  )
                ],
              ),
              body: AnimatedBuilder(
                  animation: logic,
                  builder: (context, _) => Column(
                        children: [
                          Expanded(
                              child: PageView(
                            controller: logic.pageController,
                            // physics: NeverScrollableScrollPhysics(),
                            children: [
                              ...List.generate(
                                FUtil.lengthOfList(logic.picList.value),
                                (index) => PhotoView(
                                  backgroundDecoration:
                                      const BoxDecoration(color: FColor.black),
                                  imageProvider: NetworkImage(FUtil.getUrl(logic
                                          .picList.value.reversed
                                          .toList()[index]
                                          .path ??
                                      '')),
                                  enableRotation: false,
                                  maxScale:
                                      PhotoViewComputedScale.covered * 0.8,
                                  minScale:
                                      PhotoViewComputedScale.contained * 0.8,
                                  controller: logic.controller,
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
                                      FUtil.lengthOfList(logic.picList.value),
                                      (index) => GestureDetector(
                                            behavior: HitTestBehavior.opaque,
                                            onTap: () => logic.select(index),
                                            child: Container(
                                                margin: const EdgeInsets.only(
                                                    right: 1),
                                                child: FImage(
                                                  '',
                                                  url: FUtil.getUrl(logic
                                                          .picList
                                                          .value
                                                          .reversed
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
                                  await MediaSaver.saveImageToGallery(
                                      FUtil.getUrl(logic.picList.value.reversed
                                              .toList()[logic.index.value]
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
                                  logic.controller.rotation =
                                      logic.controller.rotation + 1.57;
                                },
                              )),
                              Expanded(
                                  child: IconButton(
                                icon: const Icon(
                                  Icons.delete,
                                  color: FColor.white,
                                ),
                                onPressed: () {
                                  logic.delete(logic.index.value);
                                  // logic.select(logic.index.value + 1);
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
