import 'package:flutter/cupertino.dart';
import 'package:followcat/base_widget/f_image.dart';
import 'logout_bottom_sheet.dart';
import 'package:followcat/common/f_color.dart';
import 'package:followcat/util/f_route.dart';
import 'package:flutter/material.dart';
import 'package:followcat/common/language.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'user_pet_bottom_sheet.dart';
import '../web_page.dart';
import 'end_drawer_logic.dart';
import 'package:followcat/data/pet_store.dart';

class EndDrawerPage extends StatefulWidget {
  const EndDrawerPage({super.key});

  @override
  State<EndDrawerPage> createState() => _EndDrawerPage();
}

class _EndDrawerPage extends State<EndDrawerPage> {
  final EndDrawerLogic logic = EndDrawerLogic();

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
        builder: (context, _) => SizedBox(
              width: 250.w,
              child: Scaffold(
                body: Container(
                    padding:
                        const EdgeInsets.only(top: 50, left: 27, right: 17),
                    width: MediaQuery.sizeOf(context).width / 3 * 2,
                    alignment: Alignment.centerRight,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        GestureDetector(
                          onTap: () {
                            UserPetBottomSheet.show(
                                PetStore().defaultPetInfo.petId ?? '', context,
                                selFunction: (v) {
                              PetStore().setDefaultPetInfo(v);
                              setState(() {});
                            }, addFunction: () {
                              FRoute.push(FRoute.catUserRegister);
                            });
                          },
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.end,
                            children: [
                              Container(
                                padding: EdgeInsets.only(top: 3.w, bottom: 3.w),
                                margin: const EdgeInsets.only(right: 3),
                                alignment: Alignment.centerRight,
                                child: Text(
                                  logic.name.value,
                                  style: FStyle.getBTS(16.sp),
                                ),
                              ),

                              const FSvgImage(
                                'assets/icons_v2.1/jiantou.svg',
                                width: 10,
                                height: 6,
                              )
                              // Image.asset('assets/icons_v2.1/info_close.png',
                              //     width: 20, fit: BoxFit.fitWidth),
                            ],
                          ),
                        ),
                        const SizedBox(
                          height: 5,
                        ),
                        GestureDetector(
                          onTap: () async {
                            FRoute.push(FRoute.catDetail,
                                arguments: PetStore().defaultPetInfo.petId);
                          },
                          behavior: HitTestBehavior.opaque,
                          child: FImage(
                            'assets/icons/cat.png',
                            width: 80,
                            height: 80,
                            url: logic.avt.value,
                            radius: 40,
                          ),
                        ),
                        const Expanded(child: SizedBox()),
                        _otherItem(context, 'General'.tr, () {
                          FRoute.push(FRoute.general);
                        }),
                        _otherItem(context, 'Account Security'.tr, () {
                          FRoute.push(FRoute.accountSecurity);
                        }),
                        _otherItem(context, 'Q&A'.tr, () {
                          FRoute.push(FRoute.help);
                        }),
                        _otherItem(context, 'shopping'.tr, () {
                          // FRoute.push(FRoute.help);
                          Navigator.of(context)
                              .push(CupertinoPageRoute(builder: (context) {
                            return const WebPage(
                              initialUrl: 'http://www.followcat.us',
                              title: 'shopping',
                            );
                          }));
                        }),
                        const SizedBox(
                          height: 30,
                        ),
                        Row(
                          children: [
                            GestureDetector(
                              onTap: () {
                                LogoutBottomSheet.openModalBottomSheet(
                                    context: context);
                              },
                              child: const Icon(
                                Icons.logout,
                                color: FColor.textHint,
                                size: 20,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(
                          height: 40,
                        ),
                      ],
                    )),
              ),
            ));
  }

  _otherItem(BuildContext context, String title, GestureTapCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 60,
        alignment: Alignment.centerRight,
        child: Row(
          children: [
            Expanded(
                child: Container(
                    alignment: Alignment.centerRight,
                    child: Text(title, style: FStyle.getBTS(16.sp)))),
            SizedBox(width: 15.w),
            const Icon(Icons.keyboard_arrow_right,
                size: 20, color: FColor.textHint)
          ],
        ),
      ),
    );
  }
}
