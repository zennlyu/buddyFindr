import 'package:followcat/base_widget/f_appbar.dart';
import 'package:flutter/material.dart';
import 'package:followcat/compat/getx_shim.dart';
import 'cat_lost_item_logic.dart';

class CatLostItemPage extends StatefulWidget {
  const CatLostItemPage({super.key});

  @override
  State<CatLostItemPage> createState() => _CatLostItemPage();
}

class _CatLostItemPage extends State<CatLostItemPage> {
  final logic = Get.put(CatLostItemLogic());

  @override
  void dispose() {
    super.dispose();
  }

  @override
  void initState() {
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color.fromRGBO(245, 245, 245, 1),
      appBar: FAppBar(
        title: "Jimmy Lost".tr,
        needLeading: false,
      ),
      body: Column(
        children: [
          Container(
            width: MediaQuery.of(context).size.width,
            height: 500,
            padding: const EdgeInsets.all(25.0),
            decoration: const BoxDecoration(
                color: Color.fromRGBO(123, 236, 200, 1),
                borderRadius: BorderRadius.only(
                  bottomLeft: Radius.circular(50.0),
                  bottomRight: Radius.circular(50.0),
                )),
            child: const Center(
              child: Stack(
                children: [
                  Center(
                    child: Align(
                      alignment: Alignment(0.0, 0.35),
                      widthFactor: 0.6,
                      child: Text(
                          "I love my jimmmy,thanks!Reward \$100I love my jimmmy,thanks!!!Reward \$100"),
                    ),
                  ),
                  Center(
                    child: Align(
                      alignment: Alignment(0.0, 1.35),
                      widthFactor: 0.6,
                      child: CircleAvatar(
                        radius: 40,
                        backgroundImage: NetworkImage(
                            'https://www.jessleewong.com/wp-content/uploads/2019/12/jessleewong_20191109_3.jpg'), // Provide your custom image
                      ),
                    ),
                  )
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
