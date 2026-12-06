import 'dart:async';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:flutter/material.dart';
import 'package:geocoding/geocoding.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:map_picker/map_picker.dart';
import 'package:followcat/base_widget/button_widget.dart';
import '../../common/f_color.dart';
import '../../base_widget/border_widget.dart';
import 'package:followcat/core/app_log.dart';

class LocationSelectedPage extends StatefulWidget {
  const LocationSelectedPage({Key? key}) : super(key: key);

  @override
  _LocationSelectedPageState createState() => _LocationSelectedPageState();
}

class _LocationSelectedPageState extends State<LocationSelectedPage> {
  final _controller = Completer<GoogleMapController>();
  MapPickerController mapPickerController = MapPickerController();

  CameraPosition cameraPosition = const CameraPosition(
    target: LatLng(22.75398559, 113.9257981),
    zoom: 14.4746,
  );

  var textController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        alignment: Alignment.topCenter,
        children: [
          MapPicker(
            // pass icon widget
            iconWidget: SvgPicture.asset(
              "assets/icons/location_icon.svg",
              height: 45,
            ),
            //add map picker controller
            mapPickerController: mapPickerController,
            child: GoogleMap(
              myLocationEnabled: true,
              zoomControlsEnabled: false,
              // hide location button
              myLocationButtonEnabled: false,
              mapType: MapType.normal,
              //  camera position
              initialCameraPosition: cameraPosition,
              onMapCreated: (GoogleMapController controller) {
                controller.setMapStyle(FStyle.mapStyle);
                _controller.complete(controller);
              },
              onCameraMoveStarted: () {
                // notify map is moving
                mapPickerController.mapMoving?.call();
                textController.text = "checking ...";
              },
              onCameraMove: (cameraPosition) {
                this.cameraPosition = cameraPosition;
              },
              onCameraIdle: () async {
                // notify map stopped moving
                mapPickerController.mapFinishedMoving?.call();
                //get address name from camera position
                List<Placemark> placemarks = await placemarkFromCoordinates(
                    cameraPosition.target.latitude,
                    cameraPosition.target.longitude,
                    localeIdentifier: "en");

                // update the ui with the address
                textController.text =
                    '${placemarks.first.name}, ${placemarks.first.administrativeArea}';
              },
            ),
          ),
          Positioned(
              top: MediaQuery.of(context).viewPadding.top + 20,
              width: MediaQuery.of(context).size.width - 50,
              child: BorderWidget(
                margin: EdgeInsets.zero,
                height: 40,
                decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(20),
                    color: FColor.borderBg),
                child: TextFormField(
                  maxLines: 3,
                  textAlign: TextAlign.center,
                  readOnly: true,
                  style: FStyle.getBTS(14),
                  decoration: const InputDecoration(
                    border: InputBorder.none,
                    focusedBorder: InputBorder.none,
                    enabledBorder: InputBorder.none,
                    contentPadding:
                        EdgeInsets.only(bottom: 10, left: 15, top: 10),
                  ),
                  controller: textController,
                ),
              )),
          Positioned(
            bottom: 24,
            left: 24,
            right: 24,
            child: ButtonWidget(
              color: FColor.colorBlue6C8AF4,
              radius: 20,
              margin: const EdgeInsets.only(left: 36, right: 36, bottom: 8),
              title: 'Set Location',
              onTap: () {
                AppLog.d(
                    "Location ${cameraPosition.target.latitude} ${cameraPosition.target.longitude}");
                Navigator.of(context).pop({
                  'lat': "${cameraPosition.target.latitude}",
                  'lon': "${cameraPosition.target.longitude}",
                  "address": "${textController.text}",
                });
                AppLog.d("Address: ${textController.text}");
              },
            ),

            // SizedBox(
            //   height: 50,
            //   child: TextButton(
            //     child: const Text(
            //       "Submit",
            //       style: TextStyle(
            //         fontWeight: FontWeight.w400,
            //         fontStyle: FontStyle.normal,
            //         color: Color(0xFFFFFFFF),
            //         fontSize: 19,
            //         // height: 19/19,
            //       ),
            //     ),
            //     onPressed: () {
            //
            //     },
            //     style: ButtonStyle(
            //       backgroundColor:
            //       MaterialStateProperty.all<Color>(const Color(0xFFA3080C)),
            //       shape: MaterialStateProperty.all<RoundedRectangleBorder>(
            //         RoundedRectangleBorder(
            //           borderRadius: BorderRadius.circular(15.0),
            //         ),
            //       ),
            //     ),
            //   ),
            // ),
          )
        ],
      ),
    );
  }
}
