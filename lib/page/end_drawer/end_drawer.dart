import 'package:flutter/cupertino.dart';
import 'package:followcat/base_widget/f_image.dart';
import 'package:followcat/base_widget/logout_bottom_sheet.dart';
import 'package:followcat/base_widget/simple_confirm_dialog.dart';
import 'package:followcat/common/f_color.dart';
import 'package:followcat/data/user_data.dart';
import 'package:followcat/page/cat_info/cat_info_logic.dart';
import 'package:followcat/util/f_route.dart';
import 'package:followcat/util/f_util.dart';
import 'package:flutter/material.dart';
import 'package:followcat/compat/getx_shim.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../base_widget/user_pet_bottom_sheet.dart';
import '../web_page.dart';
import 'end_drawer_logic.dart';

class EndDrawerPage extends StatefulWidget {
  @override
  _EndDrawerPage createState() => _EndDrawerPage();
}

class _EndDrawerPage extends State<EndDrawerPage> {
  // final logic = Get.put(EndDrawerLogic());

  @override
  void dispose() {
    // TODO: implement dispose
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GetBuilder<EndDrawerLogic>(
        init: EndDrawerLogic(),
        builder: (ctrl) => SizedBox(
              width: 250.w,
              child: Scaffold(
                body: Container(
                    padding: EdgeInsets.only(top: 50, left: 27, right: 17),
                    width: Get.width / 3 * 2,
                    alignment: Alignment.centerRight,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        GestureDetector(
                          onTap: () {
                            UserPetBottomSheet.show(
                                UserData().defaultPetInfo?.petId ?? '', context,
                                selFunction: (v) {
                              UserData().setDefaultPetInfo(v);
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
                                margin: EdgeInsets.only(right: 3),
                                child: Text(
                                  ctrl.name.value,
                                  style: FStyle.getBTS(16.sp),
                                ),
                                alignment: Alignment.centerRight,
                              ),

                              FSvgImage(
                                'assets/icons_v2.1/jiantou.svg',
                                width: 10,
                                height: 6,
                              )
                              // Image.asset('assets/icons_v2.1/info_close.png',
                              //     width: 20, fit: BoxFit.fitWidth),
                            ],
                          ),
                        ),
                        SizedBox(
                          height: 5,
                        ),
                        GestureDetector(
                          onTap: () async {
                            FRoute.push(FRoute.catDetail,
                                arguments: UserData().defaultPetInfo.petId);
                          },
                          behavior: HitTestBehavior.opaque,
                          child: FImage(
                            'assets/icons/cat.png',
                            width: 80,
                            height: 80,
                            url: ctrl.avt.value,
                            radius: 40,
                          ),
                        ),
                        Expanded(child: SizedBox()),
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
                            return WebPage(
                              initialUrl: 'http://www.followcat.us',
                              title: 'shopping',
                            );
                          }));
                        }),
                        SizedBox(
                          height: 30,
                        ),
                        Row(
                          children: [
                            GestureDetector(
                              onTap: () {
                                LogoutBottomSheet.openModalBottomSheet(
                                    context: context);
                              },
                              child: Icon(
                                Icons.logout,
                                color: FColor.textHint,
                                size: 20,
                              ),
                            ),
                          ],
                        ),
                        SizedBox(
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
                    child: Text(title, style: FStyle.getBTS(16.sp)),
                    alignment: Alignment.centerRight)),
            SizedBox(width: 15.w),
            Icon(Icons.keyboard_arrow_right, size: 20, color: FColor.textHint)
          ],
        ),
      ),
    );
  }

  _item(BuildContext context, int index) {
    if (FUtil.lengthOfList(UserData().removeDefaultList) > index)
      return GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: () {
            UserData().setDefaultPetInfo(UserData().removeDefaultList[index]);
            setState(() {});
          },
          child: Container(
            padding: EdgeInsets.only(bottom: 12.w),
            alignment: Alignment.centerRight,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                // FSvgImage('assets/icons/sync_alt_black.svg', width: 20, height: 20),
                SizedBox(width: 10.w),
                FImage(
                  'assets/icons/cat.png',
                  width: 35.w,
                  height: 35.w,
                  radius: 100,
                  url: UserData().removeDefaultList[index].avt,
                )
              ],
            ),
          ));
    return GestureDetector(
      onTap: () {
        SimpleConfirmDialog.show(
            context: context,
            content: '',
            title: 'Add a pet'.tr,
            cancelButtonString: 'Cat'.tr,
            okButtonString: 'Dog'.tr,
            onOK: () {
              FRoute.push(FRoute.catInfo,
                  arguments: {'form': FRoute.home, 'petType': PetType.dog});
            },
            onCancel: () {
              FRoute.push(FRoute.catInfo,
                  arguments: {'form': FRoute.home, 'petType': PetType.cat});
            });
      },
      behavior: HitTestBehavior.opaque,
      child: Container(
        padding: EdgeInsets.only(bottom: 12.w),
        alignment: Alignment.centerRight,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            Container(
              width: 35.w,
              height: 35.w,
              decoration: BoxDecoration(
                  color: FColor.borderBg,
                  borderRadius: BorderRadius.circular(100)),
              alignment: Alignment.center,
              child:
                  FSvgImage('assets/icons_v2.1/add.svg', width: 17, height: 17),
            )
          ],
        ),
      ),
    );
  }
}
