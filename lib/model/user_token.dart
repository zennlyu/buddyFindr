class UserToken {
  String userid;
  String accessToken;
  String refreshToken;

  UserToken({this.userid, this.accessToken, this.refreshToken});

  UserToken.fromJson(Map<String, dynamic> json) {
    userid = json['userid'];
    accessToken = json['accessToken'];
    refreshToken = json['refreshToken'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['userid'] = this.userid;
    data['accessToken'] = this.accessToken;
    data['refreshToken'] = this.refreshToken;
    return data;
  }
}