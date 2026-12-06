import 'package:followcat/common/storage_manager.dart';
import 'package:flutter/material.dart';

abstract class Translations {
  Map<String, Map<String, String>> get keys;
}

/// Static translation store consulted by the `.tr` extension.
class AppTranslations {
  AppTranslations._();

  static Map<String, Map<String, String>> _keys = {};
  static Locale locale = const Locale('zh', 'CN');

  static void init(Translations translations, Locale initialLocale) {
    _keys = translations.keys;
    locale = initialLocale;
  }

  static String translate(String key) {
    final full = '${locale.languageCode}_${locale.countryCode ?? ''}';
    return _keys[full]?[key] ?? _keys[locale.languageCode]?[key] ?? key;
  }
}

extension TrExtension on String {
  /// Translate this key with the current locale table.
  String get tr => AppTranslations.translate(this);
}

class Language extends Translations {
  static Locale getLocale() {
    String language =
        StorageManager.sharedPreferences.getString(FStorageKey.language) ?? '';
    if (language == 'en_US') {
      List<String> code = language.split('_');
      return Locale(code[0], code[1]);
    } else {
      return const Locale('zh', 'CN');
    }
  }

  @override
  Map<String, Map<String, String>> get keys => {
        'en_US': {
          'Logout': 'Logout',
          'Cancel': 'Cancel',
          'Creat a new account': 'Creat a new account',
          'Photograph': 'Photograph',
          'Select From Album': 'Select From Album',
          'Privacy policy and Terms of use': 'Privacy policy and Terms of use',
          'Privacy policy': 'Privacy policy',
          ' and ': ' and ',
          'I agree to Followcat’s ': 'I agree to Followcat’s ',
          'Password': 'Password',
          'Log in.': 'Log in.',
          'Already have an? account ': 'Already have an? account ',
          'SIGN UP': 'SIGN UP',
          'you may receive SMS updates from followcat \nand can opt out at any time.':
              'you may receive SMS updates from followcat \nand can opt out at any time.',
          'EMAIL': 'EMAIL',
          'PHONE': 'PHONE',
          'Hello !\nPlease register your \nfirst pet':
              'Hello !\nPlease register\n your first pet',
          'OK': 'OK',
          'Don’t have a? cat ': 'Don’t have a? cat ',
          'Skip.': 'Skip.',
          'Please Select': 'Please Select',
          'Please Enter': 'Please Enter',
          'Please Upload Avatar': 'Please Upload Avatar',
          'Name': 'Name',
          'Birthday': 'Birthday',
          'Gender': 'Gender',
          'Breeds': 'Breeds',
          'Weight': 'Weight',
          'Next': 'Next',
          'NEXT': 'NEXT',
          'Continue': 'Continue',
          'I don’t see a light': 'I don’t see a light',
          'Got it': 'Got it',
          'Go': 'Go',
          'Account Security': 'Account Security',
          'General': 'General',
          'Set': 'Set',
          'Phone': 'Phone',
          'Google': 'Google',
          'Facebook': 'Facebook',
          'Units of Measure': 'Units of Measure',
          'Metric': 'Metric',
          'Photos': 'Photos',
          'How to connect the device': 'How to connect the device',
          'What if I have more than 6 cats': 'What if I have more than 6 cats',
          'What follow-mood should I use': 'What follow-mood should I use',
          'How to setup blacklist': 'How to setup blacklist',
          'aboutCat':
              'Followcat is a technology studio focusing on cat safety. We hope that humans and cats can have a more natural and reassuring relationship. Our main products are tracking and anti-lost products.',
          'aboutPrivacyPolicy':
              'Home Legal Documents Privacy Policy Free Privacy Policy Generator Use our Privacy Policy Generator to create a privacy policy for your website or app. Updated January 6, 2021 A Privacy Policy is a document or statement that describes how a company gathers, uses, manages, and releases the information of customers or visitors to its website. By accessing the company’s website, users accept to have to having their information collected and disclosed in accordance with the company’s Privacy Policy. A Privacy Policy may also be called: Privacy Statement',
          'Following': 'Following',
          'Follower': 'Follower',
          'Loading...': 'Loading...',
          'Album': 'Album',
          'Please Input Phone Number': 'Please Input Phone Number',
          'Please Input Email': 'Please Input Email',
          'Change the Email Adress': 'Change the Email Adress',
          'Change the phone number': 'Change the phone number',
          'Create your Account': 'Create your Account',
          'or': 'or',
          'Resend Code': 'Resend Code',
          'Confirmation code': 'Confirmation code',
          'Phone Number': 'Phone Number',
          'Email Account': 'Email Account',
          'Add your ID and Password': 'Add your ID and Password',
          'ID': 'ID',
          'Reset Password': 'Reset Password?',
          'Imperial': 'Imperial',
          'Save Success': 'Save Success',
          'Save Error': 'Save Error',
          'Send Fail': 'Send Fail',
          'login_tip1': 'Please read and agree to the agreement',
          'login_tip2': 'Please enter the account number',
          'login_tip3': 'Please enter your password',
          'login_tip4': 'Please enter verification code',
          'Device': 'Device',
          'Your friend will disappear from the list':
              'Your friend will disappear from the list',
          'Unfollow?': 'Unfollow?',
          'Add a pet': 'Add a pet',
          'Cat': 'Cat',
          'Dog': 'Dog',
          'English': 'English',
          'Chinese(Simplified)': 'Chinese(Simplified)',
          'Device Information': 'Device Information',
          'We’ve send a confirmation code to':
              'We’ve send a confirmation code to',
          'Hold the buttom, and Listen \n carefully to the buzzing...':
              'Hold the buttom, and Listen \n carefully to the buzzing...',
          'Bind email': 'Bind email',
          'start_blufi_tip':
              'Please make sure to turn on the bluetooth of the mobile phone and the collar is ready',
          'blufi_success': 'Activation successful',
          'blufi_fail': 'Activation failed, please try again',
          'blufi_fail_again':
              'The collar has been activated, please do not activate the collar again',
          'blufi_fail_wifi': 'Failed to configure wifi',
          'blufi_success_wifi': 'The wifi configuration is successful',
          'Verification code': 'Verification code',
          'Send': 'Send',
          'Second': 'S',
          'New Password': 'New Password',
          'Set Password': 'Set Password',
          'Email': 'Email',
          'Set Successfully': 'Set Successfully',
          'password_tip': 'The two passwords do not match',
          'out_app': 'Press again to exit',
          'Please enter the first WiFi and password':
              'Please enter the first WiFi and password',
          'First Wifi': 'First Wifi',
          'Second Wifi': 'Second Wifi',
          'First Hotspot': 'First Hotspot',
          'Second Hotspot': 'Second Hotspot',
          'Current mobile wifi': 'Current mobile wifi:',
          'Copy successful': 'Copy successful',
          'Service exception': 'Service exception',
          'set hotspot':
              'Please click the collar WiFi button on the setting page to set the hotspot',
          'registration success': 'registration success',
          'reset successfully': 'reset successfully',
          'Low Battery': 'Low Battery',
          'of battery remaining': 'of battery remaining',
          'Low Power Mode': 'Low Power Mode',
          'online': 'online',
          'offline': 'offline',
          'Please turn on the mobile location service':
              'Please turn on the mobile location service',
          'Yesterday': 'Yesterday',
          'Monday': 'Monday',
          'Tuesday': 'Tuesday',
          'Wednesday': 'Wednesday',
          'Thursday': 'Thursday',
          'Friday': 'Friday',
          'Saturday': 'Saturday',
          'Sunday': 'Sunday',
          'Pull up to load more': 'Pull up to load more',
          'No more data': 'No more data',
          'Pull down to refresh': 'Pull down to refresh',
          'Refreshing...': 'Refreshing...',
          'Refresh succeeded': 'Refresh succeeded',
          'Cat Info': 'Cat Info'
        },
        'zh_CN': {
          'Logout': '登出',
          'Cancel': '取消',
          'Creat a new account': '创建一个新账户',
          'Photograph': '拍照',
          'Select From Album': '从相册中选择',
          'Privacy policy and Terms of use': '隐私政策和使用条款',
          'Privacy policy': '隐私政策',
          ' and ': '和 ',
          'I agree to Followcat’s ': '我同意Followcat的',
          'Password': '密码',
          'Log in.': '登录',
          'Already have an? account ': '已经有账号了？ ',
          'SIGN UP': '注册',
          'you may receive SMS updates from followcat \nand can opt out at any time.':
              '您可能会收到来自 followcat \n 的短信更新，并且可以随时选择退出。',
          'EMAIL': '邮件',
          'PHONE': '电话',
          'Hello !\nPlease register your \nfirst pet': '你好！\n请注册\n你的第一只猫',
          'OK': 'OK',
          'Don’t have a? cat ': '没有猫吗？ ',
          'Skip.': '跳过。',
          'Please Select': '请选择',
          'Please Enter': '请输入',
          'Please Upload Avatar': '请上传头像',
          'Name': '名称',
          'Birthday': '生日',
          'Gender': '性别',
          'Breeds': '品种',
          'Weight': '重量',
          'Next': '下一个',
          'NEXT': '下一个',
          'I don’t see a light': '我没有看到光',
          'Got it': '知道了',
          'Go': '继续',
          'Account Security': '账户安全',
          'General': '基础设置',
          'Set': '设置',
          'Phone': '电话',
          'Google': '谷歌',
          'Facebook': '脸书',
          'Units of Measure': '计量单位',
          'Metric': '公制',
          'Photos': '照片',
          'Select a cat to Edit': '选择要编辑的猫',
          'How to connect the device': '如何连接设备',
          'What if I have more than 6 cats': '如果我有超过 6 只猫怎么办',
          'What follow-mood should I use': '我应该使用什么样的跟随模式',
          'How to setup blacklist': '如何设置黑名单',
          'aboutCat':
              'Followcat 是一家专注于猫安全的技术工作室。我们希望人和猫能有更自然、更安心的关系。我们的主要产品是跟踪和防丢产品。',
          'aboutPrivacyPolicy':
              '首页 法律文件 隐私政策 免费隐私政策生成器 使用我们的隐私政策生成器为您的网站或应用程序创建隐私政策。 2021 年 1 月 6 日更新 隐私政策是描述公司如何收集、使用、管理和发布客户或网站访问者信息的文件或声明。通过访问公司的网站，用户同意必须根据公司的隐私政策收集和披露他们的信息。隐私政策也可以称为：隐私声明',
          'Following': '关注',
          'Follower': '被关注',
          'Loading...': '加载中...',
          'Album': '图库',
          'Please Input Phone Number': '请输入电话号码',
          'Please Input Email': '请输入邮箱',
          'Change the Email Adress': '更改电子邮件地址',
          'Change the phone number': '更改电话号码',
          'Create your Account': '创建您的帐户',
          'or': '或',
          'Resend Code': '重新发送',
          'Confirmation code': '验证码',
          'Phone Number': '电话号码',
          'Email Account': '电子邮件帐户',
          'Add your ID and Password': '添加您的 ID 和密码',
          'ID': 'ID',
          'Reset Password': '重设密码？',
          'Imperial': '英制',
          'Save Success': '保存成功',
          'Save Error': '保存失败',
          'Send Fail': '发送失败',
          'login_tip1': '请阅读并同意协议',
          'login_tip2': '请输入账号',
          'login_tip3': '请输入密码',
          'login_tip4': '请输入验证码',
          'Device': '设备',
          'Your friend will disappear from the list': '您的朋友将从列表中消失',
          'Unfollow?': '取消关注？',
          'Add a pet': '添加宠物',
          'Cat': '猫',
          'Dog': '狗',
          'English': '英文',
          'Chinese(Simplified)': '简体中文',
          'Device Information': '设备信息',
          'We’ve send a confirmation code to': '我们已将验证码发送至',
          'Hold the buttom, and Listen \n carefully to the buzzing...':
              '按住按钮，仔细聆听嗡嗡声……',
          'Bind email': '绑定邮箱',
          'start_blufi_tip': '请确保打开手机蓝牙和项圈准备好',
          'blufi_success': '激活成功',
          'blufi_fail': '激活失败，请重试',
          'blufi_fail_again': '该项圈已被激活，请勿重复激活项圈',
          'blufi_fail_wifi': '配置wifi失败',
          'blufi_success_wifi': '配置wifi成功',
          'Verification code': '验证码',
          'Send': '发送',
          'Second': '秒',
          'New Password': '新密码',
          'Set Password': '设置密码',
          'Email': '邮箱',
          'Set Successfully': '设置成功',
          'password_tip': '两个密码不一致',
          'out_app': '再按一次退出',
          'Please enter the first WiFi and password': '请输入第一个WiFi和密码',
          'First Wifi': '第一个 Wifi',
          'Second Wifi': '第二个 Wifi',
          'First Hotspot': '第一个热点',
          'Second Hotspot': '第二个热点',
          'Current mobile wifi': '当前手机Wifi',
          'Copy successful': '复制成功',
          'Service exception': '服务异常',
          'set hotspot': '请先通过设置页面，点击项圈wifi按钮进行设置热点',
          'registration success': '注册成功',
          'reset successfully': '复位成功',
          'Low Battery': '低电池',
          'of battery remaining': '电池剩余量',
          'Low Power Mode': '低功耗模式',
          'online': '已在线',
          'offline': '已下线',
          'Please turn on the mobile location service': '请开启手机定位服务',
          'Continue': '完成',
          'Yesterday': '昨天',
          'Monday': '星期一',
          'Tuesday': '星期二',
          'Wednesday': '星期三',
          'Thursday': '星期四',
          'Friday': '星期五',
          'Saturday': '星期六',
          'Sunday': '星期日',
          'Pull up to load more': '上拉加载更多',
          'No more data': '没有更多数据了...',
          'Pull down to refresh': '下拉刷新',
          'Refreshing...': '刷新中...',
          'Refresh succeeded': '刷新成功',
          'Cat Info': '信息',
        }
      };
}
