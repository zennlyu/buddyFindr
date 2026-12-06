import 'dart:io';

import 'package:localstorage/localstorage.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:path_provider/path_provider.dart';

class StorageManager {
  /// app全局配置 eg:theme
  static late SharedPreferences sharedPreferences;

  /// 临时目录 eg: cookie
  static late Directory temporaryDirectory;

  /// 初始化必备操作 eg:user数据
  static late LocalStorage localStorage;

  /// 必备数据的初始化操作
  ///
  /// 由于是同步操作会导致阻塞,所以应尽量减少存储容量
  static init() async {
    // async 异步操作
    // sync 同步操作
    temporaryDirectory = await getTemporaryDirectory();
    sharedPreferences = await SharedPreferences.getInstance();
    localStorage = LocalStorage('LocalStorage');
    await localStorage.ready;
  }
}

abstract class FStorageKey {
  static const language = "cat_Language";
  static const accessToken = "cat_access_token";
  static const hasLogin = 'cat_hasLogin';
  static const defaultCat = "cat_default_cat";
  static const haveCatChat = "cat_have_cat_chat";
  static const oldMode = 'cat_old_mode';
  static const chatListHistory = 'chat_list_history';
  static const chatMessageListHistory = 'chat_message_list_history';
}
