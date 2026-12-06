import 'dart:math';

import 'package:followcat/base_widget/f_appbar.dart';
import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:followcat/compat/getx_shim.dart';

import '../../common/f_color.dart';

class SettingPacePage extends StatefulWidget {
  const SettingPacePage({super.key});

  @override
  _SettingPacePage createState() => _SettingPacePage();
}

class _SettingPacePage extends State<SettingPacePage> {
  List<String> items = ["Day", "Week", "Month"];
  int current = 0;
  final List<double> _values = <double>[
    30 * 4 + Random().nextDouble() * 30 * 9,
    30 * 4 + Random().nextDouble() * 30 * 9,
    30 * 4 + Random().nextDouble() * 30 * 9,
    30 * 4 + Random().nextDouble() * 30 * 9,
    30 * 4 + Random().nextDouble() * 30 * 9,
    30 * 4 + Random().nextDouble() * 30 * 9,
    30 * 4 + Random().nextDouble() * 30 * 9,
    30 * 4 + Random().nextDouble() * 30 * 9,
    30 * 4 + Random().nextDouble() * 30 * 9,
    30 * 4 + Random().nextDouble() * 30 * 9,
    30 * 4 + Random().nextDouble() * 30 * 9,
    30 * 4 + Random().nextDouble() * 30 * 9,
    30 * 4 + Random().nextDouble() * 30 * 9,
    30 * 4 + Random().nextDouble() * 30 * 9,
    30 * 4 + Random().nextDouble() * 30 * 9,
    30 * 4 + Random().nextDouble() * 30 * 9,
    30 * 4 + Random().nextDouble() * 30 * 9,
    30 * 4 + Random().nextDouble() * 30 * 9,
    30 * 4 + Random().nextDouble() * 30 * 9,
    30 * 4 + Random().nextDouble() * 30 * 9,
    30 * 4 + Random().nextDouble() * 30 * 9,
    30 * 4 + Random().nextDouble() * 30 * 9,
    30 * 4 + Random().nextDouble() * 30 * 9,
    30 * 4 + Random().nextDouble() * 30 * 9,
  ];

  double targetMax = 100;
  double targetMin = 90;
  final bool _showValues = true;
  int minItems = 7;

  void _updateValues() {
    final Random _rand = Random();
    final double _difference = _rand.nextDouble() * 10;
    targetMax = 5 +
        ((_rand.nextDouble() * _difference * 0.75) - (_difference * 0.25))
            .roundToDouble();
    _values.clear();
    _values.addAll(List.generate(minItems, (index) {
      return targetMax * 4 + _rand.nextDouble() * targetMax * 90;
    }));
    targetMin = targetMax - ((_rand.nextDouble() * 3) + (targetMax * 0.2));
  }

