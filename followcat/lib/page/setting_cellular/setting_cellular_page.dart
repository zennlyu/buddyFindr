import 'package:followcat/base_widget/button_widget.dart';
import 'package:followcat/base_widget/f_appbar.dart';
import 'package:followcat/common/f_color.dart';
import 'package:followcat/page/setting_cellular/round_check_box.dart';

import 'package:flutter/material.dart';
import 'package:followcat/common/language.dart';
import 'package:percent_indicator/percent_indicator.dart';

import 'package:flutter_screenutil/flutter_screenutil.dart';

class SettingCellularPage extends StatefulWidget {
  const SettingCellularPage({super.key});

  @override
  State<SettingCellularPage> createState() => _SettingCellularPageState();
}

class _SettingCellularPageState extends State<SettingCellularPage> {
  double percent = 0.8;
  List<String> item = ["10 MB", "100 MB", "1 GB"];
  List<String> items = ["\$1.00 a month", "\$6.00 a month", "\$28.00 a month"];
  List<bool> checkItems = [true, false, false];

  int current = 0;
  bool check = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
        backgroundColor: FColor.white,
        appBar: FAppBar(title: 'Cellular Data'.tr),
        body: Column(
          children: [
            const SizedBox(
              height: 80,
            ),
            Container(
              padding: const EdgeInsets.only(left: 23),
              alignment: Alignment.bottomLeft,
              child: Text("Data Usage", style: FStyle.getBTS(18)
                  // TextStyle(
                  //     color: FColor.black,
                  //     fontWeight: FontWeight.w700,
                  //     fontSize: 26.0),
                  ),
            ),
            Container(
              padding: const EdgeInsets.all(10.0),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(30),
              ),
              child: LinearPercentIndicator(
                barRadius: const Radius.circular(100),
                animation: true,
                lineHeight: 20.0,
                animationDuration: 1000,
                percent: percent,
                progressColor: FColor.colorPurple7A4DFA,
              ),
            ),
            Container(
              padding: const EdgeInsets.only(left: 23),
              alignment: Alignment.bottomLeft,
              child: RichText(
                text: TextSpan(
                    text: "${percent * 100}",
                    style: FStyle.getBTS(20),
                    children: <TextSpan>[
                      TextSpan(
                        text: '/100.0MB Used',
                        style: FStyle.getBTS(14),
                      ),
                    ]),
              ),
              // child: Text(
              //   "${percent * 100}/100.0MB Used",
              //   style: FStyle.getBTS(20)
              //     // TextStyle(
              //     //   color: FColor.black,
              //     //   fontWeight: FontWeight.w700,
              //     //   fontSize: 20.0),
              // ),
            ),
            const SizedBox(
              height: 80,
            ),
            Container(
              padding: const EdgeInsets.only(left: 23),
              alignment: Alignment.bottomLeft,
              child: Text("Subscription", style: FStyle.getBTS(18)),
            ),
            const SizedBox(
              height: 10,
            ),
            Container(
              padding: const EdgeInsets.only(left: 23),
              alignment: Alignment.bottomLeft,
              child: Text(
                  "Your free trial for 10MB plan will be expired at June,03,2022",
                  style: FStyle.getHTS(12)),
            ),
            const SizedBox(
              height: 20,
            ),
            Container(
              margin: const EdgeInsets.all(0),
              width: MediaQuery.of(context).size.width,
              child: SizedBox(
                height: 180,
                width: MediaQuery.of(context).size.width,
                child: ListView.builder(
                    physics: const BouncingScrollPhysics(),
                    itemCount: items.length,
                    scrollDirection: Axis.vertical,
                    padding: const EdgeInsets.all(0),
                    itemBuilder: (ctx, index) {
                      return GestureDetector(
                        onTap: () {
                          for (var i = 0; i < checkItems.length; i++) {
                            checkItems[i] = false;
                          }
                          setState(() {
                            current = index;
                            checkItems[index] = true;
                          });
                        },
                        child: AnimatedContainer(
                            duration: const Duration(milliseconds: 200),
                            margin: const EdgeInsets.only(
                                left: 20, right: 20, top: 15),
                            width: 110,
                            height: 43,
                            decoration: BoxDecoration(
                              color: FColor.white,
                              borderRadius: BorderRadius.circular(25),
                              boxShadow: <BoxShadow>[
                                BoxShadow(
                                    blurRadius: 10,
                                    offset: Offset.zero,
                                    color: FColor.colorBlue108
                                        .withValues(alpha: 0.2))
                              ],
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                AnimatedContainer(
                                  decoration: BoxDecoration(
                                      color: current == index
                                          ? FColor.colorBlue108
                                          : FColor.borderBg,
                                      borderRadius: BorderRadius.circular(25)),
                                  width: 100,
                                  height: 40,
                                  margin: const EdgeInsets.all(4),
                                  duration: const Duration(milliseconds: 200),
                                  child: Center(
                                    child: Text(
                                      item[index],
                                      style: FStyle.getHTS(
                                        12,
                                        fontWeight: FontWeight.bold,
                                        color: current == index
                                            ? FColor.colorGrayEBECFA
                                            : FColor.textHint,
                                      ),
                                    ),
                                  ),
                                ),
                                Padding(
                                  padding: const EdgeInsets.only(left: 5),
                                  child: Text(
                                    items[index],
                                    style: FStyle.getHTS(
                                      12,
                                      fontWeight: FontWeight.bold,
                                      color: current == index
                                          ? FColor.colorBlue108
                                          : FColor.textHint,
                                    ),
                                  ),
                                ),
                                Padding(
                                  padding: const EdgeInsets.only(
                                      left: 50, right: 10),
                                  child: RoundCheckBox(
                                    size: 15,
                                    checkedWidget: const Icon(
                                      Icons.check,
                                      color: FColor.white,
                                      size: 10,
                                    ),
                                    checkedColor: const Color(0xFF3C78FF),
                                    uncheckedColor: const Color(0x003C78FF),
                                    border: Border.all(
                                        color: current == index
                                            ? FColor.colorBlue108
                                            : FColor.black,
                                        width: 1),
                                    isChecked: checkItems[index],
                                    // onTap: (bool) {  },
                                    // onTap: (index) {}
                                  ),
                                ),
                              ],
                            )),
                      );
                    }),
              ),
            ),
            const SizedBox(
              height: 40,
            ),
            ButtonWidget(
              margin: EdgeInsets.only(left: 24.w, right: 24.w),
              height: 42,
              title: 'Subscribe'.tr,
              color: FColor.colorBlue108,
              radius: 30,
              onTap: () {
                Navigator.of(context).pop();
              },
            ),
            Container()
          ],
        ));
  }
}
