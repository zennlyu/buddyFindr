import 'package:followcat/base_widget/f_tips.dart';
import 'package:followcat/data/base_data.dart';
import 'package:followcat/data/user_data.dart';
import 'package:followcat/model/collar_info.dart';
import 'package:followcat/model/pet_info.dart';
import 'package:followcat/network/composer/f_composer.dart';
import 'package:followcat/network/composer/f_request_callback.dart';
import 'package:followcat/network/service/f_service.dart';
import 'package:followcat/util/event_bus_action.dart';
import 'package:followcat/util/f_util.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../main.dart';

class SettingCellularLogic extends GetxController {
  var petId = Get.arguments;
  var name = ''.obs;
  var birthday = ''.obs;
  var gender = ''.obs;
  var breeds = ''.obs;
  var weight = ''.obs;
  var status = ''.obs;
  var weightCompany = ''.obs;
  var url = ''.obs;
}

