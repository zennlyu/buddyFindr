import 'package:flutter/material.dart';
import 'package:followcat/base_widget/f_appbar.dart';
import 'package:followcat/base_widget/f_image.dart';
import 'package:followcat/common/f_color.dart';
import 'package:followcat/page/pet_profile_picker/pet_profile_picker_logic.dart';

import '../../base_widget/button_widget.dart';

class PetProfilePickerPage extends StatefulWidget {
  const PetProfilePickerPage({super.key});

  @override
  State<PetProfilePickerPage> createState() => _PetProfilePickerPageState();
}

class _PetProfilePickerPageState extends State<PetProfilePickerPage> {
  final PetProfilePickerLogic logic = PetProfilePickerLogic();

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
                appBar: const FAppBar(title: "Pick a profile"),
                backgroundColor: FColor.white,
                body: Column(
                  children: [
                    SizedBox(
                        height: 40,
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            const SizedBox(),
                            SizedBox(
                              width: 120,
                              height: 40,
                              child: ButtonWidget(
                                margin: const EdgeInsets.only(right: 30),
                                color: FColor.colorBlue6C8AF4,
                                radius: 20,
                                style: FStyle.getHTS(12, color: FColor.white),
                                title: 'Pick',
                                onTap: () {
                                  Navigator.of(context)
                                      .pop(logic.imagesUrl.value);
                                },
                              ),
                            )
                          ],
                        )),
                    Center(
                      child: FImage(
                        'assets/icons_v2.1/maomao.png',
                        url: logic.imagesUrl.value,
                        radius: 0,
                        width: 160,
                        height: 160,
                      ),
                    ),
                    const SizedBox(height: 40),
                    Container(
                        padding: const EdgeInsets.only(top: 10),
                        decoration: const BoxDecoration(
                            color: FColor.black,
                            borderRadius: BorderRadius.only(
                                topRight: Radius.circular(20),
                                topLeft: Radius.circular(20))),
                        child: Column(
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              crossAxisAlignment: CrossAxisAlignment.center,
                              children: [
                                Text(
                                  "Head shape",
                                  style: FStyle.getHTS(12, color: FColor.white),
                                ),
                                GestureDetector(
                                  onTap: () {
                                    logic.getPetAvatars(1);
                                  },
                                  child: SizedBox(
                                    width: 50,
                                    height: 50,
                                    child: FSvgImage(
                                      logic.imgArray[0],
                                      color: logic.iconIndex.value == 1
                                          ? FColor.brandBlue
                                          : FColor.colorGray808080,
                                    ),
                                  ),
                                ),
                                GestureDetector(
                                  onTap: () {
                                    logic.getPetAvatars(2);
                                  },
                                  child: SizedBox(
                                    width: 50,
                                    height: 50,
                                    child: FSvgImage(
                                      logic.imgArray[1],
                                      color: logic.iconIndex.value == 2
                                          ? FColor.brandBlue
                                          : FColor.colorGray808080,
                                    ),
                                  ),
                                ),
                                GestureDetector(
                                  onTap: () {
                                    logic.getPetAvatars(3);
                                  },
                                  child: SizedBox(
                                    width: 50,
                                    height: 50,
                                    child: FSvgImage(
                                      logic.imgArray[2],
                                      color: logic.iconIndex.value == 3
                                          ? FColor.brandBlue
                                          : FColor.colorGray808080,
                                    ),
                                  ),
                                ),
                                GestureDetector(
                                  onTap: () {
                                    logic.getPetAvatars(4);
                                  },
                                  child: SizedBox(
                                    width: 50,
                                    height: 50,
                                    child: FSvgImage(
                                      logic.imgArray[3],
                                      color: logic.iconIndex.value == 4
                                          ? FColor.brandBlue
                                          : FColor.colorGray808080,
                                    ),
                                  ),
                                ),
                                GestureDetector(
                                  onTap: () {
                                    logic.getPetAvatars(5);
                                  },
                                  child: SizedBox(
                                    width: 50,
                                    height: 50,
                                    child: FSvgImage(
                                      logic.imgArray[4],
                                      color: logic.iconIndex.value == 5
                                          ? FColor.brandBlue
                                          : FColor.colorGray808080,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            Container(
                              color: const Color(0xff888991),
                              margin: const EdgeInsets.only(
                                  left: 20, right: 20, top: 10),
                              height: 1,
                            )
                          ],
                        )),
                    Expanded(
                        child: Container(
                      color: FColor.black,
                      padding:
                          const EdgeInsets.only(left: 30, right: 30, top: 20),
                      child: GridView.builder(
                          padding: EdgeInsets.zero,
                          shrinkWrap: true,
                          itemCount: logic.images.value.length,
                          gridDelegate:
                              SliverGridDelegateWithFixedCrossAxisCount(
                                  crossAxisCount:
                                      logic.images.value.length == 18 ? 3 : 4,
                                  mainAxisSpacing: 15,
                                  crossAxisSpacing: 15),
                          itemBuilder: (context, index) {
                            return GestureDetector(
                              onTap: () {
                                logic.imagesUrl.value =
                                    logic.images.value[index];
                              },
                              child: FImage(
                                "",
                                url: logic.images.value[index],
                              ),
                            );
                          }),
                    ))
                  ],
                ))));
  }
}
