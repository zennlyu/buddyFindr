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

  const DashBoard({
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
          appBar: const FAppBar(title: "Track Setting"),
          body: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              const SizedBox(
                height: 20,
              ),
              Stack(alignment: AlignmentDirectional.center, children: [
                ctrl.item.mode == 0
                    ? const FImage(
                        "assets/icons/watch_light1.png",
                        width: 300,
                        height: 300,
                      )
                    : ctrl.item.mode == 1
                        ? const FImage(
                            "assets/icons/watch_middle.png",
                            width: 300,
                            height: 300,
                          )
                        : const FImage(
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
              const SizedBox(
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
                  margin: const EdgeInsets.only(
                      left: 100, right: 100, bottom: 100, top: 30),
                  padding: const EdgeInsets.only(top: 25, bottom: 25),
                  decoration: BoxDecoration(
                      color: FColor.white,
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
                        child: const Icon(Icons.remove),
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
                        child: const Icon(Icons.add),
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
