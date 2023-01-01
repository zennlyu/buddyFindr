import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';

class HotspotSocketManager{
  static HotspotSocketManager _instance;
  factory HotspotSocketManager() {
    if (_instance == null) {
      _instance = HotspotSocketManager._();
    }
    return _instance;
  }

  HotspotSocketManager._() : super();
  RawDatagramSocket udpSocket;
  Timer timer;
  init()async{
    udpSocket = await RawDatagramSocket.bind(InternetAddress.anyIPv4, 8080);
    udpSocket.broadcastEnabled = true;
    udpSocket.listen((e) {
      Datagram dg = udpSocket.receive();
      if (dg != null) {
        String receivedData = String.fromCharCodes(dg.data);
        print(
            "接收--> address: ${dg.address} , port: ${dg.port} , receivedData: $receivedData , CharCodes: ${dg.data}");
        if(receivedData.contains('AT')){
          print('热点：有数据获取到');
          timer?.cancel();
          timer = null;
        } else if (!receivedData.contains("AT") || receivedData.length > 100) {}
      }
    });
  }

  connect(){
    timer  =  Timer.periodic(Duration(seconds: 5), (timer) async{
        sendUDPPacket();
    });
  }

  void sendUDPPacket() {
    String myAddress = '255.255.255.255';
    int myPort = 8080;
    String command = 'AT+GMR?';
    List<int> data = utf8.encode(command);
    InternetAddress internetAddress =
        InternetAddress.tryParse(myAddress) ?? InternetAddress.anyIPv4;
    udpSocket.send(data, internetAddress, myPort);
    if (kDebugMode) {
      print(
          "发送--> address: ${udpSocket.address.address} , port: ${udpSocket.port} , command: $command");
    }
  }
}