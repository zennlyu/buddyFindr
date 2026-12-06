import 'package:followcat/common/pet_labels.dart';
import 'package:card_swiper/card_swiper.dart';
import 'package:followcat/base_widget/f_appbar.dart';
import 'package:flutter/material.dart';
import 'package:followcat/common/f_color.dart';
import 'package:followcat/util/f_util.dart';

import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../base_widget/f_image.dart';
import '../../util/f_route.dart';
import 'cat_friends_detail_logic.dart';
import 'package:followcat/core/app_log.dart';

class CatFriendsDetailPage extends StatefulWidget {
  const CatFriendsDetailPage({super.key});

  @override
  State<CatFriendsDetailPage> createState() => _CatFriendsDetailPageState();
}

class _CatFriendsDetailPageState extends State<CatFriendsDetailPage> {
  final CatFriendsDetailLogic logic = CatFriendsDetailLogic();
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
            appBar: FAppBar(title: logic.petInfo.value.name),
            backgroundColor: FColor.white,
            body: AnimatedBuilder(
              animation: logic,
              builder: (context, _) => SingleChildScrollView(
                  child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(
                    height: 10,
                  ),
                  Row(
                    children: [
                      const SizedBox(
                        width: 80,
                      ),
                      GestureDetector(
                        onTap: () {},
                        child: Container(
                          padding: const EdgeInsets.fromLTRB(15, 5, 15, 5),
                          decoration: const BoxDecoration(
                              color: FColor.colorBlueE9ECFF,
                              borderRadius: BorderRadius.only(
                                topRight: Radius.circular(15),
                                bottomRight: Radius.circular(15),
                                topLeft: Radius.circular(15),
                              )),
                          child: Text(
                            ((logic.petInfo.value.status ?? "").isNotEmpty
                                ? logic.petInfo.value.status ?? ""
                                : "Hello"),
                            style: FStyle.getBTS(14),
                          ),
                        ),
                      )
                    ],
                  ),
                  Container(
                    margin: const EdgeInsets.only(left: 34, right: 34),
                    child: _contentItem(logic),
                  ),
                  Container(
                    margin:
                        const EdgeInsets.only(left: 34, right: 34, bottom: 20),
                    child: _infoCardItem(logic),
                  ),
                  (logic.petInfo.value.photos ?? []).isEmpty
                      ? Padding(
                          padding: EdgeInsets.fromLTRB(20, 0, 20, 390.0.h),
                          child: Row(
                            children: [
                              Expanded(
                                  child: Container(
                                color: FColor.colorGrayB2B2B2,
                                height: 1,
                              )),
                              Text(
                                "   The user haven’t post anything.  ",
                                style: FStyle.getBTS(11,
                                    color: FColor.colorGrayB2B2B2),
                              ),
                              Expanded(
                                  child: Container(
                                color: FColor.colorGrayB2B2B2,
                                height: 1,
                              ))
                            ],
                          ),
                        )
                      : buildSwiperItem(logic),
                ],
              )),
            )));
  }

  _infoCardItem(CatFriendsDetailLogic logic) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(
          height: 20,
        ),
        Text(
          logic.petInfo.value.name ?? "",
          style: FStyle.getBTS(16),
        ),
        const SizedBox(
          height: 5,
        ),
        Text(
          "${(logic.petInfo.value.birthday ?? "").isEmpty ? "0" : FUtil.getAgeByBri(DateTime.parse(logic.petInfo.value.birthday ?? "2022-10-10"))} years old,${FUtil.getPetWeightUnit(double.parse(logic.petInfo.value.weight ?? '0'))}",
          style: FStyle.getHTS(12),
        ),
        const SizedBox(
          height: 5,
        ),
        Text(
          "${logic.petInfo.value.breed}, ${PetLabels.gender(logic.petInfo.value)}",
          style: FStyle.getHTS(12),
        ),
        const SizedBox(
          height: 5,
        ),
        Text(
          logic.selectedPetInfoAddress.value,
          style: FStyle.getHTS(12),
        ),
        const SizedBox(
          height: 20,
        ),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            GestureDetector(
              onTap: () {
                logic.follow();
              },
              child: Container(
                decoration: BoxDecoration(
                    color: FColor.colorBlueE9EEFF,
                    borderRadius: BorderRadius.circular(30)),
                width: 150.w,
                height: 30,
                child: SizedBox(
                  width: 15,
                  height: 14,
                  child: FSvgImage(
                    (logic.isFollow.value
                        ? 'assets/icons_v2.1/map_heart.svg'
                        : 'assets/icons_v2.1/start_blue.svg'),
                  ),
                ),
              ),
            ),
            GestureDetector(
              onTap: () {
                logic.itemChatClick(context);
              },
              child: Container(
                decoration: BoxDecoration(
                    color: FColor.colorBlue6C8AF4,
                    borderRadius: BorderRadius.circular(30)),
                width: 150.w,
                height: 30,
                child: const SizedBox(
                  width: 18,
                  height: 18,
                  child: FSvgImage(
                    'assets/icons_v2.1/map_ichat.svg',
                  ),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  _contentItem(CatFriendsDetailLogic logic) {
    return Row(
      children: [
        Container(
            margin: const EdgeInsets.only(right: 10),
            alignment: Alignment.centerRight,
            height: 70,
            width: 70,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(200),
              child: FImage(
                '',
                url: logic.petInfo.value.avt,
                width: 70,
                height: 70,
              ),
            )),
        const Expanded(child: SizedBox()),
        GestureDetector(
          onTap: () {
            FRoute.push(FRoute.catFriendsPage,
                arguments: {"catId": logic.petInfo.value.petId});
          },
          child: Column(
            children: [
              Text(
                '${logic.petInfo.value.following}',
                style: FStyle.getBTS(12),
              ),
              Text(
                "Following",
                style: FStyle.getBTS(12),
              )
            ],
          ),
        ),
        const SizedBox(
          width: 20,
        ),
        GestureDetector(
          onTap: () {
            FRoute.push(FRoute.catFriendsPage,
                arguments: {"catId": logic.petInfo.value.petId});
          },
          child: Column(
            children: [
              Text(
                '${logic.petInfo.value.follower}',
                style: FStyle.getBTS(12),
              ),
              Text(
                "Follower",
                style: FStyle.getBTS(12),
              )
            ],
          ),
        ),
      ],
    );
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
  Widget buildSwiperItem(CatFriendsDetailLogic logic) {
    return SizedBox(
      height: MediaQuery.of(context).size.width,
      child: Swiper(
        // 横向
        scrollDirection: Axis.horizontal,
        // 布局构建
        itemBuilder: (BuildContext context, int index) {
          return FImage(
            "",
            width: MediaQuery.of(context).size.width,
            url: logic.petInfo.value.photos?[index] ?? '',
            fit: BoxFit.fitWidth,
          );
        },
        //条目个数
        itemCount: logic.petInfo.value.photos?.length ?? 0,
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
}
