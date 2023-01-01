import 'package:followcat/common/f_color.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

class TakePictureOrVideoBottomSheet {
  static Future openModalBottomSheet(
      {@required BuildContext context, Function result}) async {
    final _picker = ImagePicker();

    return await showModalBottomSheet(

        context: context,
        builder: (BuildContext context) {
          return Container(
            height: 240.0,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: <Widget>[
                ListTile(
                  title: Text('录制',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: Color(0xff979797))),
                  onTap: () async {
                    PickedFile image = await _picker.getVideo(
                        source: ImageSource.camera,
                        maxDuration: Duration(seconds: 30));
                    result(image?.path, VoucherType.video);

                    Navigator.pop(context);
                  },
                ),
                ListTile(
                  title: Text('拍照',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: Color(0xff979797))),
                  onTap: () async {
                    PickedFile image = await _picker.getImage(
                        source: ImageSource.camera,
                        maxHeight: 1920,
                        maxWidth: 1080);
                    result(image?.path, VoucherType.image);

                    Navigator.pop(context, image?.path);
                  },
                ),
                ListTile(
                  title: Text('从相册选择',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: Color(0xff979797))),
                  onTap: () async {
                    PickedFile image = await _picker.getImage(
                        source: ImageSource.gallery,
                        maxHeight: 1920,
                        maxWidth: 1080);
                    result(image?.path, VoucherType.image);

                    Navigator.pop(context, image?.path);
                  },
                ),
                GestureDetector(
                  onTap: () => Navigator.pop(context),
                  child: Container(
                      height: 50,
                      color: FColor.dividerGray,
                      alignment: Alignment.center,
                      width: MediaQuery.of(context).size.width,
                      child: Text('取消',
                          textAlign: TextAlign.center,
                          style: TextStyle(color: Color(0xff979797)))),

                ),
              ],
            ),
          );
        });
  }
}

enum VoucherType {

  image,
  video,
}
