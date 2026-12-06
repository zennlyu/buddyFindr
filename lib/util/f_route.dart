import 'package:followcat/page/about/about_page.dart';
import 'package:followcat/page/account_security/account_security_page.dart';
import 'package:followcat/page/album/album_page.dart';
import 'package:followcat/page/album_photo_taking/album_photo_taking_page.dart';
import 'package:followcat/page/bind_email/bind_email_page.dart';
import 'package:followcat/page/cat_detail/cat_detail_page.dart';
import 'package:followcat/page/cat_detail/other_cat_detail/other_cat_detail_page.dart';
import 'package:followcat/page/cat_info/cat_info_page.dart';
import 'package:followcat/page/cat_register/cat_register_page.dart';
import 'package:followcat/page/change_hotspot/change_hotspot_page.dart';
import 'package:followcat/page/change_wifi/change_wifi_page.dart';
import 'package:followcat/page/chat/chat_page.dart';
import 'package:followcat/page/dash_board/dash_board.dart';
import 'package:followcat/page/device_software_version/device_software_version.dart';
import 'package:followcat/page/forgot_password/forgot_password_page.dart';
import 'package:followcat/page/general/general_page.dart';
import 'package:followcat/page/help/help_page.dart';
import 'package:followcat/page/home/home_page.dart';
import 'package:followcat/page/login/login_page.dart';
import 'package:followcat/page/other_all_cat_info/other_all_cat_info_page.dart';
import 'package:followcat/page/pair/light/light_page.dart';
import 'package:followcat/page/pair/pair_page.dart';
import 'package:followcat/page/pair/pair_wifi/pair_wifi_page.dart';
import 'package:followcat/page/register/account/account_page.dart';
import 'package:followcat/page/register/register_code/register_code_page.dart';
import 'package:followcat/page/register/register_page.dart';
import 'package:followcat/page/reset_password/reset_password_page.dart';
import 'package:followcat/page/setting/setting_page.dart';
import 'package:followcat/page/setting_collar/setting_collar_page.dart';
import 'package:followcat/page/setting_pace/setting_pace_page.dart';
import 'package:followcat/page/splash_page.dart';
import 'package:followcat/page/cat_lost_item/cat_lost_item_page.dart';
import 'package:followcat/page/cat_lost_publish/cat_lost_publish_page.dart';
import 'package:followcat/page/setting_cellular/setting_cellular_page.dart';
import 'package:followcat/page/device_rename/device_rename.dart';
import 'package:followcat/compat/getx_shim.dart';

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
import '../page/pair/pair_wifi_first/pair_wifi_first_page.dart';
import '../page/pet_profile_picker/pet_profile_picker_page.dart';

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
  static const String light = '/light';
  static const String pair = '/pair';
  static const String pairWifi = '/pairWifi';
  static const String pairWifiFirst = '/pairWifiFirst';
  static const String changeWifi = '/changeWifi';
  static const String changeHotspot = '/changeHotspot';
  static const String catLostPublish = '/catLostPublish';
  static const String catLostItem = '/catLostItem';
  static const String catLostMain = '/catLostMain';

  static const String locationSelected = '/LocationSelectedPage';

  static const String setting = '/setting';

  static const String settingCellular = '/setting_cellular';
  static const String settingCollar = '/setting_collar';
  static const String settingPace = '/setting_pace';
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
  static const String general = '/general';
  static const String help = '/help';
  static const String accountSecurity = '/account_security';

  //关注页面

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
    GetPage(name: splash, page: () => const SplashPage()),
    GetPage(name: login, page: () => const LoginPage()),
    GetPage(name: register, page: () => const RegisterPage()),
    GetPage(name: registerCode, page: () => const RegisterCodePage()),
    GetPage(name: forgotPassword, page: () => const ForgotPasswordPage()),
    GetPage(name: resetPassword, page: () => const ResetPasswordPage()),
    GetPage(name: home, page: () => const HomePage()),
    GetPage(name: catInfo, page: () => CatInfoPage()),
    GetPage(name: pair, page: () => const PairPage()),
    GetPage(name: pairWifi, page: () => const PairWifiPage()),
    GetPage(name: pairWifiFirst, page: () => const PairWifiFirstPage()),
    GetPage(name: light, page: () => LightPage()),
    GetPage(name: changeWifi, page: () => const ChangeWifiPage()),
    GetPage(name: changeHotspot, page: () => const ChangeHotspotPage()),
    GetPage(name: catRegister, page: () => const CatRegisterPage()),
    GetPage(name: catUserRegister, page: () => const UserCatRegisterPage()),
    GetPage(name: account, page: () => AccountPage()),
    GetPage(name: catDetail, page: () => const CatDetailPage()),
    GetPage(name: otherCatDetail, page: () => const OtherCatDetailPage()),
    GetPage(name: album, page: () => const AlbumPage()),
    GetPage(name: albumPhotoTaking, page: () => const AlbumPhotoTakingPage()),
    GetPage(name: otherAllCatInfo, page: () => OtherAllCatInfoPage()),
    GetPage(name: setting, page: () => SettingPage(() => {})),
    GetPage(name: settingCellular, page: () => const SettingCellularPage()),
    GetPage(name: settingPace, page: () => const SettingPacePage()),
    GetPage(name: dashBoard, page: () => const DashBoard()),
    GetPage(name: deviceRename, page: () => const DeviceRenamePage()),
    GetPage(
        name: deviceSoftwareVersion,
        page: () => const DeviceSoftwareVersionPage()),
    GetPage(name: about, page: () => AboutPage()),
    GetPage(name: general, page: () => GeneralPage()),
    GetPage(name: help, page: () => HelpPage()),
    GetPage(name: accountSecurity, page: () => AccountSecurityPage()),
    GetPage(name: bindEmail, page: () => const BindEmailPage()),
    GetPage(
      name: catLostItem,
      page: () => const CatLostItemPage(),
    ),
    GetPage(
      name: catLostPublish,
      page: () => const CatLostPublishPage(),
    ),
    GetPage(name: settingCollar, page: () => SettingCollarPage()),
    GetPage(name: catLostMain, page: () => const CatLostDetailPage()),
    GetPage(name: rescuePage, page: () => const RescuePage()),
    GetPage(name: catFriendsPage, page: () => CatFriendsPage()),
    GetPage(name: locationSelected, page: () => const LocationSelectedPage()),
    GetPage(name: accountEditPage, page: () => const AccountEditPage()),
    GetPage(
        name: catFriendsDetailPage, page: () => const CatFriendsDetailPage()),
    GetPage(name: chatPage, page: () => const ChatPage()),
    GetPage(name: officialChatPage, page: () => const OfficialChatPage()),
    GetPage(name: createAccountPage, page: () => const CreateAccountPage()),
    GetPage(
        name: createAccountSetPwdPage,
        page: () => const CreateAccountSetPwdPage()),
    GetPage(name: myDetailPage, page: () => MyDetailPage()),
    GetPage(name: myDetailPreviewPage, page: () => MyDetailPreviewPage()),
    GetPage(
        name: petProfilePickerPage, page: () => const PetProfilePickerPage()),
  ];

  static push(String name, {arguments, Function? result}) {
    Get.toNamed(name, arguments: arguments).then((value) {
      result?.call(value);
    });
  }

  static offNamed(String name, {arguments, Function? result}) {
    Get.offNamed(name, arguments: arguments).then((value) {
      result?.call(value);
    });
  }

  static offAllNamed(String name, {arguments, Function? result}) {
    Get.offAllNamed(name, arguments: arguments).then((value) {
      result?.call(value);
    });
  }

  static offAndToNamed(String name, {arguments, Function? result}) {
    Get.offAndToNamed(name, arguments: arguments).then((value) {
      result?.call(value);
    });
  }

  static offAll(String name) {
    Get.offAllNamed(name);
  }
}
