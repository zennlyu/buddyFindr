## 概述

- 协议主要以https+json的方式约定
- 包体文本均为utf-8编码
- 请求/响应包头 Content-Type: application/json
- 响应包格式分错误和正常报文
- 1）错误报文格式如：{"code":401,"reason":"UNAUTHORIZED","message":"JWT token is missing","metadata":{}}，客户端可以将reason和message字段显示出来
- 2）正常报文：即协议正常返回的数据
- code列表见文档末尾
- 请求增加http header Authorization: Bearer $access_token, 没有access_token可能导致UNAUTHORIZED错误
- 所有POST/PUT请求应对请求包体做签名，在请求头中携带头 FC-Sign: $sign
- 签名算法为hex(hmac_md5(secret_key, body))，其中secret_key=<REDACTED — rotate and inject via SIGN_SECRET>

## 测试环境（采用http测试）

API: [http://139.159.243.184](http://139.159.243.184/)

## 正式环境（使用https）

API: [https://api.cn.followcat.](https://api.followcat.me/)net

## 协议列表

### 一. 接口协议

1. #### GET /v1/zones

查询手机登录支持的地区

```Plaintext
{
    "list": [
        {"zone": "1", "en": "USA", "zh": "美国"},
        ......
    ]
}
```

1. #### POST /v1/third_login

第三方联合登录

```Plaintext
{
    "third_access_token": "***",   //第三方登录access_token
    "channel": 1,   //登录渠道，1：FB；2：GOOGLE
    "avt": ""    //第三方头像base64编码
    "pid": ""  //手机唯一标识
}

{
    "userid": "1469249563566018560",
    "access_token": "***",
    "refresh_token": "***"
}
```

1. #### POST /v1/email/vcode

发送验证码到邮箱（无需access_token）

```Plaintext
{
    "pid": "",  //浏览器唯一标识
    "email": ""
}

{
    "ok": true //true：成功；false: 失败
}
```

1. #### POST /v1/email/login

邮箱验证登录

```Plaintext
{
    "pid": "",  //手机唯一标识
    "email": "",  //邮箱
    "vcode": "" //验证码
}

正常返回如：
{
    "userid": "1469249563566018560",
    "access_token": "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJ1c2VyaWQiOiIxMTEiLCJleHAiOjE2Mzc4MzI3NDN9.HYYoD2ezTqj9hER-HVcAw5ejUSp11eFSy3RT-uBgr5Q",
    "refresh_token": "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJ1c2VyaWQiOiIxMTEiLCJleHAiOjE2MzgwMDU1NDN9.BjjRDGWLjG_nVXnzuXK9fUZrvhCXmH7Y-UPc4SOzOXM"
}
```

1. #### POST /v1/sms/vcode

发送短信验证码到手机

```Plaintext
{
    "zone": "+001",  //区号
    "phone": "***",  //手机号
    "pid": "***",  //手机唯一标识ID
    "lang": "EN"
}
```

1. #### POST /v1/sms/login

短信验证码登录

```Plaintext
{
    "zone": "+86",  //区号
    "phone": "135********",  //手机号
    "vcode": "8903"  //验证码
    "pid": "***",  //手机唯一标识ID
}

{
    "userid": 1469249563566018560,
    "access_token": "***",
    "refresh_token": "***"
}
```

1. #### POST /v1/refresh

刷新access_token

```Plaintext
请求：
{
    "client_ver": "1.0.1",  //客户端版本号
    "pid": "",  //手机唯一标识PID
    "userid": "1469249563566018560",
    "refresh_token": "222"
}

响应：
{
    "access_token": "***",
    "refresh_token": "***"
}
```

1. #### PUT /v1/user/{userid}

更新个人信息

```Plaintext
{
    "name": "",
    "zone": "",
    "phone": "",
    "email": ""
}
```

1. #### GET /v1/user/{userid}

获取个人信息

```Plaintext
{
    "userid": "",
    "name": "",  //name为空，标识用户还未编辑基本信息
    "zone": "",
    "phone": "",
    "email": ""
}
```

1. #### POST /v1/tag/{tag_id}

绑定吊牌信息（需要access_token）

```Plaintext
请求：
{
    "tag_id": 123456,
    "name": "haha",
    "avt": "http://***.jpg",
    "photos":["", ...], //图片
    "intro": "", //简介
    "zone": "",
    "phone": "",
    "email": "",
    "color": 1
}

正常返回如：
{
     "ok": true,  //true: 成功；false：失败
}
```

1. #### GET /v1/tag/{tag_id}?lo=11.111111&la=22.222222

获取吊牌信息

```Plaintext
请求参数：
lo: 手机定位的经度
la: 手机定位的维度

返回：
{
    "tag_id": 123456,
    "userid": 111,
    "name": "haha",
    "avt": "http://***.jpg",
    "intro": "",
    "photos":["", ...], //图片
    "zone": "",
    "phone": "",
    "email": "",
    "color": 1
}
```

1. #### PUT /v1/tag/{tag_id}/color

设置吊牌颜色

```Plaintext
请求：
{
    "color": 1
}

正常返回如：
{
     "ok": true,  //true: 成功；false：失败
}
```

1. #### PUT /v1/tag/{tag_id}/is_lost

打开吊牌丢失开关

```Plaintext
请求：
{
    "is_lost": 1  //开关，0:关闭；1:打开
}

正常返回如：
{
     "ok": true,  //true: 成功；false：失败
}
```

1. #### DELETE /v1/tag/{tag_id}

解绑吊牌信息（需要access_token）

```Plaintext
正常返回如：
{
     "ok": true,  //true: 成功；false：失败
}
```

1. #### GET /v1/tags

获取用户绑定的所有吊牌信息（需要access_token）

```Plaintext
正常返回如：
{
     "list": [
         {
             "tag_id": 111111,
             "name": "",
             "avt": "",
             "color": 1,
             "is_lost": 1,  //是否已丢失
         }
     ]
}
```

1. #### POST /v1/lost/{tag_id}

发布丢失信息

```Plaintext
{
    "title":"",
    "info": "",
    "reward": 100,  //悬赏金额
    "lost_ts": 1660033424 //丢失时间戳
    "lo": 80.1111111,
    "la": 71.2222222,
    "addr": "",  //地址信息
}

{
    "ok": true //true：成功；false: 失败
}
```

1. #### GET /v1/lost/{tag_id}?scan=1&lo=11.111111&la=22.222222

获取丢失信息

```Plaintext
请求参数：
scan: 是否通过扫码获取，0:否；1:是
lo: 手机定位的经度
la: 手机定位的维度

响应：
{
    "pet_id": , //pet_id为0，表示还未编辑该吊牌的丢失信息
    "zone": "",
    "phone": "",
    "email": "",
    "name": "",
    "avt": "",
    "intro": "",
    "photos":["", ...], //图片
    "title": "",  //title为""，表示还未编辑该吊牌的丢失信息
    "info": "",
    "reward": 100,  //悬赏金额
    "lost_ts": 1660033424 //丢失时间戳
    "lo": 80.1111111,
    "la": 71.2222222,
    "is_lost": 1   //是否打开已丢失开关，0:否；1:是
    "color": 1
}
```

1. #### POST /v1/upload/avt/{uuid}

上传头像

(uuid为空时，新增图片；用户添加操作要覆盖图片时，需要把uuid带过来覆盖原有图片)

```Plaintext
返回
{
    "path":"http://139.159.234.184/res/avt/1470672572998750208/2c7f83ab-fbc8-4c2f-aa9f-62c80ae6b09e"  //图片完整路径
}
```

命令行：curl -k "http://139.159.243.184/v1/upload/avt" -F"file=@test.png" -H"Authorization: Bearer access_token"

1. #### DELETE /v1/upload/avt/{uuid}

删除头像

```Plaintext
返回
{
    "ok": true
}
```

命令行：curl -k "http://139.159.243.184/v1/upload/avt" -F"file=@test.png" -H"Authorization: Bearer access_token"

1. #### POST /v1/upload/lostpet/{uuid}

上传丢失的宠物图片

(uuid为空时，新增图片；用户添加操作要覆盖图片时，需要把uuid带过来覆盖原有图片)

```Plaintext
返回
{
    "path":"http://139.159.234.184/res/lostpet/1470672572998750208/2c7f83ab-fbc8-4c2f-aa9f-62c80ae6b09e"  //图片完整路径
}
```

命令行：curl -k "http://139.159.243.184/v1/upload/lostpet" -F"file=@test.png" -H"Authorization: Bearer access_token"

1. #### GET /v1/avatars

获取系统头像

```Plaintext
正常返回如：
{
     "list": [
         {
             "categ": "cat",
             "avts": ["http://***", ......],
         },
         {
             "categ": "dog",
             "avts": ["http://***", ......],
         },
         ......
     ]
}
```

### 二. 扫码页面

1. #### GET /v1/sn/{tag_id}

登录用户需携带access_token

扫码（302 redirect，具体跳转逻辑参考流程图）

```Plaintext
如：
Location: http://***/tag/info.html?tag_id=1562280474850627584
```

### 三. 流程图

![img](https://followcat.feishu.cn/space/api/box/stream/download/asynccode/?code=ODBiNzE4NGMyYmRiMWRjZGY5YTMxOTYzZjAzMjFkOWJfWW9UYTlyeUtBVDBrTFdMVEhrcENrbU9aMUlud0FpdU1fVG9rZW46Ym94Y25XMk44RTVsYlBoQWhXRXl2dENleVZjXzE3MjM3NDcwMTU6MTcyMzc1MDYxNV9WNA)

![img](https://followcat.feishu.cn/space/api/box/stream/download/asynccode/?code=YjliYjM5MjE0YmQzZjJhZDFjMTdlMGY2ZGJjNzUzOTNfblRXUmtGeTZRRXpXUU9IelBTeVZMOTNQWTVjQ0FBRGNfVG9rZW46Ym94Y25YNWNhNXFsRFRkTWN0ZHczWHhXY2JiXzE3MjM3NDcwMTU6MTcyMzc1MDYxNV9WNA)