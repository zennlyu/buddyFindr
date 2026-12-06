import 'package:followcat/base_widget/button_widget.dart';
import 'package:followcat/common/f_color.dart';
import 'package:followcat/util/f_route.dart';
import 'package:flutter/material.dart';
import 'package:followcat/compat/getx_shim.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import 'more_cat_logic.dart';
import 'package:followcat/data/pet_store.dart';

class MoreCatPage extends StatelessWidget {
  final logic = Get.put(MoreCatLogic());

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        children: [
          Expanded(child: SizedBox()),
          Container(
            alignment: Alignment.center,
            child: Text('Do you have \nmore cats?'.tr,
                style: FStyle.getBTS(36.sp), textAlign: TextAlign.center),
          ),
          Expanded(child: SizedBox()),
          Container(
            height: 65.w,
            child: TextButton(
                onPressed: () {
                  FRoute.offAndToNamed(FRoute.pair,
                      arguments: {'petId': PetStore().defaultPetInfo.petId});
                },
                child: Text('No'.tr, style: FStyle.getHTS(18.sp))),
          ),
          ButtonWidget(
            radius: 31.w,
            height: 65.w,
            title: 'YES'.tr,
            margin: EdgeInsets.symmetric(horizontal: 26),
            onTap: () {
              FRoute.offAndToNamed(FRoute.catInfo);
            },
          ),
          SizedBox(height: 102.w)
        ],
      ),
    );
  }
}
