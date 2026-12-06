import 'package:followcat/common/f_color.dart';
import 'package:followcat/common/storage_manager.dart';
import 'package:followcat/util/date_time_util.dart';

import 'package:flutter/material.dart';
import 'package:flutter_datetime_picker_plus/flutter_datetime_picker_plus.dart';
import 'package:flutter_pickers/pickers.dart';
import 'package:flutter_pickers/style/picker_style.dart';
import 'package:followcat/common/language.dart';

class FPickers {
  static show(BuildContext context, List<String> list, String initData,
      Function onConfirm) {
    if (list.isEmpty) return;
    Pickers.showSinglePicker(context,
        data: list,
        pickerStyle: PickerStyle(
            context: context,
            cancelButton: Container(
              alignment: Alignment.center,
              padding: const EdgeInsets.only(left: 22, right: 12),
              child: const Icon(
                Icons.close,
                color: FColor.textHint,
              ),
            ),
            commitButton: Container(
              alignment: Alignment.center,
              padding: const EdgeInsets.only(left: 12, right: 22),
              child: const Icon(
                Icons.check,
                color: FColor.textHint,
              ),
            )),
        selectData: initData, onConfirm: (p, position) {
      onConfirm(p);
    });
  }

  static showDate(BuildContext context, String initialDate,
      void Function(String) selectedTime) {
    String? language =
        StorageManager.sharedPreferences.getString(FStorageKey.language);

    DatePicker.showDatePicker(context,
        // show top action bar
        showTitleActions: true,
        // min time
        minTime: DateTime(1900, 1, 1),
        // max time
        maxTime: DateTime(2099, 6, 7),
        // confirm callback
        onConfirm: (DateTime date) {
      selectedTime(DateTimeUtil.getFormatTime(date));
    },
        // current time
        currentTime: DateTime.now(),
        locale: language == 'zh_CN' ? LocaleType.zh : LocaleType.en);
  }

  static showLanguage(BuildContext context, {Function? onResult}) {
    Pickers.showSinglePicker(context,
        data: ['English'.tr, 'Chinese(Simplified)'.tr],
        pickerStyle: PickerStyle(
            context: context,
            cancelButton: Container(
              alignment: Alignment.center,
              padding: const EdgeInsets.only(left: 22, right: 12),
              child: const Icon(
                Icons.close,
                color: FColor.textHint,
              ),
            ),
            commitButton: Container(
              alignment: Alignment.center,
              padding: const EdgeInsets.only(left: 12, right: 22),
              child: const Icon(
                Icons.check,
                color: FColor.textHint,
              ),
            )), onConfirm: (p, position) async {
      onResult?.call(position == 0 ? 'English' : 'Simplified Chinese'.tr);
      if (position == 0) {
        StorageManager.sharedPreferences
            .setString(FStorageKey.language, 'en_US');
        AppTranslations.updateLocale(const Locale('en', 'US'));
      } else {
        StorageManager.sharedPreferences
            .setString(FStorageKey.language, 'zh_CN');
        AppTranslations.updateLocale(const Locale('zh', 'CN'));
      }
    });
  }

  static showUnit(BuildContext context, {Function? onResult}) {
    Pickers.showSinglePicker(context,
        data: ['Imperial'.tr, 'Metric'.tr],
        pickerStyle: PickerStyle(
            context: context,
            cancelButton: Container(
              alignment: Alignment.center,
              padding: const EdgeInsets.only(left: 22, right: 12),
              child: const Icon(
                Icons.close,
                color: FColor.textHint,
              ),
            ),
            commitButton: Container(
              alignment: Alignment.center,
              padding: const EdgeInsets.only(left: 12, right: 22),
              child: const Icon(
                Icons.check,
                color: FColor.textHint,
              ),
            )), onConfirm: (p, position) async {
      onResult?.call(position == 0 ? 'Imperial'.tr : 'Metric'.tr);
    });
  }
}
