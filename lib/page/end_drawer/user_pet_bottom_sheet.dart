import 'package:followcat/base_widget/f_tips.dart';
import 'package:followcat/common/f_color.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import '../../model/pet_info.dart';
import '../../util/websocket_manager.dart';
import '../../base_widget/f_image.dart';
import 'package:followcat/data/pet_store.dart';

class UserPetBottomSheet extends StatefulWidget {
  final String petId;
  final Function? selFunction;
  final Function? addFunction;

  const UserPetBottomSheet(
    this.petId,
    this.selFunction,
    this.addFunction, {
    Key? key,
  });

  static Future show(String petId, BuildContext context,
      {Function? selFunction, Function? addFunction}) async {
    return showModalBottomSheet(
        context: context,
        isScrollControlled: true,
        shape: const RoundedRectangleBorder(
            borderRadius: BorderRadius.only(
                topRight: Radius.circular(20), topLeft: Radius.circular(20))),
        builder: (context) {
          return Container(
              height: 50.0 + (PetStore().petInfoList.length + 1) * 70,
              child: UserPetBottomSheet(petId, selFunction, addFunction));
        });
  }

  @override
  State<UserPetBottomSheet> createState() => _UserPetBottomSheetState();
}

class _UserPetBottomSheetState extends State<UserPetBottomSheet> {
  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          decoration: BoxDecoration(
            color: FColor.colorGrayD9D9D9,
            borderRadius: BorderRadius.circular(2),
          ),
          margin: const EdgeInsets.only(top: 10, bottom: 30),
          width: 40,
          height: 4,
        ),
        Expanded(
            child: ListView.builder(
          itemCount: PetStore().petInfoList.length,
          itemBuilder: (BuildContext context, int index) {
            return _petItem(PetStore().petInfoList[index],
                PetStore().petInfoList[index].petId == widget.petId);
          },
        )),
        _addItem(),
        // SizedBox(height: 40,),
      ],
    );
  }

  _petItem(PetInfo petInfo, bool show) {
    return GestureDetector(
        onTap: () async {
          widget.selFunction?.call(petInfo);
          PetStore().setDefaultPetInfo(petInfo);
          FTips.toast("Switched to " + (petInfo.name ?? ''));
          WebSocketManager().switchPet(petInfo.petId ?? '');
          // FRoute.offAll(FRoute.home);
          Navigator.pop(context);
          Navigator.pop(context);
          // Navigator.popUntil(context, (route) {
          //   if (route.settings.name == FRoute.home) {
          //     return true;
          //   } else {
          //     return false;
          //   }
          // });
          // setState(() {
          //   widget.petId = petInfo.petId;
          // });
          // Get.appUpdate();
        },
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Container(
              height: 70,
              padding: const EdgeInsets.only(left: 15, right: 15),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  FImage(
                    'assets/icons/cat.png',
                    width: 50,
                    height: 50,
                    url: petInfo.avt,
                    radius: 100,
                  ),
                  const SizedBox(
                    width: 30,
                  ),
                  Expanded(
                      // height: 50,
                      child: Row(
                    children: [
                      Text(petInfo.name!, style: FStyle.getPTS(12)),
                      const SizedBox(
                        width: 3,
                      ),
                      Visibility(
                          visible: petInfo.redDot,
                          child: Container(
                            width: 10,
                            height: 10,
                            decoration: BoxDecoration(
                              color: Colors.red,
                              borderRadius: BorderRadius.circular(5),
                            ),
                          ))
                    ],
                  )),
                  Visibility(
                      visible: show,
                      child: Image.asset(
                        'assets/icons_v2.1/pet_check.png',
                        width: 24,
                        height: 24,
                      )),
                  const SizedBox(width: 10),
                ],
              ),
            ),
            Container(
              color: FColor.colorGrayE6E6E6,
              height: 1,
              margin: const EdgeInsets.only(left: 15, right: 15),
            )
          ],
        ));
  }

  _addItem() {
    return GestureDetector(
        onTap: () {
          // if (PetStore().petInfoList.length >= 5) {
          //   FTips.toast("Up to 5 pets can be added");
          //   return;
          // }
          widget.addFunction?.call();
        },
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Container(
              height: 70,
              padding: const EdgeInsets.only(left: 15, right: 15),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Container(
                    width: 50,
                    height: 50,
                    decoration: BoxDecoration(
                      color: Colors.grey.withValues(alpha: 0.5),
                      borderRadius: BorderRadius.circular(25),
                    ),
                    child: const Icon(
                      CupertinoIcons.plus,
                      color: FColor.black,
                    ),
                  ),
                  const SizedBox(
                    width: 30,
                  ),
                  Expanded(
                    // height: 50,
                    child: Text("Add pet", style: FStyle.getPTS(12)),
                  ),
                  const SizedBox(width: 10),
                ],
              ),
            ),
            Container(
              color: FColor.colorGrayE6E6E6,
              height: 1,
              margin: const EdgeInsets.only(left: 15, right: 15),
            )
          ],
        ));
  }
}
