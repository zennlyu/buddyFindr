import 'package:flutter/material.dart';
import 'package:followcat/compat/getx_shim.dart';
import '../../base_widget/f_appbar.dart';
import '../../base_widget/f_image.dart';
import '../../base_widget/simple_confirm_dialog.dart';
import '../../common/f_color.dart';
import '../../model/user_pet.dart';
import '../../util/f_route.dart';
import '../../util/f_util.dart';
import 'cat_friends_logic.dart';

class CatFriendsPage extends StatefulWidget {
  CatFriendsPage({Key? key}) : super(key: key);
  final logic = Get.put(CatFriendsLogic());

  @override
  State<CatFriendsPage> createState() => _CatFriendsPageState();
}

class _CatFriendsPageState extends State<CatFriendsPage> {
  @override
  void initState() {
    // TODO: implement initState
    //
    // Get.put(CatFriendsLogic()).petId = petId;
    // Get.put(CatFriendsLogic()).getFollowerList();
    // Get.put(CatFriendsLogic()).getFollowList();
    super.initState();
  }

  @override
  void dispose() {
    // TODO: implement dispose
    // Get.put(CatFriendsLogic()).de
    // Get.delete<CatFriendsLogic>();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GetBuilder<CatFriendsLogic>(
        tag: DateTime.now().millisecondsSinceEpoch.toString() +
            "CatFriendsLogic",
        init: CatFriendsLogic(),
        builder: (ctrl) => Scaffold(
            appBar: const FAppBar(
              title: "Friends",
            ),
            backgroundColor: FColor.white,
            body: Obx(() => Column(
                  children: [
                    Container(
                        width: 170,
                        height: 30,
                        margin: const EdgeInsets.only(bottom: 10),
                        decoration: BoxDecoration(
                          color: FColor.colorGrayF2F2F2,
                          borderRadius: BorderRadius.circular(34),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            InkWell(
                              onTap: () {
                                ctrl.setType(FollowType.following);
                              },
                              child: Container(
                                width: 80,
                                height: 26,
                                margin: const EdgeInsets.only(right: 5),
                                alignment: Alignment.center,
                                decoration: BoxDecoration(
                                  color: ctrl.currentType.value ==
                                          FollowType.following
                                      ? FColor.colorBlue6C8AF4
                                      : FColor.colorGrayF2F2F2,
                                  borderRadius: BorderRadius.circular(16),
                                ),
                                child: Text(
                                  " ${ctrl.followingList.length} Following",
                                  style: FStyle.getHTS(12,
                                      color: ctrl.currentType.value ==
                                              FollowType.following
                                          ? FColor.white
                                          : FColor.colorGrayB2B2B2),
                                ),
                              ),
                            ),
                            InkWell(
                              onTap: () {
                                ctrl.setType(FollowType.follower);
                              },
                              child: Container(
                                width: 80,
                                height: 26,
                                alignment: Alignment.center,
                                decoration: BoxDecoration(
                                    color: ctrl.currentType.value ==
                                            FollowType.follower
                                        ? FColor.colorBlue6C8AF4
                                        : FColor.colorGrayF2F2F2,
                                    borderRadius: BorderRadius.circular(16)),
                                child: Text(
                                  "${ctrl.followerList.length} Follower ",
                                  style: FStyle.getHTS(12,
                                      color: ctrl.currentType.value ==
                                              FollowType.follower
                                          ? FColor.white
                                          : FColor.colorGrayB2B2B2),
                                ),
                              ),
                            ),
                          ],
                        )),
                    Expanded(
                        child: MediaQuery.removePadding(
                            removeTop: true,
                            context: context,
                            child: Padding(
                              padding:
                                  const EdgeInsets.only(top: 10, bottom: 10),
                              child: ListView.builder(
                                  itemCount: FUtil.lengthOfList(ctrl.petList),
                                  itemBuilder: (context, index) =>
                                      _followItem(ctrl.petList[index], ctrl)),
                            ))),
                    // SizedBox(height: 10,),
                  ],
                ))));
  }

  Widget _followItem(UserPet item, CatFriendsLogic ctrl) {
    return GestureDetector(
        onTap: () {
          FRoute.push(FRoute.catFriendsDetailPage, arguments: {
            'petId': item.petId,
            'userId': item.userid,
            'follow': 0
          });
        },
        child: Container(
          margin:
              const EdgeInsets.only(top: 10, left: 20, right: 20, bottom: 10),
          padding: const EdgeInsets.all(15),
          height: 100,
          decoration: BoxDecoration(
              color: FColor.white,
              borderRadius: BorderRadius.circular(20),
              boxShadow: <BoxShadow>[
                BoxShadow(
                    blurRadius: 10,
                    offset: Offset.zero,
                    color: FColor.black.withValues(alpha: 0.2))
              ]),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.start,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Container(
                margin: const EdgeInsets.only(right: 15),
                alignment: Alignment.centerRight,
                height: 70,
                width: 70,
                child: FImage(
                  "",
                  url: item.avt,
                  width: 70,
                  height: 70,
                  radius: 70,
                ),
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.start,
                  children: [
                    Text(
                      item.name!,
                      style: FStyle.getHTS(18,
                          color: FColor.black, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(
                      height: 3,
                    ),
                    Text("${item.breed}, ${FUtil.getPetGender(item.gender!)} ",
                        style: FStyle.getHTS(11)),
                    const SizedBox(
                      height: 3,
                    ),
                    Text("${item.address ?? ""}", style: FStyle.getHTS(11)),
                  ],
                ),
              ),
              ctrl.currentType.value == FollowType.follower
                  ? const SizedBox()
                  : Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        GestureDetector(
                          onTap: () {
                            SimpleConfirmDialog.show(
                                context: context,
                                content:
                                    'Your friend will disappear from the list',
                                onOK: () {
                                  // logic.following(item.petId);
                                  ctrl.following(item.petId);
                                },
                                title: 'Unfollow?');
                          },
                          child: const FSvgImage(
                            'assets/icons_v2.1/start_blue.svg',
                            width: 18,
                            height: 17,
                          ),
                        ),
                      ],
                    ),
              const SizedBox(
                width: 5,
              ),
            ],
          ),
        ));
  }
}
