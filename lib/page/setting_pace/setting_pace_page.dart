import 'dart:math';

import 'package:charts_painter/chart.dart';
import 'package:followcat/base_widget/f_appbar.dart';
import 'package:followcat/base_widget/f_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:flutter/cupertino.dart' hide Image;
import 'package:flutter/cupertino.dart';
import 'package:flutter/rendering.dart';
import 'bar_chart.dart';

import '../../common/f_color.dart';

class SettingPacePage extends StatefulWidget {
  @override
  _SettingPacePage createState() => new _SettingPacePage();
}

class _SettingPacePage extends State<SettingPacePage> {
  List<String> items = ["Day", "Week", "Month"];
  int current = 0;
  List<BarValue> _values = <BarValue>[
    BarValue<void>(30 * 4 + Random().nextDouble() *30 * 9),
    BarValue<void>(30 * 4 + Random().nextDouble() *30 * 9),
    BarValue<void>(30 * 4 + Random().nextDouble() *30 * 9),
    BarValue<void>(30 * 4 + Random().nextDouble() *30 * 9),
    BarValue<void>(30 * 4 + Random().nextDouble() *30 * 9),
    BarValue<void>(30 * 4 + Random().nextDouble() *30 * 9),
    BarValue<void>(30 * 4 + Random().nextDouble() *30 * 9),
    BarValue<void>(30 * 4 + Random().nextDouble() *30 * 9),
    BarValue<void>(30 * 4 + Random().nextDouble() *30 * 9),
    BarValue<void>(30 * 4 + Random().nextDouble() *30 * 9),
    BarValue<void>(30 * 4 + Random().nextDouble() *30 * 9),
    BarValue<void>(30 * 4 + Random().nextDouble() *30 * 9),
    BarValue<void>(30 * 4 + Random().nextDouble() *30 * 9),
    BarValue<void>(30 * 4 + Random().nextDouble() *30 * 9),
    BarValue<void>(30 * 4 + Random().nextDouble() *30 * 9),
    BarValue<void>(30 * 4 + Random().nextDouble() *30 * 9),
    BarValue<void>(30 * 4 + Random().nextDouble() *30 * 9),
    BarValue<void>(30 * 4 + Random().nextDouble() *30 * 9),
    BarValue<void>(30 * 4 + Random().nextDouble() *30 * 9),
    BarValue<void>(30 * 4 + Random().nextDouble() *30 * 9),
    BarValue<void>(30 * 4 + Random().nextDouble() *30 * 9),
    BarValue<void>(30 * 4 + Random().nextDouble() *30 * 9),
    BarValue<void>(30 * 4 + Random().nextDouble() *30 * 9),
    BarValue<void>(30 * 4 + Random().nextDouble() *30 * 9),
    BarValue<void>(30 * 4 + Random().nextDouble() *30 * 9),
  ];

  double targetMax = 100;
  double targetMin = 90;
  bool _showValues = true;
  bool _smoothPoints = false;
  bool _showLine = false;
  int minItems = 7;

  void _updateValues() {
    final Random _rand = Random();
    final double _difference = _rand.nextDouble() * 10;
    targetMax = 5 +
        ((_rand.nextDouble() * _difference * 0.75) - (_difference * 0.25))
            .roundToDouble();
    _values.clear();
    _values.addAll(List.generate(minItems, (index) {
      return BarValue<void>(
          targetMax * 4 + _rand.nextDouble() * targetMax * 90);
    }));
    targetMin = targetMax - ((_rand.nextDouble() * 3) + (targetMax * 0.2));
  }

  void _addValues() {
    _values = List.generate(minItems, (index) {
      if (_values.length > index) {
        return _values[index];
      }
      return BarValue<void>(
          targetMax * 0.4 + Random().nextDouble() * targetMax * 0.9);
    });
  }

