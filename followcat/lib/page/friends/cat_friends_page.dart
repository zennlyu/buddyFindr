import 'package:flutter/material.dart';
import '../../base_widget/f_appbar.dart';
import '../../base_widget/f_image.dart';
import '../../base_widget/simple_confirm_dialog.dart';
import '../../common/f_color.dart';
import '../../model/user_pet.dart';
import '../../util/f_route.dart';
import '../../util/f_util.dart';
import 'cat_friends_logic.dart';

class CatFriendsPage extends StatefulWidget {
  const CatFriendsPage({super.key});

  @override
  State<CatFriendsPage> createState() => _CatFriendsPageState();
}

class _CatFriendsPageState extends State<CatFriendsPage> {
  final CatFriendsLogic logic = CatFriendsLogic();

  @override
  void initState() {
    logic.start();
    //
    super.initState();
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
            appBar: const FAppBar(
              title: "Friends",
            ),
            backgroundColor: FColor.white,
            body: AnimatedBuilder(
                animation: logic,
                builder: (context, _) => Column(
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
                                    logic.setType(FollowType.following);
                                  },
                                  child: Container(
                                    width: 80,
                                    height: 26,
                                    margin: const EdgeInsets.only(right: 5),
                                    alignment: Alignment.center,
                                    decoration: BoxDecoration(
                                      color: logic.currentType.value ==
                                              FollowType.following
                                          ? FColor.colorBlue6C8AF4
                                          : FColor.colorGrayF2F2F2,
                                      borderRadius: BorderRadius.circular(16),
                                    ),
                                    child: Text(
                                      " ${logic.followingList.value.length} Following",
                                      style: FStyle.getHTS(12,
                                          color: logic.currentType.value ==
                                                  FollowType.following
                                              ? FColor.white
                                              : FColor.colorGrayB2B2B2),
                                    ),
                                  ),
                                ),
                                InkWell(
                                  onTap: () {
                                    logic.setType(FollowType.follower);
                                  },
                                  child: Container(
                                    width: 80,
                                    height: 26,
                                    alignment: Alignment.center,
                                    decoration: BoxDecoration(
                                        color: logic.currentType.value ==
                                                FollowType.follower
                                            ? FColor.colorBlue6C8AF4
                                            : FColor.colorGrayF2F2F2,
                                        borderRadius:
                                            BorderRadius.circular(16)),
                                    child: Text(
                                      "${logic.followerList.value.length} Follower ",
                                      style: FStyle.getHTS(12,
                                          color: logic.currentType.value ==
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
                                  padding: const EdgeInsets.only(
                                      top: 10, bottom: 10),
                                  child: ListView.builder(
                                      itemCount:
                                          FUtil.lengthOfList(logic.petList),
                                      itemBuilder: (context, index) =>
                                          _followItem(
                                              logic.petList[index], logic)),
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
                    Text(item.address ?? "", style: FStyle.getHTS(11)),
                  ],
                ),
              ),
              logic.currentType.value == FollowType.follower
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
                                  logic.following(item.petId);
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
