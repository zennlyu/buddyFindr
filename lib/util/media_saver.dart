// ============================================================================
// media_saver.dart — download an image and save it to the device gallery
// ============================================================================
// This is presentation/media glue (loading indicator + success/failure toast),
// so it lives outside the transport layer. FService only exposes HTTP calls.

import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:followcat/base_widget/f_tips.dart';
import 'package:followcat/compat/getx_shim.dart';
import 'package:followcat/network/service/f_service_client.dart';
import 'package:followcat/util/f_util.dart';
import 'package:image_gallery_saver/image_gallery_saver.dart';

class MediaSaver {
  MediaSaver._();

  static Future<void> saveImageToGallery(String url) async {
    if (FUtil.isEmptyString(url)) return;
    final resolved = FUtil.getUrl(url);
    final name = resolved.substring(resolved.lastIndexOf('/') + 1);
    FLoading.show();
    try {
      final response = await FServiceClient().dio.get<List<int>>(resolved,
          options: Options(responseType: ResponseType.bytes));
      final result = await ImageGallerySaver.saveImage(
        Uint8List.fromList(response.data ?? const <int>[]),
        quality: 60,
        name: name,
      );
      FTips.toast((result == true ? 'Save Success' : 'Save Error').tr);
    } catch (_) {
      FTips.toast('Save Error'.tr);
    } finally {
      FLoading.dismiss();
    }
  }
}
