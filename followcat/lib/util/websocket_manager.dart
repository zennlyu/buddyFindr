import 'dart:async';
import 'dart:convert';
import 'package:web_socket_channel/io.dart';
import 'package:web_socket_channel/web_socket_channel.dart';
import 'package:followcat/base_widget/tip_dialog/tip_dialog.dart';
import 'package:followcat/model/chat_info.dart';
import 'package:followcat/model/collar_info.dart';
import 'package:followcat/network/service/f_service_config.dart';
import 'package:followcat/common/language.dart';
import 'package:followcat/util/nav.dart';
import 'package:followcat/core/config/demo_config.dart';
import 'package:followcat/core/app_log.dart';
import 'package:followcat/core/event_bus.dart';
import '../model/pet_info.dart';
import 'event_bus_action.dart';
import 'package:followcat/data/app_ui_state.dart';
import 'package:followcat/data/session_store.dart';
import 'package:followcat/data/pet_store.dart';

enum StatusEnum { connect, connecting, close, closing }

/// WS scheme mirrors the HTTP config: wss when the API uses HTTPS.
String get _wsScheme => FServiceConfig.useHttps ? 'wss' : 'ws';

//聊天
class WebSocketManager {
  static final WebSocketManager _singleton = WebSocketManager._();
  static const String handshake = 'handshake';
  static const String sendMsg = 'send_msg';
  static const String pushMsg = 'push_msg';
  static const String getDialog = 'get_dialog';
  static const String getChatList = 'get_chat_list';
  static const String sendSwitchPet = 'switch_pet';
  static const String pushUnreadFlag = 'push_unread_flag';
  static const String getUnreadFlag = 'get_unread_flag';

  bool isOut = true;

  Timer? timer;
  late WebSocketChannel webSocket;

  factory WebSocketManager() {
    return _singleton;
  }

  StreamController<StatusEnum> socketStatusController =
      StreamController<StatusEnum>();

  WebSocketManager._();

  static void init() async {}

  StatusEnum isConnect = StatusEnum.close; //默认为未连接

