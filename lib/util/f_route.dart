import 'package:followcat/data/user_data.dart';
import 'package:followcat/page/about/about_page.dart';
import 'package:followcat/page/account_security/account_security_page.dart';
import 'package:followcat/page/album/album_page.dart';
import 'package:followcat/page/album_photo_taking/album_photo_taking_logic.dart';
import 'package:followcat/page/album_photo_taking/album_photo_taking_page.dart';
import 'package:followcat/page/all_cat_info/all_cat_info_page.dart';
import 'package:followcat/page/bind_email/bind_email_page.dart';
import 'package:followcat/page/cat_detail/cat_detail_page.dart';
import 'package:followcat/page/cat_detail/other_cat_detail/other_cat_detail_page.dart';
import 'package:followcat/page/cat_info/cat_info_page.dart';
import 'package:followcat/page/cat_register/cat_register_page.dart';
import 'package:followcat/page/change_hotspot/change_hotspot_page.dart';
import 'package:followcat/page/change_wifi/change_wifi_page.dart';
import 'package:followcat/page/chat/chat_page.dart';
import 'package:followcat/page/cloud/cloud_page.dart';
import 'package:followcat/page/dash_board/dash_board.dart';
import 'package:followcat/page/device_software_version/device_software_version.dart';
import 'package:followcat/page/follow/follow_page.dart';
import 'package:followcat/page/forgot_password/forgot_password_page.dart';
import 'package:followcat/page/general/general_page.dart';
import 'package:followcat/page/help/help_page.dart';
import 'package:followcat/page/home/home_page.dart';
import 'package:followcat/page/login/login_page.dart';
import 'package:followcat/page/more_cat/more_cat_page.dart';
import 'package:followcat/page/other_all_cat_info/other_all_cat_info_page.dart';
import 'package:followcat/page/pair/light/light_page.dart';
import 'package:followcat/page/pair/pair_page.dart';
import 'package:followcat/page/pair/pair_wifi/pair_wifi_page.dart';
import 'package:followcat/page/pairFirst/pair_first_page.dart';
import 'package:followcat/page/register/account/account_page.dart';
import 'package:followcat/page/register/register_code/register_code_page.dart';
import 'package:followcat/page/register/register_page.dart';
import 'package:followcat/page/reset_password/reset_password_page.dart';
import 'package:followcat/page/setting/setting_page.dart';
import 'package:followcat/page/setting_collar/setting_collar_page.dart';
import 'package:followcat/page/setting_finished_page.dart';
import 'package:followcat/page/setting_pace/setting_pace_page.dart';
import 'package:followcat/page/setting_pop_up/setting_pop_up_page.dart';
import 'package:followcat/page/setting_status_default/setting_status_default_page.dart';
import 'package:followcat/page/setting_tracking/setting_tracking_page.dart';
import 'package:followcat/page/splash_page.dart';
import 'package:followcat/page/cat_lost_item/cat_lost_item_page.dart';
import 'package:followcat/page/cat_lost_collection/cat_lost_collection_page.dart';
import 'package:followcat/page/cat_lost_publish/cat_lost_publish_page.dart';
import 'package:followcat/page/setting_status/setting_status_page.dart';
import 'package:followcat/page/setting_cellular/setting_cellular_page.dart';
import 'package:followcat/page/device_rename/device_rename.dart';
import 'package:get/get.dart';

import '../base_widget/chat_bottom_sheet.dart';
import '../page/Rescue/rescue_page.dart';
import '../page/account_security/account_edit_page.dart';
import '../page/cat_lost_main/cat_lost_detail_page.dart';
import '../page/cat_lost_publish/cat_lost_location_selected_page.dart';
import '../page/cat_register/user_cat_register_page.dart';
import '../page/chat/official_chat_page.dart';
import '../page/friends/cat_friends_detail_page.dart';
import '../page/friends/cat_friends_page.dart';
import '../page/friends/my_details/my_details_page.dart';
import '../page/friends/my_details/my_details_preview_page.dart';
import '../page/login/login_create_account_page.dart';
import '../page/login/login_setpwd_page.dart';
import '../page/login/login_welcome_page.dart';
import '../page/pair/pair_wifi_first/pair_wifi_first_page.dart';
import '../page/pet_profile_picker/pet_profile_picker_page.dart';
import '../page/place/map.dart';

