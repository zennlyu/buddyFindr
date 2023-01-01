import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:followcat/base_widget/tip_dialog/tip_dialog.dart';
import 'package:followcat/data/base_data.dart';
import 'package:followcat/data/user_data.dart';
import 'package:followcat/model/chat_info.dart';
import 'package:followcat/model/collar_info.dart';
import 'package:followcat/network/service/f_service_config.dart';
import 'package:get/get.dart';
import '../main.dart';
import '../model/pet_info.dart';
import 'event_bus_action.dart';

enum StatusEnum { connect, connecting, close, closing }

//聊天
class WebSocketManager {
  static WebSocketManager _singleton;
  static const String handshake = 'handshake';
  static const String sendMsg = 'send_msg';
  static const String pushMsg = 'push_msg';
  static const String getDialog = 'get_dialog';
  static const String getChatList = 'get_chat_list';
  static const String sendSwitchPet = 'switch_pet';
  static const String pushUnreadFlag = 'push_unread_flag';
  static const String getUnreadFlag = 'get_unread_flag';

  bool isOut = true;

  Timer timer;
  WebSocket webSocket;

  factory WebSocketManager() {
    return _singleton;
  }

  StreamController<StatusEnum> socketStatusController =
      StreamController<StatusEnum>();

  WebSocketManager._();

  static void init() async {
    if (_singleton == null) {
      _singleton = WebSocketManager._();
    }
  }

  StatusEnum isConnect = StatusEnum.close; //默认为未连接

  Future connect() async {
    isOut = false;
    if (isConnect == StatusEnum.close) {
      print('聊天：开始链接');
      isConnect = StatusEnum.connecting;
      socketStatusController.add(StatusEnum.connecting);
      try {
        webSocket =
            await WebSocket.connect("ws://${FServiceConfig.host}/v1/chat/ws");
      } catch (e) {
        if (timer == null) {
          timer = Timer.periodic(Duration(seconds: 5), (timer) async {
            _onDone();
          });
        }
      }
      isConnect = StatusEnum.connect;
      webSocket.listen(_onReceive, onDone: () {
        print('聊天：连接关闭时响应');
        _onDone();
      }, onError: (error) {
        print('聊天：发生错误');
        _onDone();
      }, cancelOnError: true);
      send({
        "cmd": "handshake",
        "access_token": UserData().userToken.accessToken
      });
      socketStatusController.add(StatusEnum.connect);
      return true;
    }
  }

  //切换宠物
  void switchPet(String petID) {
    send({"cmd": sendSwitchPet, "pet_id": petID});
  }

  //获取未读消息
  void getUnreadFlagMsg() {
    List petIDs = UserData().petInfoList.map((e) => e.petId).toList();
    send({"cmd": getUnreadFlag, "pet_id": petIDs});
  }

  void _onReceive(rData) {
    print("聊天：收到服务器数据:" + rData);
    if (rData == null) {
      return;
    }
    Map<String, dynamic> data = json.decode(rData);
    switch (data['cmd']) {
      case handshake:
        if (data['code'] != 0) {
          //服务端主动断链 需重连
          if (timer == null) {
            timer = Timer.periodic(Duration(seconds: 60), (timer) async {
              _onDone();
            });
          }
        } else {
          //握手成功 切换宠物
          switchPet(UserData().defaultPetInfo.petId);
          getUnreadFlagMsg();
          timer?.cancel();
          timer = null;
        }
        break;
      case sendMsg:
        if (data['code'] == 0) {
          //发送成功
          eventBus.fire(SentMsgResultEvent(result: true, data: data['data']));
        } else {
          eventBus.fire(SentMsgResultEvent(result: false));
        }
        break;
      case pushMsg:
        if (data['list'] != null) {
          List<ChatInfo> list = ChatInfo.listFromJson(data['list']);
          BaseData().setHaveCatChat(true);
          eventBus.fire(GetMsgEvent(chatList: list));
        }
        break;
      case getDialog:
        if (data['data'] != null) {
          List<ChatInfo> list = ChatInfo.listFromJson(data['data']['list']);
          eventBus.fire(GetMsgEvent(chatList: list));
        }
        break;
      case getChatList:
        if (data['data'] != null) {
          List<ChatInfo> list = ChatInfo.listFromJson(data['data']['list']);
          eventBus.fire(GetChatListEvent(chatList: list));
        }
        break;
      case sendSwitchPet:
        if (data['code'] == 0) {
          //宠物切换成功
          eventBus.fire(SwitchPetChatEvent());
        }
        break;
      case getUnreadFlag:
        if (data['code'] == 0) {
          List getUnreadFlag = data['data']['list'];
          for (Map map in getUnreadFlag) {
            String petId = map['pet_id'];
            bool unred = map['unread_flag'];
            for (PetInfo petInfo in UserData().petInfoList) {
              if (petInfo.petId == petId) {
                petInfo.redDot = unred;
              }
            }
          }
        }
        break;
      case pushUnreadFlag:
        if (data['pet_id'] != null) {
          String petId = data['pet_id'];
          bool unred = data['unread_flag'];
          for (PetInfo petInfo in UserData().petInfoList) {
            if (petInfo.petId == petId) {
              petInfo.redDot = unred;
            }
          }
        }
        break;
    }
  }

