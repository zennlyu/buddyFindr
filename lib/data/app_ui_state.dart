// ============================================================================
// app_ui_state.dart — lightweight cross-page UI state
// ============================================================================
// Extracted from the BaseData god object: tab selection, refresh flags and the
// "has unread cat chat" badge. Persistence/event-bus behaviour is unchanged.

import 'package:followcat/common/storage_manager.dart';
import 'package:followcat/core/app_log.dart';
import 'package:followcat/core/event_bus.dart';
import 'package:followcat/util/event_bus_action.dart';

class AppUiState {
  static final AppUiState _instance = AppUiState._();
  factory AppUiState() => _instance;
  AppUiState._();

  int homeTabIndex = 3;
  bool placeRefresh = false;
  bool findRefresh = false;
  bool haveCatChat = false;

  void setHaveCatChat(bool value) {
    haveCatChat = value;
    StorageManager.sharedPreferences.setBool(FStorageKey.haveCatChat, value);
    eventBus.fire(NewMessageEvent());
  }

  bool getHaveCatChat() {
    haveCatChat =
        StorageManager.sharedPreferences.getBool(FStorageKey.haveCatChat) ??
            false;
    return haveCatChat;
  }

  void needRefresh() {
    if (homeTabIndex == 3) {
      placeRefresh = true;
      eventBus.fire(RefreshTabEvent(tab: 3));
    }
    placeRefresh = true;
    findRefresh = true;
  }

  void placeHaveRefresh() => placeRefresh = false;
  void findHaveRefresh() => findRefresh = false;

  void setHomeTabIndex(int value) {
    homeTabIndex = value;
    AppLog.d('setHomeTabIndex = $value');
    eventBus.fire(RefreshTabEvent(tab: value));
  }
}
