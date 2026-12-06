class UserToken {
  String? userid;
  String? accessToken;
  String? refreshToken;

  UserToken({this.userid, this.accessToken, this.refreshToken});

  UserToken.fromJson(Map<String, dynamic> json) {
    userid = json['userid'];
    // The backend contract uses snake_case (access_token / refresh_token).
    // The camelCase fallbacks keep already-stored sessions readable.
    accessToken = json['access_token'] ?? json['accessToken'];
    refreshToken = json['refresh_token'] ?? json['refreshToken'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['userid'] = this.userid;
    data['access_token'] = this.accessToken;
    data['refresh_token'] = this.refreshToken;
    return data;
  }
}
