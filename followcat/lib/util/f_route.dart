import 'package:flutter/material.dart';
import 'package:followcat/page/about/about_page.dart';
import 'package:followcat/page/account_security/account_security_page.dart';
import 'package:followcat/page/album/album_page.dart';
import 'package:followcat/page/album_photo_taking/album_photo_taking_page.dart';
import 'package:followcat/page/bind_email/bind_email_page.dart';
import 'package:followcat/page/cat_detail/cat_detail_page.dart';
import 'package:followcat/page/cat_detail/other_cat_detail/other_cat_detail_page.dart';
import 'package:followcat/page/cat_info/cat_info_page.dart';
import 'package:followcat/page/cat_register/cat_register_page.dart';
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
import 'package:followcat/page/splash_page.dart';
import 'package:followcat/page/cat_lost_publish/cat_lost_publish_page.dart';
import 'package:followcat/page/setting_cellular/setting_cellular_page.dart';
import 'package:followcat/page/device_rename/device_rename.dart';
import 'package:followcat/util/nav.dart';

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

/// A named page understood by [FollowCatApp]'s GoRouter.
class FRouteDef {
  const FRouteDef({required this.name, required this.page});

  final String name;
  final Widget Function() page;
}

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
  static const String catLostPublish = '/catLostPublish';
  static const String catLostMain = '/catLostMain';

  static const String locationSelected = '/LocationSelectedPage';

  static const String setting = '/setting';

  static const String settingCellular = '/setting_cellular';
  static const String settingCollar = '/setting_collar';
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

  static List<FRouteDef> getPages = [
    FRouteDef(name: splash, page: () => const SplashPage()),
    FRouteDef(name: login, page: () => const LoginPage()),
    FRouteDef(name: register, page: () => const RegisterPage()),
    FRouteDef(name: registerCode, page: () => const RegisterCodePage()),
    FRouteDef(name: forgotPassword, page: () => const ForgotPasswordPage()),
    FRouteDef(name: resetPassword, page: () => const ResetPasswordPage()),
    FRouteDef(name: home, page: () => const HomePage()),
    FRouteDef(name: catInfo, page: () => const CatInfoPage()),
    FRouteDef(name: pair, page: () => const PairPage()),
    FRouteDef(name: pairWifi, page: () => const PairWifiPage()),
    FRouteDef(name: pairWifiFirst, page: () => const PairWifiFirstPage()),
    FRouteDef(name: light, page: () => LightPage()),
    FRouteDef(name: changeWifi, page: () => const ChangeWifiPage()),
    FRouteDef(name: catRegister, page: () => const CatRegisterPage()),
    FRouteDef(name: catUserRegister, page: () => const UserCatRegisterPage()),
    FRouteDef(name: account, page: () => const AccountPage()),
    FRouteDef(name: catDetail, page: () => const CatDetailPage()),
    FRouteDef(name: otherCatDetail, page: () => const OtherCatDetailPage()),
    FRouteDef(name: album, page: () => const AlbumPage()),
    FRouteDef(name: albumPhotoTaking, page: () => const AlbumPhotoTakingPage()),
    FRouteDef(name: otherAllCatInfo, page: () => const OtherAllCatInfoPage()),
    FRouteDef(name: setting, page: () => SettingPage(() => {})),
    FRouteDef(name: settingCellular, page: () => const SettingCellularPage()),
    FRouteDef(name: dashBoard, page: () => const DashBoard()),
    FRouteDef(name: deviceRename, page: () => const DeviceRenamePage()),
    FRouteDef(
        name: deviceSoftwareVersion,
        page: () => const DeviceSoftwareVersionPage()),
    FRouteDef(name: about, page: () => const AboutPage()),
    FRouteDef(name: general, page: () => const GeneralPage()),
    FRouteDef(name: help, page: () => const HelpPage()),
    FRouteDef(name: accountSecurity, page: () => const AccountSecurityPage()),
    FRouteDef(name: bindEmail, page: () => const BindEmailPage()),
    FRouteDef(
      name: catLostPublish,
      page: () => const CatLostPublishPage(),
    ),
    FRouteDef(name: settingCollar, page: () => SettingCollarPage()),
    FRouteDef(name: catLostMain, page: () => const CatLostDetailPage()),
    FRouteDef(name: rescuePage, page: () => const RescuePage()),
    FRouteDef(name: catFriendsPage, page: () => const CatFriendsPage()),
    FRouteDef(name: locationSelected, page: () => const LocationSelectedPage()),
    FRouteDef(name: accountEditPage, page: () => const AccountEditPage()),
    FRouteDef(
        name: catFriendsDetailPage, page: () => const CatFriendsDetailPage()),
    FRouteDef(name: chatPage, page: () => const ChatPage()),
    FRouteDef(name: officialChatPage, page: () => const OfficialChatPage()),
    FRouteDef(name: createAccountPage, page: () => const CreateAccountPage()),
    FRouteDef(
        name: createAccountSetPwdPage,
        page: () => const CreateAccountSetPwdPage()),
    FRouteDef(name: myDetailPage, page: () => const MyDetailPage()),
    FRouteDef(
        name: myDetailPreviewPage, page: () => const MyDetailPreviewPage()),
    FRouteDef(
        name: petProfilePickerPage, page: () => const PetProfilePickerPage()),
  ];

  static push(String name, {arguments, Function? result}) {
    Nav.toNamed(name, arguments: arguments).then((value) {
      result?.call(value);
    });
  }

  static offNamed(String name, {arguments, Function? result}) {
    Nav.offNamed(name, arguments: arguments).then((value) {
      result?.call(value);
    });
  }

  static offAllNamed(String name, {arguments, Function? result}) {
    Nav.offAllNamed(name, arguments: arguments).then((value) {
      result?.call(value);
    });
  }

  static offAndToNamed(String name, {arguments, Function? result}) {
    Nav.offAndToNamed(name, arguments: arguments).then((value) {
      result?.call(value);
    });
  }

  static offAll(String name) {
    Nav.offAllNamed(name);
  }
}