  Future connect() async {
    // Demo mode: no backend to connect to.
    if (DemoConfig.enabled) return;
    isOut = false;
    if (isConnect == StatusEnum.close) {
      AppLog.d('chat: connecting');
      isConnect = StatusEnum.connecting;
      socketStatusController.add(StatusEnum.connecting);
      final token = SessionStore().userToken.accessToken ?? '';
      final url = '$_wsScheme://${FServiceConfig.host}/v1/chat/ws';
      try {
        // 修复 PROJECT_REVIEW 问题5: token in Authorization header, not URL/body.
        webSocket = IOWebSocketChannel.connect(
          Uri.parse(url),
          headers: {'Authorization': 'Bearer $token'},
        );
      } catch (e) {
        AppLog.d('chat: connect failed $e');
      }
      isConnect = StatusEnum.connect;
      webSocket.stream.listen(_onReceive, onDone: () {
        AppLog.d('chat: connection closed');
        _onDone();
      }, onError: (error) {
        AppLog.d('chat: error');
        _onDone();
      }, cancelOnError: true);
      // App-level handshake (server also auto-handshakes on connect and pushes
      // offline messages). access_token is carried in the Authorization header.
      send({
        "cmd": "handshake",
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
    List petIDs = PetStore().petInfoList.map((e) => e.petId).toList();
    send({"cmd": getUnreadFlag, "pet_id": petIDs});
  }

  void _onReceive(rData) {
    AppLog.d('chat: server data:$rData');
    if (rData == null) {
      return;
    }
    Map<String, dynamic> data = json.decode(rData);
    switch (data['cmd']) {
      case handshake:
        if (data['code'] != 0) {
          //服务端主动断链 需重连
        } else {
          //握手成功 切换宠物
          switchPet(PetStore().defaultPetInfo.petId ?? '');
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
          AppUiState().setHaveCatChat(true);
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
            for (PetInfo petInfo in PetStore().petInfoList) {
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
          for (PetInfo petInfo in PetStore().petInfoList) {
            if (petInfo.petId == petId) {
              petInfo.redDot = unred;
            }
          }
        }
        break;
    }
  }

  _onDone() async {
    if (isOut) {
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
      await webSocket.sink.close();
      isConnect = StatusEnum.close;
      socketStatusController.add(StatusEnum.close);
    }
  }

  send(data) async {
    if (isConnect != StatusEnum.connect) {
      AppLog.d('chat: reconnect after user disconnect $data');
      await _onDone();
    }
    AppLog.d('chat: send $data');
    webSocket.sink.add(json.encode(data));
  }

  void printStatus() {
    if (isConnect == StatusEnum.connect) {
      AppLog.d('websocket connected');
    } else if (isConnect == StatusEnum.connecting) {
      AppLog.d('websocket connecting');
    } else if (isConnect == StatusEnum.close) {
      AppLog.d('websocket closed');
    } else if (isConnect == StatusEnum.closing) {
      AppLog.d('websocket closing');
    }
  }

  void dispose() {
    socketStatusController.close();
  }
}

//硬件
class CollarWebSocketManager {
  static final CollarWebSocketManager _singleton = CollarWebSocketManager._();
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

  Timer? timer;

  late WebSocketChannel webSocket;

  factory CollarWebSocketManager() {
    return _singleton;
  }

  StreamController<StatusEnum> socketStatusController =
      StreamController<StatusEnum>();

  CollarWebSocketManager._();

  static void init() async {}

  StatusEnum isConnect = StatusEnum.close; //默认为未连接

  Future connect() async {
    // Demo mode: no backend to connect to.
    if (DemoConfig.enabled) return;
    isOut = false;
    if (isConnect == StatusEnum.close) {
      AppLog.d('hardware: connecting');
      isConnect = StatusEnum.connecting;
      socketStatusController.add(StatusEnum.connecting);
      final token = SessionStore().userToken.accessToken ?? '';
      final url = '$_wsScheme://${FServiceConfig.host}/v1/notify/ws';
      try {
        // 修复 PROJECT_REVIEW 问题5: token in Authorization header, not URL/body.
        webSocket = IOWebSocketChannel.connect(
          Uri.parse(url),
          headers: {'Authorization': 'Bearer $token'},
        );
      } catch (e) {
        AppLog.d('hardware: connect failed $e');
      }

      isConnect = StatusEnum.connect;

      webSocket.stream.listen(_onReceive, onDone: () {
        AppLog.d('hardware: connection closed');
        _onDone();
      }, onError: (error) {
        AppLog.d('hardware: error');
        _onDone();
      }, cancelOnError: true);
      send({
        "cmd": "handshake",
      });
      socketStatusController.add(StatusEnum.connect);
      return true;
    }
  }

  void _onReceive(rData) async {
    AppLog.d('hardware: server data:$rData');
    if (rData == null) {
      return;
    }
    Map<String, dynamic> data = json.decode(rData);
    switch (data['cmd']) {
      case handshake:
        if (data['code'] != 0) {
          //服务端主动断链 需重连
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
        CollarInfo c = PetStore().collarList.firstWhere(
            (element) => element.cid == cData['cid'],
            orElse: () => CollarInfo());
        if (cData['code'] == 0) {
          switch (cData['cmd']?.toString()) {
            case cmd1001:
              AppLog.d('device register = $cData');
              c.online = true;
              eventBus.fire(UpdateCollarListEvent());
              Nav.dialog(TipDialog(
                '${c.name}(${cData['cid']}) \n${'registration success'.tr}',
                success: true,
              ));
              break;
            case cmd1006:
              AppLog.d('device register = $cData');
              if (cData['msg'] == 'online') {
                c.online = true;
              } else {
                c.online = false;
              }
              eventBus.fire(UpdateCollarListEvent());
              Nav.dialog(TipDialog(
                '${c.name}(${cData['cid']}) \n${(c.online ?? false) ? 'online'.tr : 'offline'.tr}',
                success: true,
              ));
              break;
            case cmd1002:
              AppLog.d('battery = $cData');
              if (cData['msg'] != null && int.tryParse(cData['msg']) != -1) {
                c.battery = int.parse(cData['msg']);
                eventBus.fire(UpdateCollarListEvent());
                if ((c.battery ?? 0) <= 20) {
                  if ((c.battery ?? 0) > 10 && c.batteryTip == null) {
                    c.batteryTip = 20;
                    Nav.dialog(TipDialog(
                        '${c.name}(${cData['cid']}) \n${c.battery} ${'of battery remaining'.tr}'));
                  }
                  if ((c.battery ?? 0) > 5 &&
                      (c.battery ?? 0) <= 10 &&
                      ((c.batteryTip ?? 0) > 10)) {
                    c.batteryTip = 10;
                    AppLog.d('batteryTip = ${c.batteryTip} ${c.battery}');
                    Nav.dialog(TipDialog(
                        '${c.name}(${cData['cid']}) \n${c.battery} ${'of battery remaining'.tr}'));
                  }
                  if ((c.battery ?? 0) <= 5 && ((c.batteryTip ?? 0) > 5)) {
                    c.batteryTip = 5;
                    AppLog.d('batteryTip = ${c.batteryTip} ${c.battery}');
                    Nav.dialog(TipDialog(
                        '${c.name}(${cData['cid']}) \n${c.battery} ${'of battery remaining'.tr}'));
                  }
                } else {
                  c.batteryTip = null;
                }
              }
              break;
            case cmd1004:
              AppLog.d('device network status = $cData');
              if (cData['msg'] != null && int.tryParse(cData['msg']) != -1) {
                c.networkInfo?.type = int.parse(cData['msg']);
                eventBus.fire(UpdateCollarListEvent());
              }
              break;
            case cmd7:
              Nav.dialog(TipDialog(
                '${c.name}(${cData['cid']}) \n${'reset successfully'.tr}',
                success: true,
              ));

              await PetStore().loadCollars();
              eventBus.fire(UpdateCollarListEvent());
              break;
            case cmd1003:
              AppLog.d('exception = $cData');
              Nav.dialog(
                  TipDialog('${c.name}(${cData['cid']}) \n${cData['msg']}'));
              break;
          }
        }
        break;
    }
  }

  _onDone() async {
    if (isOut) {
      await disconnect();
      await connect();
    }
  }

  Future disconnect({bool out = false}) async {
    isOut = out;
    if (isConnect == StatusEnum.connect || isOut) {
      isConnect = StatusEnum.closing;
      socketStatusController.add(StatusEnum.closing);
      await webSocket.sink.close();
      isConnect = StatusEnum.close;
      socketStatusController.add(StatusEnum.close);
    }
  }

  send(data) async {
    if (isConnect != StatusEnum.connect) {
      await _onDone();
    }
    AppLog.d('hardware: send $data');
    webSocket.sink.add(json.encode(data));
  }

  void printStatus() {
    if (isConnect == StatusEnum.connect) {
      AppLog.d('websocket connected');
    } else if (isConnect == StatusEnum.connecting) {
      AppLog.d('websocket connecting');
    } else if (isConnect == StatusEnum.close) {
      AppLog.d('websocket closed');
    } else if (isConnect == StatusEnum.closing) {
      AppLog.d('websocket closing');
    }
  }

  void dispose() {
    socketStatusController.close();
  }
}