  @override
  void initState() {
    // _addValues();
    // _updateValues();
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    final _targetDecoration = TargetLineDecoration(
      target: targetMax,
      colorOverTarget: Theme.of(context).colorScheme.error,
      targetLineColor: Theme.of(context).colorScheme.error,
    );

    return Scaffold(
        backgroundColor: Colors.white,
        appBar: FAppBar(title: 'Steps'.tr),
        // body: Column(
        body: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              height: 10,
            ),
            Container(
              margin: EdgeInsets.all(10.0),
              width: 390,
              decoration: new BoxDecoration(
                  color: FColor.borderBg,
                  borderRadius: BorderRadius.circular(50.w),
                  boxShadow: <BoxShadow>[
                    BoxShadow(
                        blurRadius: 10,
                        offset: Offset.zero,
                        color: Colors.black.withOpacity(0)
                    )
                  ]),
              child: Center(
                child: SizedBox(
                  height: 40,
                  child: ListView.builder(
                      physics: const BouncingScrollPhysics(),
                      itemCount: items.length,
                      scrollDirection: Axis.horizontal,
                      padding: EdgeInsets.only(left: 5, right: 5),
                      itemBuilder: (ctx, index) {
                        return GestureDetector(
                          onTap: () {
                            setState(() {
                              current = index;
                              _updateValues();
                            });
                          },
                          child: AnimatedContainer(
                            // padding: EdgeInsets.only(left: 10, right: 10),
                            // transformAlignment: Alignment.center,
                            // alignment: Alignment.center,
                            duration: const Duration(milliseconds: 200),
                            margin: EdgeInsets.only(top: 5, bottom: 5),
                            width: MediaQuery.of(context).size.width/3.24,
                            height: 30,
                            decoration: BoxDecoration(
                                color: current == index
                                    ? FColor.colorBlue108
                                    : FColor.borderBg,
                                borderRadius: BorderRadius.circular(25)
                            ),
                            child: Center(
                              child: Text(
                                  items[index],
                                  style: FStyle.getBTS(12, color: Colors.white)
                              ),
                            ),
                          ),
                        );
                      }),
                ),
              )
            ),
            Padding(
              padding: EdgeInsets.all(20),
              child: current == 0 ? Column(
                mainAxisAlignment: MainAxisAlignment.start,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text("Total", style: FStyle.getHTS(16),),
                  RichText(
                    text: TextSpan(
                        text: "1,149",
                        style: FStyle.getPTS(36),
                        children: <TextSpan>[
                          TextSpan(
                            text: ' steps',
                            style:  FStyle.getHTS(16),
                          ),
                        ]
                    ),
                  ),
                  Text("Today", style: FStyle.getHTS(16),),
                ],
              ) : current == 1 ? Column(
                mainAxisAlignment: MainAxisAlignment.start,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text("Average", style: FStyle.getHTS(16),),
                  RichText(
                    text: TextSpan(
                        text: "3,849",
                        style: FStyle.getPTS(36),
                        children: <TextSpan>[
                          TextSpan(
                            text: ' steps',
                            style:  FStyle.getHTS(16),
                          ),
                        ]
                    ),
                  ),
                  Text("Sep.1 - Sep 7, 2022", style: FStyle.getHTS(16),),
                ],
              ) : Column(
                mainAxisAlignment: MainAxisAlignment.start,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text("Average", style: FStyle.getHTS(16),),
                  RichText(
                    text: TextSpan(
                        text: "9,849",
                        style: FStyle.getPTS(36),
                        children: <TextSpan>[
                          TextSpan(
                            text: ' steps',
                            style:  FStyle.getHTS(16),
                          ),
                        ]
                    ),
                  ),
                  Text("July 31 - Aug 30, 2022", style: FStyle.getHTS(16),),
                ],
              ),
            ),
            Padding(
                padding: EdgeInsets.all(20),
                child: Container(
                  // width: 100.0,
                  child: BarChart(
                    data: _values,
                    height: MediaQuery.of(context).size.height * 0.4,
                    dataToValue: (BarValue value) => value.max,
                    itemOptions: BarItemOptions(
                      padding: const EdgeInsets.symmetric(horizontal: 2.0),
                      minBarWidth: 4.0,
                      // isTargetInclusive: true,
                      color: FColor.colorBlue108,
                      colorForValue: _targetDecoration.getTargetItemColor(),
                    ),
                    backgroundDecorations: [
                      GridDecoration(
                        showVerticalGrid: true,
                        showHorizontalValues: _showValues,
                        showVerticalValues: _showValues,
                        showTopHorizontalValue: _showValues,
                        horizontalAxisStep: 100,
                        verticalAxisStep: 6,
                        textStyle: Theme.of(context).textTheme.caption,
                        gridColor: Colors.grey.withOpacity(0.2),
                      ),
                      _targetDecoration,
                    ],
                    foregroundDecorations: [
                      // SparkLineDecoration(
                      //   lineWidth: 4.0,
                      //   lineColor: Theme.of(context)
                      //       .primaryColor
                      //       .withOpacity(_showLine ? 1.0 : 0.0),
                      //   smoothPoints: _smoothPoints,
                      // ),
                      // TargetLineLegendDecoration(
                      //   legendDescription: 'Target line 👇',
                      //   legendTarget: targetMax,
                      //   legendStyle: Theme.of(context)
                      //       .textTheme
                      //       .overline
                      //       .copyWith(fontSize: 14),
                      //   padding: EdgeInsets.only(top: -8),
                      // ),
                      // BorderDecoration(
                      //   endWithChart: true,
                      //   sidesWidth: Border.symmetric(
                      //       vertical: BorderSide(width: 2.0),
                      //       horizontal: BorderSide(width: 4.0)),
                      //   color: Theme.of(context)
                      //       .colorScheme
                      //       .primaryVariant
                      //       .withOpacity(0.4),
                      // ),
                    ],
                  ),
                )
            ),
            // current == 0 ? FSvgImage(
            //   'assets/icons/pace_day.svg',
            // ) : current == 1 ? FSvgImage(
            //   'assets/icons/pace_week.svg',
            // ) : FSvgImage(
            //   'assets/icons/pace_month.svg',
            // ),
          ],
        ));
  }
}