import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:followcat/common/language.dart';
import 'package:followcat/data/app_state.dart';

void main() {
  test('updateLocale switches the translation table and notifies', () {
    AppTranslations.init(Language(), const Locale('en', 'US'));
    expect('Save'.tr, 'Save');

    var notified = 0;
    void listener() => notified++;
    AppState().addListener(listener);
    addTearDown(() => AppState().removeListener(listener));
    AppTranslations.updateLocale(const Locale('zh', 'CN'));
    expect('Save'.tr, '保存');
    expect(AppTranslations.locale.languageCode, 'zh');
    expect(notified, 1);
  });
}
