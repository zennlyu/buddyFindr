import 'dart:async';

import 'package:followcat/compat/getx_shim.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

import '../../model/Lost_pet_deatil_info.dart';
import '../../network/composer/f_composer.dart';
import '../../network/composer/f_request_callback.dart';
import '../../network/service/f_service.dart';
import '../../util/f_util.dart';

class CatLostDetailLogic extends GetxController {
  var petCatType = true.obs;
  var lostPetInfo = LostPet().obs;
  var lostPetInfoLostTs = 0.obs;
  var place = "".obs;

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
    // TODO: implement onInit
    String petId = Get.arguments['petId'];
    getData(petId);
    super.onInit();
  }

  @override
  void dispose() {
    super.dispose();
  }

  getData(String petID) async {
    Map data =
        await FComposer.compose(FService.getLost(petID), FRequestCallback(
            // onSuccess: (data) async {},
            parse: (data) {
      return data;
    }));
    lostPetInfo.value =
        LostPet.fromJson(Map<String, dynamic>.from(data!)) ?? LostPet();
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
