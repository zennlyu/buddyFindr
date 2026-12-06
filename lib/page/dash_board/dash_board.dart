import 'dart:math' as Math;
import 'package:followcat/base_widget/f_image.dart';
import 'package:followcat/page/dash_board/dash_logic.dart';
import 'package:followcat/compat/getx_shim.dart';
import 'package:flutter/material.dart';
import 'package:followcat/base_widget/f_appbar.dart';
import 'package:followcat/common/f_color.dart';
import 'package:followcat/core/event_bus.dart';
import '../../util/event_bus_action.dart';
import 'package:followcat/core/app_log.dart';

class DashBoard extends StatefulWidget {
  final double width;
  final double height;
  final double min;
  final double max;
  final double progress;

  DashBoard({
    Key? key,
    this.width = 180,
    this.height = 180,
    this.min = 0,
    this.max = 100,
    this.progress = 0,
  }) : super(key: key);

  @override
  State<DashBoard> createState() => _DashBoardState();
}

class _DashBoardState extends State<DashBoard> {
  @override
  Widget build(BuildContext context) => GetBuilder<DashBoardLogic>(
        init: DashBoardLogic(),
        builder: (ctrl) => Scaffold(
          appBar: FAppBar(title: "Track Setting"),
          body: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              SizedBox(
                height: 20,
              ),
              Stack(alignment: AlignmentDirectional.center, children: [
                ctrl.item.mode == 0
                    ? FImage(
                        "assets/icons/watch_light1.png",
                        width: 300,
                        height: 300,
                      )
                    : ctrl.item.mode == 1
                        ? FImage(
                            "assets/icons/watch_middle.png",
                            width: 300,
                            height: 300,
                          )
                        : FImage(
                            "assets/icons/watch_high.png",
                            width: 300,
                            height: 300,
                          ),
              ]),
              Text(
                "Tracking updates: every ${ctrl.item.mode == 0 ? "1 day" : ctrl.item.mode == 1 ? "1 hour" : "5 seconds"}",
                style: FStyle.getPTS(20),
                softWrap: true,
                maxLines: 2,
                textAlign: TextAlign.center,
              ),
              SizedBox(
                height: 8,
              ),
              Text(
                "Battery life estimate: ${ctrl.item.mode == 0 ? "30 days" : ctrl.item.mode == 1 ? "7 days" : "2 days"}",
                style: FStyle.getPTS(20),
                softWrap: true,
                maxLines: 2,
                textAlign: TextAlign.center,
              ),
              Center(
                child: Container(
                  // margin:  EdgeInsets.all(100),
                  margin: EdgeInsets.only(
                      left: 100, right: 100, bottom: 100, top: 30),
                  padding: EdgeInsets.only(top: 25, bottom: 25),
                  decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular((25)),
                      boxShadow: <BoxShadow>[
                        BoxShadow(
                            blurRadius: 10,
                            offset: Offset.zero,
                            color: Colors.grey.withValues(alpha: 0.1))
                      ]),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      InkWell(
                        child: Icon(Icons.remove),
                        onTap: () {
                          setState(() {
                            if (ctrl.item.mode! <= 2 && ctrl.item.mode! >= 1) {
                              ctrl.item.mode = ctrl.item.mode! - 1;
                              ctrl.setMode(ctrl.item, ctrl.item.mode!);
                            }
                          });
                          eventBus.fire(UpdateFrequencyEvent());
                          AppLog.d("eventBusUpdateFrequencyEvent started");
                        },
                      ),
                      InkWell(
                        child: Icon(Icons.add),
                        onTap: () {
                          setState(() {
                            if (ctrl.item.mode! <= 1 && ctrl.item.mode! >= 0) {
                              ctrl.item.mode = ctrl.item.mode! + 1;
                            }
                            ctrl.setMode(ctrl.item, ctrl.item.mode!);
                            eventBus.fire(UpdateFrequencyEvent());
                            AppLog.d("eventBusUpdateFrequencyEvent started");
                          });
                        },
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      );
}

class _DashBoardPainter extends CustomPainter {
  Paint _paint = Paint();
  late double _strokeSize;
  double get _margin => _strokeSize / 2;
  num progress = 0;
  late num min;
  late num max;

  _DashBoardPainter(double strokeSize, this.progress)
      : max = 100,
        min = 0 {
    this._strokeSize = strokeSize;
    if (progress < min) progress = 0;
    if (progress > max) progress = max;
    if (min <= 0) min = 0;
    if (max <= min) max = 100;
  }

  @override
  void paint(Canvas canvas, Size size) {
    num radius = size.width / 2;
    num cx = radius;
    num cy = radius;
    _drawProgressArc(canvas, size);
    // _drawArcProgressPoint(canvas, cx, cy, radius);
    // _drawArcPointLine(canvas, cx, cy, radius);
  }

  void _drawProgressArc(Canvas canvas, Size size) {
    _paint
      ..isAntiAlias = true
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = 25
      ..shader = LinearGradient(
        colors: <Color>[
          // Colors.pinkAccent,
          // Colors.deepPurpleAccent,
          // Colors.red
          Colors.green,
          Colors.yellow,
          Colors.orange,
          Colors.deepOrange,
          Colors.red
          //add more color here.
        ],
      ).createShader(Rect.fromLTWH(0.0, 0.0, 200.0, 100.0));
    canvas.drawArc(
        Rect.fromLTWH(_margin, _margin, size.width - _strokeSize,
            size.height - _strokeSize),
        _toRadius(136),
        _toRadius(270),
        false,
        _paint);

    _paint
      ..color = Colors.cyan
      ..strokeWidth = _strokeSize - 1;
    canvas.drawArc(
        Rect.fromLTWH(_margin + 1, _margin + 1, size.width - _strokeSize - 2,
            size.height - _strokeSize - 2),
        _toRadius(120),
        progress * _toRadius(300 / (max - min)),
        false,
        _paint);
  }

  double _toRadius(num degree) => degree * Math.pi / 180;

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}
