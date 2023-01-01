import 'package:followcat/common/f_color.dart';
import 'package:followcat/common/language.dart';
import 'package:followcat/common/storage_manager.dart';
import 'package:followcat/model/pic_info.dart';
import 'package:followcat/util/date_time_util.dart';
import 'package:followcat/util/f_util.dart';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_datetime_picker/flutter_datetime_picker.dart';
import 'package:flutter_pickers/pickers.dart';
import 'package:flutter_pickers/style/picker_style.dart';
import 'package:flutter_pickers/time_picker/model/date_mode.dart';
import 'package:flutter_pickers/time_picker/model/pduration.dart';
import 'package:get/get.dart';

import '../model/breed_info.dart';

class FPickers {
  static show(BuildContext context, List<String> list, String initData,
      Function onConfirm) {
    if(list.isEmpty)return;
    Pickers.showSinglePicker(context,
        data: list,
        pickerStyle: PickerStyle(
            context: context,
            cancelButton: Container(
              alignment: Alignment.center,
              padding: const EdgeInsets.only(left: 22, right: 12),
              child: Icon(
                Icons.close,
                color: FColor.textHint,
              ),

            ),
            commitButton: Container(
              alignment: Alignment.center,
              padding: const EdgeInsets.only(left: 12, right: 22),
              child: Icon(
                Icons.check,
                color: FColor.textHint,
              ),
            )),
        selectData: initData ?? '', onConfirm: (p, position) {
      onConfirm(p);
    });
  }



  static showDate(
      BuildContext context, String initialDate, selectedTime(String select)) {
    String language =
        StorageManager.sharedPreferences.getString(FStorageKey.language);


    DatePicker.showDatePicker(context,
        // 是否展示顶部操作按钮
        showTitleActions: true,
        // 最小时间
        minTime: DateTime(1900, 1, 1),
        // 最大时间
        maxTime: DateTime(2099, 6, 7),
        // 确定事件
        onConfirm: (DateTime date) {
      selectedTime(DateTimeUtil.getFormatTime(date));
    },
        // 当前时间
        currentTime: DateTime.now(),
        locale: language == 'zh_CN' ? LocaleType.zh : LocaleType.en);
    return;
    // 语言
    Pickers.showDatePicker(
      context,
      pickerStyle: PickerStyle(
          context: context,
          cancelButton: Container(
            alignment: Alignment.center,
            padding: const EdgeInsets.only(left: 22, right: 12),
            child: Icon(
              Icons.close,
              color: FColor.textHint,
            ),

          ),
          commitButton: Container(
            alignment: Alignment.center,
            padding: const EdgeInsets.only(left: 12, right: 22),
            child: Icon(
              Icons.check,
              color: FColor.textHint,
            ),
          )),
      selectDate: getPDuration(initialDate),
      maxDate: PDuration.now(),

      mode: DateMode.YMD,
      onConfirm: (PDuration p) {
        selectedTime(getTimeString(p));
      },
    );
  }

  static showLanguage(BuildContext context, {Function onResult}) {
    Pickers.showSinglePicker(context,
        data: ['English'.tr, 'Chinese(Simplified)'.tr],

        pickerStyle: PickerStyle(
            context: context,
            cancelButton: Container(
              alignment: Alignment.center,
              padding: const EdgeInsets.only(left: 22, right: 12),
              child: Icon(
                Icons.close,
                color: FColor.textHint,
              ),

            ),
            commitButton: Container(
              alignment: Alignment.center,
              padding: const EdgeInsets.only(left: 12, right: 22),
              child: Icon(
                Icons.check,
                color: FColor.textHint,
              ),
            )), onConfirm: (p, position) async {
      if (onResult != null) {
        onResult(position == 0 ? 'Enlgish' : '简体中文');
      }
      if (position == 0) {
        StorageManager.sharedPreferences
            .setString(FStorageKey.language, 'en_US');
        Get.updateLocale(Locale('en', 'US'));
      } else {
        StorageManager.sharedPreferences
            .setString(FStorageKey.language, 'zh_CN');
        Get.updateLocale(Locale('zh', 'CN'));
      }
    });
  }

  static showUnit(BuildContext context, {Function onResult}) {
    Pickers.showSinglePicker(context,
        data: ['Imperial'.tr, 'Metric'.tr],

        pickerStyle: PickerStyle(
            context: context,
            cancelButton: Container(
              alignment: Alignment.center,
              padding: const EdgeInsets.only(left: 22, right: 12),
              child: Icon(
                Icons.close,
                color: FColor.textHint,
              ),

            ),
            commitButton: Container(
              alignment: Alignment.center,
              padding: const EdgeInsets.only(left: 12, right: 22),
              child: Icon(
                Icons.check,
                color: FColor.textHint,
              ),
            )), onConfirm: (p, position) async {
      if (onResult != null) {
        onResult(position == 0 ? 'Imperial'.tr : 'Metric'.tr);
      }
    });
  }

  static PDuration getPDuration(String date) {
    if (FUtil.isEmptyString(date)) return null;
    return PDuration.parse(DateTime.parse(date));
  }

  static String getTimeString(PDuration time) {
    String t = '${time.year}-';
    if (time.month.toString().length == 1) {
      t += '0${time.month}';
    } else {
      t += '${time.month}';
    }
    t += '-';
    if (time.day.toString().length == 1) {
      t += '0${time.day}';
    } else {

      t += '${time.day}';
    }
    return t;
  }
}