  _onDone() async {
    if (!isOut) {
      await disconnect();
      await connect();
    }
    return;
  }

  Future disconnect({bool out = false}) async {
    isOut = out;
    if (isConnect == StatusEnum.connect || isOut) {
      isConnect = StatusEnum.closing;
      socketStatusController.add(StatusEnum.closing);
      await webSocket.close();
      isConnect = StatusEnum.close;
      socketStatusController.add(StatusEnum.close);
    }
  }

  send(data) async {
    if (isConnect != StatusEnum.connect) {
      print('聊天：用户发送断开重连 $data');
      await _onDone();
    }
    print('聊天：发送数据$data');
    webSocket.add(json.encode(data));
  }

  void printStatus() {
    if (isConnect == StatusEnum.connect) {
      print("websocket 已连接");
    } else if (isConnect == StatusEnum.connecting) {
      print("websocket 连接中");
    } else if (isConnect == StatusEnum.close) {
      print("websocket 已关闭");
    } else if (isConnect == StatusEnum.closing) {
      print("websocket 关闭中");
    }
  }

  void dispose() {
    socketStatusController.close();
    socketStatusController = null;
  }
}

//硬件
class CollarWebSocketManager {
  static CollarWebSocketManager _singleton;
  static const String handshake = 'handshake';
  static const String sendMsg = 'send_msg';
  static const String pushMsg = 'push_msg';

  // 设备操作码：
  // 1: 更新工作模式
  // 3: 开关蜂鸣器
  // 4: 升级
  // 5: 查询电量
  // 6: 连接WiFi
  // 7: 复位
  // 1001: 设备注册
  // 1002: 电量通知
  // 1003: 设备硬件自检异常
  // 1004: 设备网络变更，msg字段为网络连接方式, "1": wifi, "2": 4g
  // 1006 :设备上下线
  static const String cmd1001 = '1001';
  static const String cmd1002 = '1002';
  static const String cmd1003 = '1003';
  static const String cmd1004 = '1004';
  static const String cmd1006 = '1006';

  static const String cmd7 = '7';
  bool isOut = true;

  Timer timer;

  WebSocket webSocket;

  factory CollarWebSocketManager() {
    return _singleton;
  }

  StreamController<StatusEnum> socketStatusController =
      StreamController<StatusEnum>();

  CollarWebSocketManager._();

  static void init() async {
    if (_singleton == null) {
      _singleton = CollarWebSocketManager._();
    }
  }

  StatusEnum isConnect = StatusEnum.close; //默认为未连接

  Future connect() async {
    isOut = false;
    if (isConnect == StatusEnum.close) {
      print('硬件：开始链接');
      isConnect = StatusEnum.connecting;
      socketStatusController.add(StatusEnum.connecting);
      try {
        webSocket =
            await WebSocket.connect("ws://${FServiceConfig.host}/v1/notify/ws");
      } catch (e) {
        if (timer == null) {
          timer = Timer.periodic(Duration(seconds: 60), (timer) async {
            _onDone();
          });
        }
      }

      isConnect = StatusEnum.connect;

      webSocket.listen(_onReceive, onDone: () {
        print('硬件：连接关闭时响应');
        _onDone();
      }, onError: (error) {
        print('硬件：发生错误');
        _onDone();
      }, cancelOnError: true);
      send({
        "cmd": "handshake",
        "access_token": UserData().userToken.accessToken
      });
      socketStatusController.add(StatusEnum.connect);
      return true;
    }
  }

