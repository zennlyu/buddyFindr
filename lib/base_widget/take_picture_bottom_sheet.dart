import 'dart:io';

import 'package:followcat/common/f_color.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:get/get.dart';
import 'package:image_cropper/image_cropper.dart';

class TakePictureBottomSheet {
  Future<String> cropImage(String path) async {
    File? file = await ImageCropper().cropImage(
      sourcePath: path,
      // compressFormat: ImageCompressFormat.jpg,
      compressQuality: 100,
      androidUiSettings: AndroidUiSettings(
          toolbarTitle: 'Cropper',
          toolbarColor: FColor.colorBlue6C7EF4,
          toolbarWidgetColor: Colors.white,
          hideBottomControls:true,
          // initAspectRatio:CropAspectRatioPreset.square,
          initAspectRatio: CropAspectRatioPreset.square,
          lockAspectRatio: true),
      iosUiSettings: IOSUiSettings(
        title: 'Cropper',
      ),
    );
    return file?.path ?? '';
  }

  Future openModalBottomSheet(
      {required BuildContext context,Function? result}) async {
    final _picker = ImagePicker();
    return await showModalBottomSheet(
        context: context,
        builder: (BuildContext context) {
          return Container(
            height: 170.0,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: <Widget>[
                ListTile(
                  title: Text('Photograph'.tr,
                      textAlign: TextAlign.center,
                      style: TextStyle(color: Color(0xff979797))),
                  onTap: () async {
                    XFile? image = await _picker.pickImage(
                        source: ImageSource.camera,
                        maxHeight: 1920,
                        maxWidth: 1080);
                    Navigator.pop(context, image?.path);
                    if (image != null) {
                      result?.call(await cropImage(image.path));
                    }
                  },
                ),
                ListTile(
                  title: Text('Select From Album'.tr,
                      textAlign: TextAlign.center,
                      style: TextStyle(color: Color(0xff979797))),
                  onTap: () async {
                    XFile? image = await _picker.pickImage(
                        source: ImageSource.gallery,
                        maxHeight: 1920,
                        maxWidth: 1080);
                    Navigator.pop(context, image?.path);
                    if (image != null) {
                      result?.call(await cropImage(image.path));
                    }
                  },
                ),
                GestureDetector(
                  onTap: () => Navigator.pop(context),
                  child: Container(
                      height: 50,
                      color: FColor.dividerGray,
                      alignment: Alignment.center,
                      width: MediaQuery.of(context).size.width,
                      child: Text('Cancel'.tr,
                          textAlign: TextAlign.center,
                          style: TextStyle(color: Color(0xff979797)))),
                ),
              ],
            ),
          );
        });
  }
}
