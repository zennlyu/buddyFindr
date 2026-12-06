import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:followcat/data/app_controller.dart';
import 'package:followcat/util/nav.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

import '../../model/lost_pet_detail_info.dart';
import '../../network/composer/f_composer.dart';
import '../../network/composer/f_request_callback.dart';
import '../../network/service/f_service.dart';
import '../../util/f_util.dart';

class CatLostDetailLogic extends AppController {
  final ValueNotifier<bool> petCatType = ValueNotifier<bool>(true);
  final ValueNotifier<LostPet> lostPetInfo = ValueNotifier<LostPet>(LostPet());
  final ValueNotifier<int> lostPetInfoLostTs = ValueNotifier<int>(0);
  final ValueNotifier<String> place = ValueNotifier<String>('');

  @override
  void dispose() {
    petCatType.dispose();
    lostPetInfo.dispose();
    lostPetInfoLostTs.dispose();
    place.dispose();
    super.dispose();
  }

  CameraPosition cameraPosition = const CameraPosition(
    target: LatLng(22.75398559, 113.9257981),
    zoom: 14.4746,
  );

  Completer<GoogleMapController> gMapCtrl = Completer();

  changPetType() {
    petCatType.value = !petCatType.value;
  }

  @override
  void onInit() {
    final args = Nav.arguments;
    String petId = args is Map ? (args['petId'] ?? '') : '';
    getData(petId);
    super.onInit();
  }

  getData(String petID) async {
    Map data =
        await FComposer.compose(FService.getLost(petID), FRequestCallback(
            // onSuccess: (data) async {},
            parse: (data) {
      return data;
    }));
    lostPetInfo.value = LostPet.fromJson(Map<String, dynamic>.from(data));
    double la = double.parse(lostPetInfo.value.la ?? "0.0");
    double lo = double.parse(lostPetInfo.value.lo ?? "0.0");
    lostPetInfoLostTs.value =
        (double.parse(lostPetInfo.value.lostTs!) * 1000).toInt();
    place.value = await FUtil.addressGeocoder(la, lo);
    final GoogleMapController mapCtrl = await gMapCtrl.future;
    mapCtrl.animateCamera(
      CameraUpdate.newCameraPosition(CameraPosition(
        target: LatLng(la, lo),
        zoom: 14.4746,
      )),
    );
  }
}
