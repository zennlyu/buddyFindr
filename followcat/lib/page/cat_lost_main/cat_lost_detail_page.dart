import 'package:card_swiper/card_swiper.dart';
import 'package:followcat/base_widget/f_appbar.dart';
import 'package:followcat/common/f_color.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:followcat/util/f_route.dart';
import 'package:followcat/util/f_util.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import '../../base_widget/button_widget.dart';
import '../../base_widget/f_image.dart';
import '../../base_widget/popup_window.dart';
import '../../util/date_time_util.dart';
import 'cat_lost_detail_logic.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:followcat/core/app_log.dart';
import 'package:followcat/data/location_service.dart';
import 'package:followcat/data/pet_store.dart';

class CatLostDetailPage extends StatefulWidget {
  const CatLostDetailPage({super.key});

  @override
  State<CatLostDetailPage> createState() => _CatLostDetailPageState();
}

class _CatLostDetailPageState extends State<CatLostDetailPage> {
  final CatLostDetailLogic logic = CatLostDetailLogic();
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
        builder: (context, _) => AnimatedBuilder(
            animation: logic,
            builder: (context, _) => Scaffold(
                appBar: FAppBar(
                  title: logic.lostPetInfo.value.title ?? "",
                  actions: [
                    Visibility(
                        visible: PetStore()
                                .petInfoList
                                .where((element) =>
                                    element.petId ==
                                    logic.lostPetInfo.value.petId)
                                .toList()
                                .length ==
                            1,
                        child: SizedBox(
                          width: 50,
                          height: 50,
                          child: IconButton(
                            icon: Image.asset(
                              "assets/icons_v2.1/cat_info_edit.png",
                              width: 24,
                              fit: BoxFit.fitWidth,
                            ),
                            color: FColor.white,
                            onPressed: () {
                              FRoute.push(FRoute.catLostPublish,
                                  arguments: {"lost": logic.lostPetInfo.value});
                            },
                          ),
                        ))
                  ],
                ),
                body: Column(
                  children: [
                    Expanded(
                        child: MediaQuery.removePadding(
                            removeTop: true,
                            context: context,
                            child: ListView(
                              children: [
                                (logic.lostPetInfo.value.photos).isEmpty
                                    ? const SizedBox()
                                    : buildSwiperItem(
                                        logic.lostPetInfo.value.photos),
                                const SizedBox(
                                  height: 5,
                                ),
                                _lostContentItem(logic),
                              ],
                            )))
                  ],
                ))));
  }

  Widget _lostContentItem(logic) {
    return Container(
      margin: const EdgeInsets.fromLTRB(20, 10, 20, 35),
      padding: const EdgeInsets.only(left: 15, right: 15, top: 15, bottom: 30),
      decoration: BoxDecoration(
          color: FColor.white,
          borderRadius: BorderRadius.circular(20),
          boxShadow: <BoxShadow>[
            BoxShadow(
                blurRadius: 10,
                offset: Offset.zero,
                color: FColor.black.withValues(alpha: 0.2))
          ]),
      child: Column(
        children: [
          _topItem(logic),
          const SizedBox(
            height: 20,
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              GestureDetector(
                onTap: () {
                  PopupWindow.show(
                      context,
                      _emailItem(logic.lostPetInfo.value.owner ?? "",
                          logic.lostPetInfo.value.email));
                },
                child: Container(
                  decoration: BoxDecoration(
                      color: FColor.colorBlueE9EEFF,
                      borderRadius: BorderRadius.circular(30)),
                  width: 150.w,
                  height: 30,
                  child: const FSvgImage(
                    'assets/icons_v2.1/mail.svg',
                    width: 13,
                    height: 13,
                  ),
                ),
              ),
              GestureDetector(
                onTap: () {
                  PopupWindow.show(
                      context,
                      _callItem(logic.lostPetInfo.value.owner ?? "",
                          "+${logic.lostPetInfo.value.zone} ${logic.lostPetInfo.value.phone}"));
                },
                child: Container(
                  decoration: BoxDecoration(
                      color: FColor.colorBlue6C8AF4,
                      borderRadius: BorderRadius.circular(30)),
                  width: 150.w,
                  height: 30,
                  child: const FSvgImage(
                    'assets/icons_v2.1/phone.svg',
                    width: 13,
                    height: 13,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(
            height: 15,
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                " ${logic.lostPetInfo.value.title ?? ""}",
                style: FStyle.getBTS(18,
                    color: FColor.black, fontWeight: FontWeight.bold),
              ),
              // GestureDetector(
              //   child: Image.asset('assets/icons_v2.1/articleEdit.png',),
              //   onTap: () {},)
              const SizedBox()
            ],
          ),
          Container(
            width: double.infinity,
            margin: const EdgeInsets.only(top: 10, bottom: 10),
            padding: const EdgeInsets.only(left: 5, right: 5),
            child: Text(
              "${logic.lostPetInfo.value.info ?? ""}",
              style: FStyle.getHTS(14, color: FColor.colorBlack4D4D4D),
            ),
          ),
          SizedBox(
              // color: FColor.colorBlue5864CE,
              height: 180,
              child: Stack(
                children: [
                  GoogleMap(
                    myLocationEnabled: true,
                    zoomControlsEnabled: false,
                    // hide location button
                    myLocationButtonEnabled: false,
                    mapType: MapType.normal,
                    style: FStyle.mapStyle,
                    //  camera position
                    initialCameraPosition: logic.cameraPosition,
                    onMapCreated: (GoogleMapController controller) {
                      logic.gMapCtrl.complete(controller);
                      // _controller.complete(controller);
                    },
                  ),
                  Align(
                    child: FImage(
                      "",
                      url: logic.lostPetInfo.value.avt,
                      width: 40,
                      height: 40,
                      radius: 40,
                    ),
                  ),
                  Positioned(
                    bottom: 40,
                    right: 10,
                    left: 10,
                    child: Text(
                      logic.place.value,
                      textAlign: TextAlign.center,
                      style: FStyle.getBTS(12, color: FColor.colorGray808080),
                    ),
                  )
                ],
              ))
        ],
      ),
    );
  }

  Widget _topItem(logic) {
    return Stack(
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Stack(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(200),
                  child: Container(
                      width: 80,
                      height: 80,
                      // margin: EdgeInsets.only(top: 39.w, bottom: 20),
                      color: FColor.borderBg,
                      alignment: Alignment.center,
                      child: logic.lostPetInfo.value.avt == null
                          ? const SizedBox(
                              width: 100,
                              height: 100,
                            )
                          : FImage(
                              "",
                              url: logic.lostPetInfo.value.avt ?? "",
                              width: 80,
                              height: 80,
                              fit: BoxFit.fill,
                            )),
                ),
              ],
            ),
            const SizedBox(
              width: 10,
            ),
            Container(
              constraints: BoxConstraints(
                maxWidth: 210.w,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    logic.lostPetInfo.value.name ?? "",
                    style: FStyle.getHTS(18,
                        color: FColor.black, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(
                    height: 5,
                  ),
                  Row(
                    children: [
                      const FSvgImage(
                        'assets/icons_v2.1/colcok.svg',
                        width: 13,
                        height: 12,
                      ),
                      Text(" Lost at ", style: FStyle.getHTS(12)),
                      Text(
                          DateTimeUtil.timeShowEnStr(
                              DateTime.fromMicrosecondsSinceEpoch(
                                  logic.lostPetInfoLostTs.value)),
                          style: FStyle.getHTS(12)),
                    ],
                  ),
                  const SizedBox(
                    height: 5,
                  ),
                  Row(
                    children: [
                      const FSvgImage(
                        'assets/icons_v2.1/location_d.svg',
                        width: 13,
                        height: 12,
                      ),
                      Container(
                          constraints: const BoxConstraints(
                            maxWidth: 100,
                          ),
                          child: Text(
                              "${getDistance(double.parse(logic.lostPetInfo.value.la ?? "0.0"), double.parse(logic.lostPetInfo.value.lo ?? "0.0"))} away",
                              overflow: TextOverflow.ellipsis,
                              maxLines: 1,
                              style: FStyle.getHTS(12))),
                    ],
                  ),
                  const SizedBox(
                    height: 5,
                  ),
                  Text(
                    "\$ ${FUtil.rewardShow(logic.lostPetInfo.value.reward)}",
                    style: FStyle.getHTS(18,
                        color: FColor.colorYellowFFB40C,
                        fontWeight: FontWeight.bold),
                  ),
                ],
              ),
            ),
            const Expanded(child: SizedBox()),
          ],
        ),
        // Positioned(
        //   child: GestureDetector(
        //     child: Container(
        //       alignment: Alignment.topRight,
        //       child: FSvgImage(
        //         'assets/icons_v2.1/share.svg',
        //         color: FColor.colorGray808080,
        //         width: 25,
        //         height: 25,
        //       ),
        //     ),
        //   ),
        // )
      ],
    );
  }

  String getDistance(num la, num lo) {
    return FUtil.getDistanceUnit(
        la, lo, LocationService().latitude, LocationService().longitude);
  }

  // 分页指示器
  buildSwiperPagination() {
    return const SwiperPagination(
      //指示器显示的位置
      alignment: Alignment.bottomCenter, // 位置 Alignment.bottomCenter 底部中间
      // 距离调整
      margin: EdgeInsets.fromLTRB(0, 0, 0, 5),
      // 指示器构建
      builder: DotSwiperPaginationBuilder(
          // 点之间的间隔
          space: 4,
          // 没选中时的大小
          size: 10,
          // 选中时的大小
          activeSize: 10,
          // 没选中时的颜色
          color: FColor.colorGrayB2B2B2,
          //选中时的颜色
          activeColor: FColor.colorBlue6C8AF4),
    );
  }

  //banner 图
  Widget buildSwiperItem(List photos) {
    return SizedBox(
      height: MediaQuery.of(context).size.width,
      child: Swiper(
        // 横向
        scrollDirection: Axis.horizontal,
        // 布局构建
        itemBuilder: (BuildContext context, int index) {
          return FImage(
            "",
            url: photos[index],
            width: MediaQuery.of(context).size.width,
            fit: BoxFit.fitWidth,
            // color: Colors.red,
          );
        },
        //条目个数
        itemCount: photos.length,
        // 自动翻页
        autoplay: true,
        // 分页指示
        pagination: buildSwiperPagination(),
        //点击事件
        onTap: (index) {
          AppLog.d('tap $index');
        },
        // 相邻子条目视窗比例
        viewportFraction: 1,
        // 布局方式
        //layout: SwiperLayout.STACK,
        // 用户进行操作时停止自动翻页
        autoplayDisableOnInteraction: true,
        // 无线轮播
        loop: true,
        //当前条目的缩放比例
        scale: 1,
      ),
    );
  }

  Widget _emailItem(name, email) {
    return Container(
        margin: const EdgeInsets.only(left: 20, right: 20, top: 20, bottom: 20),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Text("Email $name?", style: FStyle.getBTS(18)),
            Text("$email",
                textAlign: TextAlign.center,
                style: FStyle.getBTS(14, color: FColor.colorBlue6C8AF4)),
            SizedBox(
              width: 100,
              child: ButtonWidget(
                  onTap: () {
                    Navigator.of(context).pop();
                    _makeEmailSend(email);
                  },
                  radius: 30,
                  margin: EdgeInsets.zero,
                  color: FColor.colorBlue6C8AF4,
                  child: Container(
                    alignment: Alignment.center,
                    height: 30,
                    width: 100,
                    child: Text("OK",
                        style: FStyle.getBTS(12, color: FColor.white)),
                  )),
            )
          ],
        ));
  }

  Widget _callItem(name, phone) {
    return Container(
        margin: const EdgeInsets.only(left: 20, right: 20, top: 20, bottom: 20),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Text("Call $name?", style: FStyle.getBTS(18)),
            Text("$phone",
                textAlign: TextAlign.center,
                style: FStyle.getBTS(14, color: FColor.colorBlue6C8AF4)),
            SizedBox(
              width: 100,
              child: ButtonWidget(
                  onTap: () {
                    Navigator.of(context).pop();
                    _makePhoneCall(phone);
                  },
                  radius: 30,
                  margin: EdgeInsets.zero,
                  color: FColor.colorBlue6C8AF4,
                  child: Container(
                    alignment: Alignment.center,
                    height: 30,
                    width: 100,
                    child: Text("Set",
                        style: FStyle.getBTS(12, color: FColor.white)),
                  )),
            )
          ],
        ));
  }

  Future<void> _makePhoneCall(String phoneNumber) async {
    final Uri launchUri = Uri(
      scheme: 'tel',
      path: phoneNumber,
    );
    await launchUrl(launchUri);
  }

  Future<void> _makeEmailSend(
    String email,
  ) async {
    String subject = '';
    String body = '';
    final Uri launchUri = Uri(
        scheme: 'mailto', path: email, query: 'subject=$subject&body=$body');
    await launchUrl(launchUri);
  }
}
