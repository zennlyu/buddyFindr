import 'package:followcat/base_widget/border_widget.dart';
import 'package:followcat/base_widget/button_widget.dart';
import 'package:followcat/base_widget/f_appbar.dart';
import 'package:followcat/base_widget/f_image.dart';
import 'package:followcat/base_widget/f_pickers.dart';
import 'package:followcat/base_widget/take_picture_bottom_sheet.dart';
import 'package:followcat/common/f_color.dart';
import 'package:followcat/data/user_data.dart';
import 'package:followcat/network/service/f_service.dart';
import 'package:followcat/util/f_route.dart';
import 'package:followcat/util/f_util.dart';
import 'package:followcat/util/number_textInput_formatter_utils.dart';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../base_widget/cat_lost_card.dart';
import 'cat_lost_collection_logic.dart';


class CatLostCollectionPage extends StatefulWidget {
  @override
  _CatLostCollectionPage createState() => new _CatLostCollectionPage();
}

class _CatLostCollectionPage extends State<CatLostCollectionPage> {
  final logic = Get.put(CatLostCollectionLogic());

  @override
  void initState() {
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Color.fromRGBO(245, 245, 245, 1),
      appBar: FAppBar(
        title: "Lost Collection".tr,
        needLeading: false,
      ),
      // body: ListView(
      //   padding: EdgeInsets.all(25.0),
      //   children: [
      //     InkWell(
      //       onTap: () => FRoute.push(FRoute.catLostItem),
      //       child: CatLostCard(),
      //     ),
      //     SizedBox(height: 20.w),
      //     CatLostCard(),
      //     SizedBox(height: 20.w),
      //     CatLostCard(),
      //     SizedBox(height: 20.w),
      //     CatLostCard(),
      //   ],
      // ),
    );
  }
}