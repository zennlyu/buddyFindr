import 'package:followcat/base_widget/f_appbar.dart';

import 'package:flutter/material.dart';
import 'package:followcat/compat/getx_shim.dart';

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