class FRoute {
  static const String login = '/login';
  static const String register = '/register';
  static const String registerCode = '/register_code';
  static const String forgotPassword = '/forgot_password';
  static const String resetPassword = '/reset_password';
  static const String accountEditPage = '/accountEditPage';

  static const String splash = '/splash';

  static const String home = '/home';

  //新增cat相关页面
  static const String catInfo = '/cat_info';
  static const String catRegister = '/cat_register';
  static const String catUserRegister = '/UserCatRegisterPage';
  static const String account = '/account';
  static const String moreCat = '/more_cat';
  static const String light = '/light';
  static const String pair = '/pair';
  static const String pairFirst = '/pairFirst';
  static const String pairWifi = '/pairWifi';
  static const String pairWifiFirst = '/pairWifiFirst';
  static const String changeWifi = '/changeWifi';
  static const String changeHotspot = '/changeHotspot';
  static const String catLostCollection = '/catLostCollection';
  static const String catLostPublish = '/catLostPublish';
  static const String catLostItem = '/catLostItem';
  static const String catLostMain = '/catLostMain';

  static const String locationSelected = '/LocationSelectedPage';

  static const String setting = '/setting';
  static const String settingFinished = '/setting_finished';
  static const String settingStatus = '/setting_status';
  static const String settingStatusDefault = '/setting_status_default';

  static const String settingCellular = '/setting_cellular';
  static const String settingCollar = '/setting_collar';
  static const String settingPace = '/setting_pace';
  static const String settingTracking = '/setting_tracking';
  static const String dashBoard = '/dashBoard';
  static const String deviceRename = '/device_rename';
  static const String deviceSoftwareVersion = '/device_software_version';

  static const String catDetail = '/cat_detail'; //自己猫详情，可编辑
  static const String otherCatDetail = '/other_cat_detail'; //他人猫详情，不可编辑
  static const String album = '/album'; //图库
  static const String albumPhotoTaking = '/album_photo_taking'; //图库
  static const String otherAllCatInfo = '/otherAllCatInfo'; //他人猫详情

  //抽屉内容
  static const String about = '/about';
  static const String allCatInfo = '/all_cat_info';
  static const String cloud = '/cloud';
  static const String general = '/general';
  static const String help = '/help';
  static const String accountSecurity = '/account_security';

  //关注页面
  static const String follow = '/follow';

  //绑定邮箱
  static const String bindEmail = '/bindEmail';
  static const String rescuePage = '/rescuePage';
  static const String catFriendsPage = '/catFriendsPage';
  static const String catFriendsDetailPage = '/catFriendsDetailPage';
  static const String chatPage = '/chatPage';
  static const String createAccountPage = '/createAccountPage';
  static const String createAccountSetPwdPage = '/createAccountSetPwdPage';
  static const String myDetailPage = '/myDetailPage';
  static const String myDetailPreviewPage = '/myDetailPreviewPage';
  static const String petProfilePickerPage = '/petProfilePickerPage';
  static const String officialChatPage = '/officialchatPage';

