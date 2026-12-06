import 'package:followcat/common/f_color.dart';
import 'package:flutter/material.dart';

import '../../model/pet_info.dart';
import '../../base_widget/f_image.dart';
import 'package:followcat/data/pet_store.dart';

class PetBottomSheet extends StatefulWidget {
  final String petId;
  final Function function;

  const PetBottomSheet(
    this.petId,
    this.function, {
    Key? key,
  });

  static Future show(
      String petId, Function function, BuildContext context) async {
    return showModalBottomSheet(
        context: context,
        isScrollControlled: true,
        shape: const RoundedRectangleBorder(
            borderRadius: BorderRadius.only(
                topRight: Radius.circular(20), topLeft: Radius.circular(20))),
        builder: (context) {
          return Container(
              height: 50.0 + PetStore().petInfoList.length * 70,
              child: PetBottomSheet(
                petId,
                function,
              ));
        });
  }

  @override
  State<PetBottomSheet> createState() => _PetBottomSheetState();
}

class _PetBottomSheetState extends State<PetBottomSheet> {
  late String selectedPetId;

  @override
  void initState() {
    super.initState();
    selectedPetId = widget.petId;
  }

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
                PetStore().petInfoList[index].petId == selectedPetId);
          },
        )),
        // SizedBox(height: 40,),
      ],
    );
  }

  _petItem(PetInfo petInfo, bool show) {
    return GestureDetector(
        onTap: () {
          widget.function(petInfo.petId);
          setState(() {
            selectedPetId = petInfo.petId!;
          });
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
                    width: 10,
                  ),
                  Expanded(
                    // height: 50,
                    child: Text(petInfo.name!, style: FStyle.getPTS(12)),
                  ),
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
}