  @override
  Widget build(BuildContext context) {
    final double maxY = _values.reduce(max) + 20;

    return Scaffold(
        backgroundColor: FColor.white,
        appBar: FAppBar(title: 'Steps'.tr),
        body: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 10),
            Container(
                margin: const EdgeInsets.all(10.0),
                width: 390,
                decoration: BoxDecoration(
                    color: FColor.borderBg,
                    borderRadius: BorderRadius.circular(50.w),
                    boxShadow: <BoxShadow>[
                      BoxShadow(
                          blurRadius: 10,
                          offset: Offset.zero,
                          color: FColor.black.withValues(alpha: 0))
                    ]),
                child: Center(
                  child: SizedBox(
                    height: 40,
                    child: ListView.builder(
                        physics: const BouncingScrollPhysics(),
                        itemCount: items.length,
                        scrollDirection: Axis.horizontal,
                        padding: const EdgeInsets.only(left: 5, right: 5),
                        itemBuilder: (ctx, index) {
                          return GestureDetector(
                            onTap: () {
                              setState(() {
                                current = index;
                                _updateValues();
                              });
                            },
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 200),
                              margin: const EdgeInsets.only(top: 5, bottom: 5),
                              width: MediaQuery.of(context).size.width / 3.24,
                              height: 30,
                              decoration: BoxDecoration(
                                  color: current == index
                                      ? FColor.colorBlue108
                                      : FColor.borderBg,
                                  borderRadius: BorderRadius.circular(25)),
                              child: Center(
                                child: Text(items[index],
                                    style:
                                        FStyle.getBTS(12, color: FColor.white)),
                              ),
                            ),
                          );
                        }),
                  ),
                )),
            Padding(
              padding: const EdgeInsets.all(20),
              child: current == 0
                  ? Column(
                      mainAxisAlignment: MainAxisAlignment.start,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text("Total", style: FStyle.getHTS(16)),
                        RichText(
                          text: TextSpan(
                              text: "1,149",
                              style: FStyle.getPTS(36),
                              children: <TextSpan>[
                                TextSpan(
                                    text: ' steps', style: FStyle.getHTS(16)),
                              ]),
                        ),
                        Text("Today", style: FStyle.getHTS(16)),
                      ],
                    )
                  : current == 1
                      ? Column(
                          mainAxisAlignment: MainAxisAlignment.start,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text("Average", style: FStyle.getHTS(16)),
                            RichText(
                              text: TextSpan(
                                  text: "3,849",
                                  style: FStyle.getPTS(36),
                                  children: <TextSpan>[
                                    TextSpan(
                                        text: ' steps',
                                        style: FStyle.getHTS(16)),
                                  ]),
                            ),
                            Text("Sep.1 - Sep 7, 2022",
                                style: FStyle.getHTS(16)),
                          ],
                        )
                      : Column(
                          mainAxisAlignment: MainAxisAlignment.start,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text("Average", style: FStyle.getHTS(16)),
                            RichText(
                              text: TextSpan(
                                  text: "9,849",
                                  style: FStyle.getPTS(36),
                                  children: <TextSpan>[
                                    TextSpan(
                                        text: ' steps',
                                        style: FStyle.getHTS(16)),
                                  ]),
                            ),
                            Text("July 31 - Aug 30, 2022",
                                style: FStyle.getHTS(16)),
                          ],
                        ),
            ),
            Padding(
                padding: const EdgeInsets.all(20),
                child: SizedBox(
                  height: MediaQuery.of(context).size.height * 0.4,
                  child: BarChart(
                    BarChartData(
                      alignment: BarChartAlignment.spaceAround,
                      maxY: maxY,
                      barTouchData: BarTouchData(enabled: false),
                      titlesData: FlTitlesData(
                        show: true,
                        bottomTitles: AxisTitles(
                          sideTitles: SideTitles(
                            showTitles: _showValues,
                            reservedSize: 22,
                          ),
                        ),
                        leftTitles: AxisTitles(
                          sideTitles: SideTitles(
                            showTitles: _showValues,
                            reservedSize: 40,
                            interval: 100,
                            getTitlesWidget: (value, meta) => Text(
                              value.toInt().toString(),
                              style: Theme.of(context).textTheme.bodySmall,
                            ),
                          ),
                        ),
                        topTitles: const AxisTitles(
                          sideTitles: SideTitles(showTitles: false),
                        ),
                        rightTitles: const AxisTitles(
                          sideTitles: SideTitles(showTitles: false),
                        ),
                      ),
                      gridData: FlGridData(
                        show: true,
                        drawVerticalLine: true,
                        horizontalInterval: 100,
                        getDrawingHorizontalLine: (value) => FlLine(
                          color: Colors.grey.withValues(alpha: 0.2),
                          strokeWidth: 1,
                        ),
                        getDrawingVerticalLine: (value) => FlLine(
                          color: Colors.grey.withValues(alpha: 0.2),
                          strokeWidth: 1,
                        ),
                      ),
                      borderData: FlBorderData(show: false),
                      barGroups: _values.asMap().entries.map((entry) {
                        final idx = entry.key;
                        final value = entry.value;
                        final isOverTarget = value > targetMax;
                        return BarChartGroupData(
                          x: idx,
                          barRods: [
                            BarChartRodData(
                              toY: value,
                              color: isOverTarget
                                  ? Theme.of(context).colorScheme.error
                                  : FColor.colorBlue108,
                              width: 4,
                              borderRadius: BorderRadius.zero,
                            ),
                          ],
                        );
                      }).toList(),
                      extraLinesData: ExtraLinesData(
                        horizontalLines: [
                          HorizontalLine(
                            y: targetMax,
                            color: Theme.of(context).colorScheme.error,
                            strokeWidth: 2,
                            label: HorizontalLineLabel(
                              show: true,
                              style: TextStyle(
                                color: Theme.of(context).colorScheme.error,
                                fontSize: 10,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                )),
          ],
        ));
  }
}
