// ============================================================================
// api_paths.dart — the single source of truth for HTTP paths used by the app
// ============================================================================
// No other file may contain a '/v1/...' string literal (enforced by
// tool/api_path_check.dart in CI). Paths are pure string builders: they never
// read session state, so they are trivially testable.
//
// Known non-contract paths are marked TODO(API-03); they currently have no Go
// implementation and need a product decision (see docs/TASK_POOL.md).
// ============================================================================

class ApiPaths {
  ApiPaths._();

  // ---- auth / account ----
  static const checkEmail = '/v1/check_email';
  static const checkUser = '/v1/check_user';
  static const checkPhone = '/v1/check_phone'; // TODO(API-03): no Go route
  static const register = '/v1/register';
  static const loginPassword = '/v1/login';
  static const loginVCode = '/v1/login/vcode';
  static const smsLogin = '/v1/sms/login';
  static const smsSend = '/v1/sms/send';
  static const thirdLogin = '/v1/third_login';
  static const refresh = '/v1/refresh';
  static const resetUserPwd = '/v1/reset_user_pwd';
  static const fcmToken = '/v1/fcm_token';

  // ---- verification codes ----
  static const vcodeRegister = '/v1/vcode/register';
  static const vcodeLogin = '/v1/vcode/login';
  static const vcodeResetUserPwd = '/v1/vcode/reset_user_pwd';
  static const vcodeDetach = '/v1/vcode/detach';
  static const vcodeDeleteUser = '/v1/vcode/delete_user'; // TODO(API-03)
  static const vcodeDeletePet = '/v1/vcode/delete_pet'; // TODO(API-03)
  static const vcodeUpdateEmail = '/v1/vcode/update_email'; // TODO(API-03)
  static const vcodeUpdateAccount =
      '/v1/vcode/update_user_account'; // TODO(API-03)

  // ---- static reads ----
  static const zones = '/v1/zones';
  static const breeds = '/v1/breeds';
  static const avatarsPath = '/v1/avatars';
  static String avatars(Object? family, Object? shape) =>
      '$avatarsPath?family=$family&shape=$shape';

  // ---- user ----
  static String user(Object? userid) => '/v1/user/$userid';
  static String userPassword(Object? userid) => '/v1/user/$userid/pwd';
  static String userWifi(Object? userid) => '/v1/user/$userid/wifi';
  static String userHotspot(Object? userid) => '/v1/user/$userid/hotspot';
  static String userDelete(Object? userid, Object? vcode) =>
      '/v1/user/$userid?vcode=$vcode';
  static String conf(Object? userid) => '/v1/conf/$userid';

  // ---- pets ----
  static const petCreate = '/v1/pet';
  static String pet(Object? petId) => '/v1/pet/$petId';
  static String petDelete(Object? petId, Object? vcode) =>
      '/v1/pet/$petId?vcode=$vcode'; // TODO(API-03): Go uses DELETE /v1/pets/{id}
  static String petStatus(Object? petId) => '/v1/pets/$petId/status';
  static String pets(Object? userid) => '/v1/pets/$userid';
  static String petGpsUpload(Object? petId) =>
      '/v1/pet/$petId/gps'; // TODO(API-03): no Go route

  // ---- collar / gps ----
  static const collarBind = '/v1/collar';
  static String collar(Object? cid, {Object? vcode}) =>
      vcode == null ? '/v1/collar/$cid' : '/v1/collar/$cid?vcode=$vcode';
  static String collarMode(Object? cid) => '/v1/collar/$cid/mode';
  static String collarVisible(Object? cid) => '/v1/collar/$cid/visible';
  static String collarSnapshot(Object? cid) => '/v1/collar/$cid/snapshot';
  static String collarBuzz(Object? cid) => '/v1/collar/$cid/buzz';
  static String collarHotspot(Object? cid) => '/v1/collar/$cid/hotspot';
  static String collarBattery(Object? cid) => '/v1/collar/$cid/battery';
  static String collarReset(Object? cid) => '/v1/collar/$cid/reset';
  static String collars(Object? userid) => '/v1/collars/$userid';
  static String gps(Object? petId) => '/v1/gps/$petId';
  static String track(Object? petId) => '/v1/track/$petId';
  static const neighbours = '/v1/neighbours';
  static const nearbyLostPets = '/v1/neighbours/lost_pets';
  static String nearbyLostPetsAt(Object? lo, Object? la) =>
      '/v1/neighbours/lost_pets?lo=$lo&la=$la';

  // ---- pics ----
  static String pics(Object? userid) => '/v1/pics/$userid';
  static String pic(Object? picId) => '/v1/pic/$picId'; // GET only in Go
  static String picDelete(Object? picId) =>
      '/v1/pic/$picId'; // TODO(API-03): no Go DELETE route

  // ---- lost pets ----
  static const lostPublish = '/v1/lost';
  static String lost(Object? petId) => '/v1/lost/$petId';
  static String lostIsLost(Object? petId) =>
      '/v1/lost/$petId/is_lost'; // TODO(API-03): no Go route
  static const lostPets = '/v1/lost_pets';
  static const lostCollection = '/v1/lost_collection';
  static String lostCollections(Object? userid) =>
      '/v1/lost_collection/$userid';
  static String lostCollectionItem(Object? userid, Object? petId) =>
      '/v1/lost_collection/$userid/$petId';

  // ---- social ----
  static const following = '/v1/following';
  static String followingList(Object? petId) => '/v1/following/$petId';
  static String unfollow(Object? petId, Object? friendPetId) =>
      '/v1/following/$petId/$friendPetId';
  static String followers(Object? petId) => '/v1/follower/$petId';

  // ---- upload / push ----
  static String uploadLostPet(Object? uuid) => '/v1/upload/lostpet/$uuid';
  static String uploadAvatar(Object? uuid) => '/v1/upload/avt/$uuid';
  static String pushMessages(Object? pid) => '/v1/push_msg/$pid';
}
