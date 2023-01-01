import 'package:get/get.dart';

class CloudLogic extends GetxController {
 var type = CloudType.free.obs;

 setType(v){
   type.value = v;
 }
}
enum CloudType{
  free,
  renews,
  life
}