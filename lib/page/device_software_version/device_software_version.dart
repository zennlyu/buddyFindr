import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:followcat/base_widget/f_appbar.dart';
import 'package:followcat/base_widget/pulse_loading.dart';
import 'package:followcat/common/f_color.dart';
import 'package:followcat/model/collar_info.dart';
import 'package:followcat/compat/getx_shim.dart';
import 'device_software_version_logic.dart';

class DeviceSoftwareVersionPage extends StatefulWidget {
  const DeviceSoftwareVersionPage({super.key});

  @override
  State<DeviceSoftwareVersionPage> createState() =>
      _DeviceSoftwareVersionPageState();
}

class _DeviceSoftwareVersionPageState extends State<DeviceSoftwareVersionPage> {
  bool visible = false;
  CollarInfo item = Get.arguments;

  @override
  void initState() {
    super.initState();
    Future.delayed(const Duration(milliseconds: 1500), () {
      setState(() {
        visible = true;
      });
    });
  }

  @override
  Widget build(context) {
    return GetBuilder(
        init: DeviceSoftwareVersionLogic(),
        builder: (ctrl) => Scaffold(
            appBar: const FAppBar(
              title: 'Name',
            ),
            backgroundColor: FColor.white,
            // appBar: FAppBar(title: 'Account Security'.tr),
            body: visible == false
                ? Center(
                    child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      SizedBox(
                        width: MediaQuery.of(context).size.width / 2,
                        height: MediaQuery.of(context).size.height / 7,
                        child: const BallCirclePulseLoading(
                          ballStyle: BallStyle(
                            size: 10,
                            color: FColor.colorBlue108,
                            ballType: BallType.solid,
                          ),
                        ),
                      ),
                      Text(
                        "Checking for update",
                        style: FStyle.getHTS(15),
                      ),
                    ],
                  ))
                : Center(
                    child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Text(
                        "V.${item.version}",
                        style: FStyle.getBTS(32),
                      ),
                      const SizedBox(
                        height: 20,
                      ),
                      SizedBox(
                        width: MediaQuery.of(context).size.width / 2.5,
                        child: Text(
                          "followcat software version is up to date",
                          style: FStyle.getHTS(15),
                          textAlign: TextAlign.center,
                        ),
                      )
                    ],
                  ))));
  }
}