  void _onReceive(rData) async {
    print("硬件：收到服务器数据:" + rData);
    if (rData == null) {
      return;
    }
    Map<String, dynamic> data = json.decode(rData);
    switch (data['cmd']) {
      case handshake:
        if (data['code'] != 0) {
          //服务端主动断链 需重连
          if (timer == null) {
            timer = Timer.periodic(Duration(seconds: 60), (timer) async {
              _onDone();
            });
          }
        } else {
          timer?.cancel();
          timer = null;
        }
        break;
      case sendMsg:
        if (data['code'] == 0) {
          //发送成功
          eventBus.fire(SentMsgResultEvent(result: true, data: data['data']));
        } else {
          eventBus.fire(SentMsgResultEvent(result: false));
        }
        break;
      case pushMsg:
        Map cData = data['data'];
        CollarInfo c = UserData().collarList.firstWhere(
            (element) => element.cid == cData['cid'],
            orElse: () => null);
        if (c != null && cData['code'] == 0) {
          switch (cData['cmd']?.toString()) {
            case cmd1001:
              print('设备注册 = $cData');
              c.online = true;
              eventBus.fire(UpdateCollarListEvent());
              Get.dialog(TipDialog(
                '${c.name}(${cData['cid']}) \n${'registration success'.tr}',
                success: true,
              ));
              break;
            case cmd1006:
              print('设备注册 = $cData');
              if (cData['msg'] == 'online') {
                c.online = true;
              } else {
                c.online = false;
              }
              eventBus.fire(UpdateCollarListEvent());
              Get.dialog(
                  TipDialog(
                    '${c.name}(${cData['cid']}) \n${c.online ? 'online'.tr : 'offline'.tr}',
                    success: true,
                  )
              );
              break;
            case cmd1002:
              print('电量 = $cData');
              if (cData['msg'] != null && int.tryParse(cData['msg']) != -1) {
                c.battery = int.parse(cData['msg']);
                eventBus.fire(UpdateCollarListEvent());
                if (c.battery <= 20) {
                  if (c.battery > 10 && c.batteryTip == null) {
                    c.batteryTip = 20;
                    Get.dialog(TipDialog(
                        '${c.name}(${cData['cid']}) \n${c.battery} ${'of battery remaining'.tr}'));
                  }
                  if (c.battery > 5 &&
                      c.battery <= 10 &&
                      (c.batteryTip == null || c.batteryTip > 10)) {
                    c.batteryTip = 10;
                    print('batteryTip = ${c.batteryTip} ${c.battery}');
                    Get.dialog(TipDialog(
                        '${c.name}(${cData['cid']}) \n${c.battery} ${'of battery remaining'.tr}'));
                  }
                  if (c.battery <= 5 &&
                      (c.batteryTip == null || c.batteryTip > 5)) {
                    c.batteryTip = 5;
                    print('batteryTip = ${c.batteryTip} ${c.battery}');
                    Get.dialog(TipDialog(
                        '${c.name}(${cData['cid']}) \n${c.battery} ${'of battery remaining'.tr}'));
                  }
                } else {
                  c.batteryTip = null;
                }
              }
              break;
            case cmd1004:
              print('设备联网状态 = $cData');
              if (cData['msg'] != null && int.tryParse(cData['msg']) != -1) {
                c.networkInfo.type = int.parse(cData['msg']);
                eventBus.fire(UpdateCollarListEvent());
              }
              break;
            case cmd7:
              Get.dialog(TipDialog(
                '${c.name}(${cData['cid']}) \n${'reset successfully'.tr}',
                success: true,
              ));

              await UserData().userCollars();
              eventBus.fire(UpdateCollarListEvent());
              break;
            case cmd1003:
              print('异常 = $cData');
              Get.dialog(
                  TipDialog('${c.name}(${cData['cid']}) \n${cData['msg']}'));
              break;
          }
        }
        break;
    }
  }

  _onDone() async {
    if (!isOut) {
      await disconnect();
      await connect();
    }
  }

  Future disconnect({bool out = false}) async {
    isOut = out;
    if (isConnect == StatusEnum.connect || isOut) {
      isConnect = StatusEnum.closing;
      socketStatusController.add(StatusEnum.closing);
      await webSocket.close();
      isConnect = StatusEnum.close;
      socketStatusController.add(StatusEnum.close);
    }
  }

  send(data) async {
    if (isConnect != StatusEnum.connect) {
      await _onDone();
    }
    print('硬件：发送数据$data');
    webSocket.add(json.encode(data));
  }

  void printStatus() {
    if (isConnect == StatusEnum.connect) {
      print("websocket 已连接");
    } else if (isConnect == StatusEnum.connecting) {
      print("websocket 连接中");
    } else if (isConnect == StatusEnum.close) {
      print("websocket 已关闭");
    } else if (isConnect == StatusEnum.closing) {
      print("websocket 关闭中");
    }
  }

  void dispose() {
    socketStatusController.close();
    socketStatusController = null;
  }
}
