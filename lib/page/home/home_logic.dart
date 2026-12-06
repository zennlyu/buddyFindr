import 'package:flutter/foundation.dart';
import 'package:followcat/base_widget/f_tips.dart';
import 'package:followcat/common/storage_manager.dart';
import 'package:followcat/network/composer/f_composer.dart';
import 'package:followcat/network/composer/f_request_callback.dart';
import 'package:followcat/network/service/f_service.dart';
import 'package:followcat/util/event_bus_action.dart';
import 'package:followcat/core/event_bus.dart';
import 'package:followcat/core/app_log.dart';
import 'package:followcat/data/app_ui_state.dart';
import 'package:followcat/data/pet_store.dart';

class HomeLogic extends ChangeNotifier {
  final ValueNotifier<int> tabIndex = ValueNotifier<int>(0);
  late int oldMode;

  void changeTabIndex(int v) {
    if (v == tabIndex.value) return;
    if (tabIndex.value == 0 && v != 0) {
      oldMode = StorageManager.sharedPreferences.getInt(FStorageKey.oldMode)!;
      AppLog.d('oldMode = $oldMode');
      setMode();
    }
    tabIndex.value = v;
    AppUiState().setHomeTabIndex(v);
  }

  /// Rebuild event-bus listeners without rebuilding the whole app.
  void refresh() => notifyListeners();

  setMode() async {
    FLoading.show();
    await FComposer.compose(
        FService.collarMode(PetStore().defaultCollarInfo.cid, oldMode),
        FRequestCallback(onSuccess: (data) async {
          StorageManager.sharedPreferences.remove(FStorageKey.oldMode);
          PetStore().defaultCollarInfo.mode = oldMode;
          eventBus.fire(UpdateCollarListEvent());
        }, parse: (data) {
          return data;
        }));
    FLoading.dismiss();
  }

  @override
  void dispose() {
    tabIndex.dispose();
    super.dispose();
  }
}