  static List<GetPage> getPages = [
    GetPage(name: splash, page: () => SplashPage()),
    GetPage(name: login, page: () => LoginPage()),
    GetPage(name: register, page: () => RegisterPage()),
    GetPage(name: registerCode, page: () => RegisterCodePage()),
    GetPage(name: forgotPassword, page: () => ForgotPasswordPage()),
    GetPage(name: resetPassword, page: () => ResetPasswordPage()),
    GetPage(name: home, page: () => HomePage()),
    GetPage(name: catInfo, page: () => CatInfoPage()),
    GetPage(name: moreCat, page: () => MoreCatPage()),
    GetPage(name: pair, page: () => PairPage()),
    GetPage(name: pairFirst, page: () => PairFirstPage()),
    GetPage(name: pairWifi, page: () => PairWifiPage()),
    GetPage(name: pairWifiFirst, page: () => PairWifiFirstPage()),
    GetPage(name: light, page: () => LightPage()),
    GetPage(name: changeWifi, page: () => ChangeWifiPage()),
    GetPage(name: changeHotspot, page: () => ChangeHotspotPage()),
    GetPage(name: catRegister, page: () => CatRegisterPage()),
    GetPage(name: catUserRegister, page: () => UserCatRegisterPage()),
    GetPage(name: account, page: () => AccountPage()),
    GetPage(name: settingFinished, page: () => SettingFinishedPage()),
    GetPage(name: catDetail, page: () => CatDetailPage()),
    GetPage(name: otherCatDetail, page: () => OtherCatDetailPage()),
    GetPage(name: album, page: () => AlbumPage()),
    GetPage(name: albumPhotoTaking, page: () => AlbumPhotoTakingPage()),
    GetPage(name: otherAllCatInfo, page: () => OtherAllCatInfoPage()),
    GetPage(name: setting, page: () => SettingPage(() => {})),
    GetPage(name: settingStatus, page: () => SettingStatusPage()),
    GetPage(
        name: settingStatusDefault,
        page: () => SettingStatusDefaultPage(() => {})),
    GetPage(name: settingCellular, page: () => SettingCellularPage()),
    GetPage(name: settingPace, page: () => SettingPacePage()),
    GetPage(name: settingTracking, page: () => SettingTrackPage()),
    GetPage(name: dashBoard, page: () => DashBoard()),
    GetPage(name: deviceRename, page: () => DeviceRenamePage()),
    GetPage(
        name: deviceSoftwareVersion, page: () => DeviceSoftwareVersionPage()),
    GetPage(name: about, page: () => AboutPage()),
    GetPage(name: allCatInfo, page: () => AllCatInfoPage()),
    GetPage(name: cloud, page: () => CloudPage()),
    GetPage(name: general, page: () => GeneralPage()),
    GetPage(name: help, page: () => HelpPage()),
    GetPage(name: accountSecurity, page: () => AccountSecurityPage()),
    GetPage(name: follow, page: () => FollowPage()),
    GetPage(name: bindEmail, page: () => BindEmailPage()),
    GetPage(name: catLostCollection, page: () => CatLostCollectionPage()),
    GetPage(
      name: catLostItem,
      page: () => CatLostItemPage(),
    ),
    GetPage(
      name: catLostPublish,
      page: () => CatLostPublishPage(),
    ),
    GetPage(name: settingCollar, page: () => SettingCollarPage()),
    GetPage(name: catLostMain, page: () => CatLostDetailPage()),
    GetPage(name: rescuePage, page: () => RescuePage()),
    GetPage(name: catFriendsPage, page: () => CatFriendsPage()),
    GetPage(name: locationSelected, page: () => LocationSelectedPage()),
    GetPage(name: accountEditPage, page: () => AccountEditPage()),
    GetPage(name: catFriendsDetailPage, page: () => CatFriendsDetailPage()),
    GetPage(name: chatPage, page: () => ChatPage()),
    GetPage(name: officialChatPage, page: () => OfficialChatPage()),

    GetPage(name: createAccountPage, page: () => CreateAccountPage()),
    GetPage(name: createAccountSetPwdPage, page: () => CreateAccountSetPwdPage()),
    GetPage(name: myDetailPage, page: () => MyDetailPage()),
    GetPage(name: myDetailPreviewPage, page: () => MyDetailPreviewPage()),
    GetPage(name: petProfilePickerPage, page: () => PetProfilePickerPage()),

  ];

  static push(String name, {arguments, Function result}) {
    Get.toNamed(name, arguments: arguments).then((value) {
      result?.call(value);
    });
  }

  static offNamed(String name, {arguments, Function result}) {
    Get.offNamed(name, arguments: arguments).then((value) {
      result?.call(value);
    });
  }

  static offAllNamed(String name, {arguments, Function result}) {
    Get.offAllNamed(name, arguments: arguments).then((value) {
      result?.call(value);
    });
  }


  static offAndToNamed(String name, {arguments, Function result}) {
    Get.offAndToNamed(name, arguments: arguments).then((value) {
      result?.call(value);
    });
  }

  static offAll(String name) {
    Get.offAllNamed(name);
  }
}
