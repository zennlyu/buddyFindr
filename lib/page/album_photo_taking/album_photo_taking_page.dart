import 'package:flutter/cupertino.dart';

import 'package:flutter/material.dart';
import 'package:followcat/base_widget/f_image.dart';
import 'package:followcat/base_widget/pulse_loading.dart';
import 'package:followcat/common/f_color.dart';
import 'package:followcat/page/album/album_logic.dart';
import 'package:followcat/util/event_bus_action.dart';
import 'package:followcat/util/f_route.dart';
import 'package:followcat/compat/getx_shim.dart';
import 'package:followcat/core/event_bus.dart';
import 'album_photo_taking_logic.dart';
import 'take_photo_button.dart';
import 'package:flutter/services.dart';
import 'dart:async';

import 'package:followcat/model/pic_info.dart';

import 'package:photo_view/photo_view.dart';

import '../../util/f_util.dart';

//图库
class AlbumPhotoTakingPage extends StatefulWidget {
  const AlbumPhotoTakingPage({Key? key}) : super(key: key);

  @override
  State<AlbumPhotoTakingPage> createState() => _AlbumPhotoTakingPageState();
}

class _AlbumPhotoTakingPageState extends State<AlbumPhotoTakingPage>
    with SingleTickerProviderStateMixin {
  final logic = Get.put(AlbumPhotoTakingLogic());
  var picInfo = PicInfo().obs; //抓拍图片
  late Timer pngTimer;
  int pngTimerNum = 0;
  var flash1 = 2;
  var flash_color;
  var timeout = const Duration(seconds: 4);
  final albumLogic = Get.put(AlbumLogic());

  late AnimationController _controller;
  Tween<double> _tween = Tween(begin: 1, end: 0.7);

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 1000),
      vsync: this,
    );
  }

  @override
  void dispose() {
    logic.controller.dispose();
    _controller.dispose();
    super.dispose();
  }

  Widget _cameraButton() {
    return GestureDetector(
      onTap: () {},
      child: Container(
        height: 150,
        color: FColor.black,
        alignment: Alignment.center,
        padding: const EdgeInsets.symmetric(horizontal: 15),
        child: Column(
          children: <Widget>[
            Text("Click the button",
                style: FStyle.getHTS(18, color: FColor.white)),
            const SizedBox(
              height: 20,
            ),
            Stack(
              children: [
                Center(
                  child: ScaleTransition(
                    scale: _tween.animate(CurvedAnimation(
                      parent: _controller,
                      curve: Curves.easeOut,
                      reverseCurve: Curves.easeIn,
                    )),
                    child: logic.onPhotoTap == true
                        ? Container(
                            width: MediaQuery.of(context).size.width / 2,
                            height: MediaQuery.of(context).size.height / 9,
                            child: const BallCirclePulseLoading(
                              ballStyle: BallStyle(
                                size: 10,
                                color: FColor.white,
                                ballType: BallType.solid,
                              ),
                            ),
                          )
                        : CameraButton(
                            key: const ValueKey('cameraButton'),
                            // captureMode: captureMode.value,
                            // isRecording: isRecording,
                            onTap: () {
                              // logic.snapshot(flash: 0);
                              logic.onPhotoTap = !logic.onPhotoTap;
                              Get.appUpdate();
                              logic.snapshot(flash: flash1);
                              Timer(const Duration(seconds: 10), () {
                                eventBus.fire(UpdateAlbumPics());
                              });
                              logic.anotherTimer = false;
                              Timer(timeout, () {
                                //callback function
                                logic.anotherTimer = true;
                                // anotherTimer = !anotherTimer;
                              });
                            },
                          ),
                    // FSvgImage("assets/icons/apple_shoot.svg", width: 70,)
                  ),
                ),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    GestureDetector(
                        onTap: () {
                          FRoute.push(FRoute.album);
                        },
                        child: const FSvgImage(
                          "assets/icons/album_simplify.svg",
                          width: 80,
                          height: 80,
                        )),
                    const SizedBox(
                      width: 100,
                    ),
                    GestureDetector(
                        onTap: () {
                          // _showPhotoingToast();
                          flash1 = 0;
                          Get.appUpdate();
                          // logic.snapshot(flash: 0);
                        },
                        child: FSvgImage(
                          "assets/icons/flash1_off.svg",
                          width: 20,
                          height: 20,
                          color:
                              flash1 == 0 ? Colors.orangeAccent : FColor.white,
                        )),
                    GestureDetector(
                      onTap: () {
                        // _showPhotoingToast();
                        flash1 = 1;
                        Get.appUpdate();
                        // logic.snapshot(flash: 0);
                      },
                      child: FSvgImage(
                        "assets/icons/flash1_on.svg",
                        width: 20,
                        height: 20,
                        color: flash1 == 1 ? Colors.orangeAccent : FColor.white,
                      ),
                    ),
                    GestureDetector(
                      onTap: () {
                        // _showPhotoingToast();
                        flash1 = 2;
                        Get.appUpdate();
                        // logic.snapshot(flash: 0);
                      },
                      child: FSvgImage(
                        "assets/icons/flash_auto.svg",
                        width: 20,
                        height: 20,
                        color: flash1 == 2 ? Colors.orangeAccent : FColor.white,
                      ),
                    ),
                  ],
                )
              ],
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return GetBuilder<AlbumPhotoTakingLogic>(
        init: AlbumPhotoTakingLogic(),
        builder: (ctrl) => Scaffold(
              backgroundColor: FColor.black,
              appBar: AppBar(
                title: Text(
                  'Album',
                  style: FStyle.getBTS(18, color: FColor.white),
                ),
                centerTitle: true,
                backgroundColor: FColor.black,
              ),
              // FAppBar(
              //   title: "Camera",
              //   backgroundColor: FColor.white,
              // ),
              body: Column(
                children: [
                  logic.anotherTimer == true
                      ? Expanded(
                          child: FUtil.lengthOfList(albumLogic.picList) > 1
                              ? PhotoView(
                                  // backgroundDecoration: BoxDecoration(color: FColor.white),
                                  imageProvider: NetworkImage(
                                      FUtil.getUrl(ctrl.picInfo.value.path!)),
                                  // imageProvider: NetworkImage(FUtil.getUrl(ctrl.picList[ctrl.picList.length-1].path)),
                                  enableRotation: false,
                                  maxScale:
                                      PhotoViewComputedScale.covered * 0.8,
                                  minScale:
                                      PhotoViewComputedScale.contained * 0.8,
                                  controller: albumLogic.controller,
                                )
                              : Container())
                      : Expanded(
                          child: Container(
                              margin: logic.anotherTimer == true
                                  ? const EdgeInsets.only(
                                      top: 0, left: 24, right: 24)
                                  : const EdgeInsets.only(
                                      top: 200, left: 24, right: 24),
                              child: ctrl.picList.length == 0
                                  ? Text(
                                      logic.onPhotoTap == false
                                          ? "Start to take your first shot on Followcat"
                                          : "Photoing...",
                                      style: FStyle.getBTS(42,
                                          color: FColor.white),
                                      textAlign: TextAlign.center,
                                    )
                                  : PhotoView(
                                      // backgroundDecoration: BoxDecoration(color: FColor.white),
                                      imageProvider: NetworkImage(FUtil.getUrl(
                                          ctrl.picList.reversed
                                                  .toList()[0]
                                                  .path ??
                                              '')),
                                      // imageProvider: NetworkImage(FUtil.getUrl(ctrl.picList[ctrl.picList.length-1].path)),
                                      enableRotation: false,
                                      maxScale:
                                          PhotoViewComputedScale.covered * 0.8,
                                      minScale:
                                          PhotoViewComputedScale.contained *
                                              0.8,
                                      controller: albumLogic.controller,
                                    )),
                        ),
                  _cameraButton(),
                ],
              ),
            ));
  }
}
