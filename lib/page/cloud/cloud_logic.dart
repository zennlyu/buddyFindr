import 'package:followcat/compat/getx_shim.dart';

class CloudLogic extends GetxController {
  var type = CloudType.free.obs;

  setType(v) {
    type.value = v;
  }
}

enum CloudType { free, renews, life }
