class BlufiResultInfo {
  String key;
  dynamic value;
  String address;

  BlufiResultInfo({this.key, this.value, this.address});

  BlufiResultInfo.fromJson(Map<String, dynamic> json) {
    key = json['key'];
    value = json['value'];
    address = json['address'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['key'] = this.key;
    data['value'] = this.value;
    data['address'] = this.address;
    return data;
  }
}

class BlufiKey{
  static const String scanResult = 'ble_scan_result';//扫描结果
  static const String stopResult = 'stop_scan_ble';//停止扫描结果
  static const String peripheralConnect = 'peripheral_connect';//链接蓝牙

  static const String deviceStatus = 'device_status';//wifi链接第一步
  static const String deviceWifiConnect = 'device_wifi_connect';//wifi链接第二步

  static const String postCustomData = 'post_custom_data';//发起自定义结果
  static const String receiveDeviceCustomData = 'receive_device_custom_data';//自定义返回结果
  static const String receiveErrorCode = 'receive_error_code';//自定义返回失败
}