## 概述

- 协议主要以https+json的方式约定

- 包体文本均为utf-8编码

- 请求/响应包头 Content-Type: application/json

- 响应包格式分错误和正常报文

  1）错误报文格式如：{"code":401,"reason":"UNAUTHORIZED","message":"JWT token is missing","metadata":{}}，客户端可以将reason和message字段显示出来

  2）正常报文：即协议正常返回的数据

- code列表见文档末尾

- 请求增加http header Authorization: Bearer $access_token, 没有access_token可能导致UNAUTHORIZED错误

- 所有POST/PUT请求应对请求包体做签名，在请求头中携带头 FC-Sign: $sign

- 签名算法为hex(hmac_md5(secret_key, body))，其中secret_key=<REDACTED — rotate and inject via SIGN_SECRET>

## 测试环境（采用http测试）

API: [http://139.159.243.184](http://139.159.243.184/)

资源: [http://139.159.243.184](http://139.159.243.184/)

## 正式环境（使用https）

API: [http://139.159.243.184](http://139.159.243.184/)

资源: [http://139.159.243.184](http://139.159.243.184/)

API: [https://api.followcat.me](https://api.followcat.me/)

资源: [https://res.followcat.me](https://res.followcat.me/)

## 协议列表

### 一. 用户管理

(注：协议1-6请求头无需access_token)

#### 1. POST /v1/check_email

邮箱检查去重

```
{
    "email": "",
    "pid": "",  //手机唯一标识
}

正常返回如：
{
     "ok": true,  //true: 可用；false：不可用
}
```

#### 2. POST /v1/check_user

用户ID检查去重

```
{
    "user": "",
    "pid": "",  //手机唯一标识
}

正常返回如：
{
     "ok": true,  //true: 可用；false：不可用
}
```

#### 3. POST /v1/register

邮箱注册

```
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

#### 4. POST /v1/login/vcode

邮箱验证码登录

```
{
    "pid": "",  //手机唯一标识
    "email": "",
    "vcode": "8903"  //验证码
}

{
    "userid": 1469249563566018560,
    "access_token": "***",
    "refresh_token": "***"
}
```

#### 5. POST /v1/login

密码登录

```
{
    "user": "test@163.com",  //用户ID或邮箱
    "pwd": "123456",  //密码
    "pid": ""  //手机唯一标识
}

正常返回如：
{
    "userid": "1469249563566018560",
    "access_token": "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJ1c2VyaWQiOiIxMTEiLCJleHAiOjE2Mzc4MzI3NDN9.HYYoD2ezTqj9hER-HVcAw5ejUSp11eFSy3RT-uBgr5Q",
    "refresh_token": "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJ1c2VyaWQiOiIxMTEiLCJleHAiOjE2MzgwMDU1NDN9.BjjRDGWLjG_nVXnzuXK9fUZrvhCXmH7Y-UPc4SOzOXM"
}

错误返回如：
{
    "code":500,
    "reason":"LOGIN_FAILED",
    "message":"invalid password",
    "metadata":{}
}
```

命令行：curl -d'{"[user":"222@163.com](http://mailto:user"%3A"222@163.com/)", "pwd":"222"}' "https://api.followcat.me/v1/login" -H "FC-Sign: e3b24794b57047f5205cea34977d24fe" -H "Content-Type: application/json"

#### 6. GET /v1/zones

查询手机登录支持的地区

```
{
    "list": [
        {zone": "1", "en": "USA", "zh": "美国"},
        ......
    ]
}
```

#### 7. POST /v1/sms/send

发送短信验证码到手机

```
{
    "zone": "+001",  //区号
    "phone": "***",  //手机号
    "pid": "***",  //手机唯一标识ID
    "lang": "EN"
}
```

#### 8. POST /v1/sms/login

短信验证码登录

```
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

#### 9. POST /v1/third_login

第三方联合登录

```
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

#### 10. POST /v1/refresh

刷新access_token

```
{
    "client_ver": "1.0.1",  //客户端版本号
    "pid": "",  //手机唯一标识PID
    "userid": "1469249563566018560",
    "refresh_token": "222"
}


{
    "access_token": "***",
    "refresh_token": "***"
}
```

#### 11. PUT /v1/user/{userid}

更新个人信息

```
{
    "name": "",
    "avt": "/avt/1470672572998750208/745d81bd-ab2d-48df-8546-206620f2694e.jpg",   //仅包含url路径
    "phone": "",
    "email": "",
    "birthday": ""
}
```

命令行：
curl -X PUT -d'{"name":"lucy", "phone":"135000000", "[email":"test@163.com](http://mailto:email"%3A"test@163.com/)", "birthday":"2000-10-10"}' "https://api.followcat.me/v1/user/1470672572998750208" -H"Authorization: Bearer eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJ1c2VyaWQiOjE0NzA2NzI1NzI5OTg3NTAyMDgsImV4cCI6MTYzOTcwNzk2Mn0.RhyxsC378Ky1c_Wt2Q9A6zuPAemV70uxpYk0cVeq7sU" -H"Content-Type: application/json" -H"FC-Sign: cc200f8219f21a0770fdec1f2a12adb1"

#### 12. GET /v1/user/{userid}

获取个人信息

```
{
    "userid": "",
    "name": "",
    "avt": "",
    "phone": "",
    "email": "",
    "birthday": ""
    "wifis": [],
    "hotspots": [],
    "has_pwd": true  //是否已设置密码
}
```

#### 13. DELETE /v1/user/{userid}?vcode=111111

注销账号
vcode：验证码

#### 13. POST /v1/pet

添加宠物信息

```
{
    "name": "",
    "avt": "",
    "birthday": "2021-08-10",
    "gender": 1,  //1：公(未阉)；2：母 (未绝育)；3：公 (阉)；4：母(绝育)
    "breed": "" ,  //品种
    "weight": 12.11  //体重
    "cert": "http://***"
    "family": 0,  //种类，0:猫；1:狗
    "photos": ["", ...]
}

{
    "pet_id": "aaa"
}
```

#### 14. GET /v1/pet/{pet_id}

获取宠物信息

```
{
    "name": "",
    "avt": "",
    "birthday": "",
    "gender": 1,
    "breed": "" ,
    "weight": 12.11,  //体重,单位kg
    "cert": "http://***",
    "status": "mating"  //状态
    "family": 0,  //种类，0:猫；1:狗
    "photos": ["", ...]
}
```

#### 15. PUT /v1/pet/{pet_id}

更新宠物信息

```
{
    "name": "",
    "avt": "",
    "birthday": "2021-08-10",
    "gender": 1,
    "breed": "" ,
    "weight": 12.11  //体重
    "cert": "http://***"
    "family": 0,  //种类，0:猫；1:狗
    "photos": ["", ...]
}
```

#### 16. PUT /v1/pets/{pet_id}/status

更新宠物动态

```
{
    "status": "mating"
}
```

#### 17. GET /v1/pets/{userid}

查询用户下的宠物

```
{
    "list": [
        {
            "petId": "1470280143753711616",
            "name": "mimi",
            "avt": "",
            "birthday": "2020-12-10",
            "gender": 1,
            "breed": "golden british shorthair",
            "weight": 10.11,
            "cert": "",
            "status": "",
            "family": 0,  //种类，0:猫；1:狗
            "photos": ["", ...]
        },
        ......
    ]
}
```

#### 18. DELETE /v1/pets/{pet_id}

删除用户下的宠物

#### 18. POST /v1/upload/avt/{uuid}

上传头像
(uuid为空时，新增图片；用户添加操作要覆盖图片时，需要把uuid带过来覆盖原有图片)

```
返回
{
    "path":"http://139.159.234.184/res/avt/1470672572998750208/2c7f83ab-fbc8-4c2f-aa9f-62c80ae6b09e"  //图片完整路径
}
```

命令行：curl -k "http://139.159.243.184/v1/upload/avt" -F"file=@test.png" -H"Authorization: Bearer access_token"

#### 19. POST /v1/upload/lostpet/{uuid}

上传丢失的宠物图片
(uuid为空时，新增图片；用户添加操作要覆盖图片时，需要把uuid带过来覆盖原有图片)

```
返回
{
    "path":"http://139.159.234.184/res/lostpet/1470672572998750208/2c7f83ab-fbc8-4c2f-aa9f-62c80ae6b09e"  //图片完整路径
}
```

命令行：curl -k "http://139.159.243.184/v1/upload/lostpet" -F"file=@test.png" -H"Authorization: Bearer access_token"

#### 19. GET /v1/breeds?lang=EN

查询品种
参数lang(EN: 英文；ZH: 中文)

```
{
    "cat": [
        {
            "id": 1,
            "breed": "阿比西尼亚猫"
        },
        ......
    ],
    "dog": [
        {
            "id": 47,
            "breed": "艾芬笃宾犬"
        },
        ......
    ]
}
```

#### 20. PUT /v1/conf/{userid}

更新用户配置

```
{
    "lang": "English",  //语言，English/Chinese
    "measure": 1,  //计量单位，0: 英制+磅; 1: 米+千克
    "recv_offical": 1  //是否接受官方推送，0: 不接受；1: 接受
    "recv_chat": 1  //是否接受用户消息，0: 不接受；1: 接受
}
```

#### 21. GET /v1/conf/{userid}

获取用户配置

```
{
    "lang": "en_US",  //语言，en_US/zh_CN
    "measure": 1,  //计量单位，0: 英制+磅; 1: 米+千克
    "recv_offical": 1  //是否接受官方推送，0: 不接受；1: 接受
    "recv_chat": 1  //是否接受用户消息，0: 不接受；1: 接受
}
```

#### 22. PUT /v1/fcm_token

更新fcm_token

```
{
    "pid": "",  //手机唯一标识
    "platform": 1, //手机系统，1:android; 2:ios
    "fcm_token": ""
}

{
    "ok": true
}
```

#### 23. PUT /v1/user/{userid}/wifi

更新wifi (最多三个热点，每次执行时覆盖)

```
{
    "wifis":[
        {"name": "", "ssid": "", "pwd": ""},
        ...
    ],
    "cid": ""  //默认同步到所有设备；若cid不为空，表示该cid已配网，该cid不用同步
}
```

#### 24. PUT /v1/user/{userid}/hotspot

更新hotspot (最多三个热点，每次执行时覆盖)

```
{
    "hotspots":[
        {"name": "", "ssid": "", "pwd": ""},
        ...
    ]
}
```

#### 25. POST /v1/vcode/register

注册邮箱发送验证码（无需access_token）

```
{
    "pid": "",  //手机唯一标识
    "email": ""
}

{
    "ok": true //true：成功；false: 失败
}
```

#### 26. POST /v1/vcode/login

邮箱登录发送验证码（无需access_token）

```
{
    "pid": "",  //手机唯一标识
    "email": ""
}

{
    "ok": true //true：成功；false: 失败
}
```

#### 27. POST /v1/vcode/reset_user_pwd

初次设置/忘记密码时发送验证码（无需token）

```
{
    "pid": "",  //手机唯一标识
    "email": ""
}

{
    "ok": true //true：成功；false: 失败
}
```

#### 28. POST /v1/vcode/detach

解绑设备发送验证码（需要token）

```
{
    "pid": "",  //手机唯一标识
    "cid": ""  //需解绑的设备ID
}

{
    "ok": true //true：成功；false: 失败
}
```

#### 29. PUT /v1/user/{userid}/pwd

修改密码（需要token）

```
{
    "old_pwd": "",  //旧密码
    "new_pwd": "",  //新密码
}

{
    "ok": true //true：成功；false: 失败
}
```

#### 30. POST /v1/reset_user_pwd

初次设置密码/忘记密码后重新设置（无需token）

```
{
    "email": "",
    "vcode": "",   //初次设置/忘记密码需要用验证码验证
    "pwd": "",  //新密码
}

{
    "ok": true //true：成功；false: 失败
}
```

#### 31. POST /v1/lost

发布丢失信息

```
{
    "pet_id": 1471356116662226944, //从宠物列表选中的pet_id不为0
    "owner": "",
    "zone": "",
    "phone": "",
    "email": "",
    "avt": "",
    "name": "",
    "photos": [],
    "title": "",
    "info": "",
    "lost_ts": 1664194310,
    "lo": 11.111111,
    "la": 22.222222,
    "reward": 100,  //悬赏金额
}

{
    "ok": true //true：成功；false: 失败
}
```

#### 32. GET /v1/lost/{pet_id}

获取丢失信息

```
{
    "phone": "",
    "email": "",
    "info": "",
    "reward": 100,  //悬赏金额
    "photos":["", ...], //图片
    "share_track": 1 , //是否共享轨迹
    "lost_ts": 1660033424 //丢失时间戳
    "lo": 80.1111111,
    "la": 71.2222222,
}
```

#### 33. DELETE /v1/lost/{pet_id}

删除丢失信息

#### 34. GET /v1/lost_pets

获取用户丢失宠物列表

```
{
    "list": [
        {
            "pet_id": "",  //丢失的pet_id
            "family": 0, //种类，0:猫；1:狗
            "name": "", 
            "avt": "",
            "breed": "",
            "phone": "",
            "reward": 100, //悬赏金额
            "lo": 77.111111,
            "la": 88.222222,
            "distance": 3.5, //距离，单位为km
        },
        ...
    ]
}
```

#### 35. GET /v1/neighbours/lost_pets

获取附近丢失列表

```
?lo=***&la=***&radius=5
lo，la为用户当前的经纬度
radius为半径，单位为km

{
    "list": [
        {
            "userid": ,  //丢失用户userid
            "pet_id": ,  //丢失的pet_id
            "family": 0, //种类，0:猫；1:狗
            "name": "", 
            "avt": "",
            "breed": "",
            "phone": "",
            "reward": 100, //悬赏金额
            "lo": 77.111111,
            "la": 88.222222,
            "distance": 3.5, //距离，单位为km
        },
        ...
    ]
}
```

#### 35. POST /v1/lost_collection

收藏丢失信息

```
{
    "userid": 111,
    "pet_id": 222
}
```

#### 36. DELETE /v1/lost_collection/{userid}/{pet_id}

取消收藏丢失信息

#### 37. GET /v1/lost_collection/{userid}

获取用户收藏的丢失信息

```
?lo=***&la=***&page_num=1&page_size=10
lo，la为用户当前的经纬度

{
    "list": [
        {
            "pet_id": "",  //丢失的pet_id
            "family": 0, //种类，0:猫；1:狗
            "name": "", 
            "avt": "",
            "phone": "",
            "reward": 100, //悬赏金额
            "distance": 3.5, //距离，单位为km
        },
        ...
    ]
}
```

### 二. 设备管理

#### 1. POST /v1/collar

绑定设备

```
{
    "cid": "", //项圈ID
    "userid": "",
    "pet_id": ""
}
```

#### 2. PUT /v1/collar/{cid}/mode

设置项圈工作模式

```
{
    "mode": 1  //项圈工作模式，0：普通模式；1：省电模式；2：高频模式
}
```

#### 3. PUT /v1/collar/{cid}/visible

设置项圈是否可见

```
{
    "visible": 1  //项圈可见性，0：不可见；1：可见；
}
```

#### 4. PUT /v1/collar/{cid}/snapshot

控制项圈拍照

```
{
    "type": 1,  //表示拍照的像素，0：30w 1：120w 2：200w
    "flash": 2  //设置闪光灯开启/关闭，0关闭、1开启、2自动
}

{
    "pic_id": "8cb2f6fa-7c11-4051-bc80-5db81d6ced2f"
}
```

#### 5. PUT /v1/collar/{cid}/buzz

控制项圈蜂鸣器

```
{
    "open": 1,  //开关，1:开；0:关
}
```

#### 6. PUT /v1/collar/{cid}/hotspot

控制项圈连接wifi/热点

```
{
    "type": 1,  "type": 1,  //类型，1: 设置wifi(无需同步到硬件)；2: 设置热点（同步到硬件），3:修改wifi（同步到硬件）
    "hotspots":[
        {"name": "", "ssid": "", "pwd": ""},
        ...
    ],
}
```

#### 7. PUT /v1/collar/{cid}/battery

更新项圈当前电量

```
{
    "ts": 1638239149
}
```

#### 8. PUT /v1/collar/{cid}/reset

项圈复位

```
{
    "ts": 1638239149
}
```

#### 9. DELETE /v1/collar/{cid}?vcode=***

解绑设备

### 三. 项圈GPS数据和图片展示

#### 1. GET /v1/collars/{userid}

获取用户管理的项圈

```
{
    "list": [
        {
            "cid": "",  //项圈ID
            "mode": 1,  //项圈工作模式，0：普通模式；1：高频模式
            "battery": 85,  //剩余电量
            "pet_id": "",   //绑定的宠物ID
            "name": "",
            "avt": "",
            "visible": 1,  //项圈可见性
            "registered": 1,  //设备是否已注册，0: 未注册；1: 已注册
            "wifis": [],
            "hotspots": [],
            "network": 2  //网络连接类型，1: wifi; 2: 4G;
            "version": "1.0.1",
            "ts": 1654160550  //绑定时间
            "online": true,  //是否在线，true: 在线；false：离线
        },
        ......
    ]
}
```

#### 2. GET /v1/collar/{cid}

获取指定项圈

```
{
    "cid": "",  //项圈ID
    "mode": 1,  //项圈工作模式，0：普通模式；1：高频模式
    "battery": 85,  //剩余电量
    "pet_id": "",   //绑定的宠物ID
    "name": "",
    "avt": "",
    "visible": 1,  //项圈可见性
    "registered": 1,  //设备是否已注册，0: 未注册；1: 已注册
    "network": 2  //网络连接类型，1: wifi; 2: 4G;
    "version": "1.0.1",
    "ts": 1654160550  //绑定时间
}
```

#### 2. GET /v1/gps/{pet_id}

获取我的猫的定位信息

```
{
    "pet": {
        "pet_id": "",
        "name": "",
        "avt": "",
        "status": "mating"
    },
    "gps": {
        "cid": "",   //项圈id
        "longitude": 100.11,
        "latitude": 30.23,
        "status": 1,  //项圈是否工作
        "mode": 1, //项圈工作模式
    }
}
```

#### 3. GET /v1/neighbours

获取周边猫的位置(按条件筛选)

```
?family=0&lo=***&la=***&breed=***&gender=***&min_age=***&max_age=***&radius=5
其中family, longitude和latitude必填，其他字段可选
radius为半径，单位为km

{
    "list": [
        {
            "pet": {  //宠物信息
                "pet_id": "",
                "name": "",
                "avt": "",
                "status": "mating"  //动态
            },
            "gps": {  //项圈信息
                "cid": "",   //项圈id
                "longitude": 80.1111111,
                "latitude": 71.2222222,
            },
            "user": {  //所属用户
                "userid": "",
                "recv_chat": 1,  //是否接受用户消息
            }
        },
        ......
    ],
}
```

#### 3. GET /v1/track/{pet_id}

获取设备最近时间的轨迹

```
?duration=24
duration: 时长，单位为小时

{
    "list": [
        {
            "longitude":,
            "latitude": ,
            "ts": 
        },
        ......
    ]
}
```

#### 4. 生成活动领域(待定)

#### 5. GET /v1/pic/{pic_id}

获取指定抓拍图片

```
{
    "pic_id": "8bb2f6fa-7c11-4051-bc80-5db81d6ced2f",
    "userid": 1470672572998750208,
    "cid": "121212",
    "path": "/pic/1470672572998750208/8bb2f6fa-7c11-4051-bc80-5db81d6ced2f.png",
    "location": {
        "lo": 80.1111111,
        "la": 71.2222222,
        "ts": "1640347123"
    }
}
```

#### 6. GET /v1/pics/{userid}

获取用户图库

```
?cid=121212&page_num=1&page_size=10    //cid可为空

{
    "list": [
        {
            "picId": "9fb2f6fa-7c11-4051-bc80-5db81d6ced2f",
            "userid": "1470672572998750208",
            "cid": "121212",
            "path": "/avt/1470672572998750208/9fb2f6fa-7c11-4051-bc80-5db81d6ced2f.png",
            "location": {
                "lo": 88.1111111,
                "la": 70.2222222,
                "ts": "1640320871"
            }
        },
        {
            "picId": "8fb2f6fa-7c11-4051-bc80-5db81d6ced2f",
            "userid": "1470672572998750208",
            "cid": "121212",
            "path": "/pic/1470672572998750208/8fb2f6fa-7c11-4051-bc80-5db81d6ced2f.png",
            "location": {
                "lo": 88.1111111,
                "la": 70.2222222,
                "ts": "1640340290"
            }
        }
    ]
}
```

### 四. 社交

#### A). 关注/取关

##### 1. POST /v1/following

关注

```
{
    "pet_id": 1470672572998750208,
    "friend_pet_id": 1471303620497510400
}

{
    "ok": true
}
```

##### 2. DELETE /v1/following/{pet_id}/{friend_pet_id}

取关

```
{
    "ok": true
}
```

##### 3. GET /v1/following/{pet_id}

关注列表

```
{
    "list": [
        {
            "userid": "",
            "user_name": "",
            "pet_id": "",
            "name": "",
            "avt": "",
            "breed":"",
            "lo":11.111111,
            "la":22.222222,
        }
    ]
}
```

##### 4. GET /v1/follower/{pet_id}

粉丝列表

```
{
    "list": [
        {
            "userid": "",
            "user_name": "",
            "pet_id": "",
            "name": "",
            "avt": "",
            "breed":"",
            "lo":11.111111,
            "la":22.222222,
        }
    ]
}
```

##### 5. POST /v1/blocked

拉黑

```
{
    "pet_id": 1470672572998750208,
    "friend_pet_id": 1471303620497510400
}

{
    "ok": true
}
```

##### 6. GET /v1/blocked/{pet_id}

黑名单列表

```
{
    "list": [
        {
            "userid": "",
            "user_name": "",
            "pet_id": "",
            "name": "",
            "avt": "",
        }
    ]
}
```

#### B). 聊天（使用websocket实现）

##### 1. websocket建连

wss://api.followcat.me/v1/chat/ws

注：以下协议采用websocket协议的二进制格式进行通信，其中数据为json格式

##### 2. handshake

握手

```
{
    "cmd": "handshake",
    "access_token": ""  //jwt access_token
}

{
    "code": 0,               //int, 错误码，0:成功；其他：见错误码表，服务端主动断连
    "message": "success",	  //string, 错误信息
    "cmd": "handshake"
}
```

##### 3. get_chat_list

获取聊天列表(按时间倒序排序)

```
{
    "cmd": "get_chat_list",
    "last_dialog": "",
    "last_ts": ,
    "page": 1,  //页号，从第一页开始
    "size": 20
}


{
    "code": 0,
    "message": "success",
    "cmd": "get_chat_list",
    "data": {
        "total_page": 20,  //总页数
        "list"：[
            {
                "sender": {"userid":1470672572998750208, "pet_id":1471356116662226944, "name":"", "avt":""},
                "recipient": {"userid":1471303620497510400, "pet_id":1484199740592623616, "name":"", "avt":""},
                "latest_msg":"",  //最近一条消息
                "unread_flag": true,  //未读消息标记，true：有未读消息
                "ts": 1635148286111 //时间戳，单位为毫秒
            },
            ......
        ]
    }
}
```

##### 4. get_dialog

获取聊天记录(按时间倒序排序)

```
{
    "cmd": "get_dialog",
    "sender": {"userid":100034232082123, "pet_id":1471356116662226944},
    "recipient": {"userid":100041774882722, "pet_id": 1484199740592623616},
    "last_ts": 1539936031000,  //int64，时间戳以ms为单位, （第一次打开会话时为0，返回最近的消息；查看历史消息时为上一条消息的时间戳，返回最近发送和接收的size条消息）
    "size": 10 //int, 消息数
    "last_mid": "333333"   //上次请求中，时间最早的记录对应的消息ID；首次为空
}

{
    "code": 0,
    "message": "success",
    "cmd": "get_dialog",
    "data": {
	    "list": [{
		    "mid": "111",
		    "send": true,  //消息类型，true: 发送；false: 接收
		    "msg_type": "text",
		    "msg": {},  //消息
		    "ts": 1635148286111
	    }]
    }
}
```

##### 5. send_msg

APP发送消息

```
请求：
{
    "cmd": "send_msg",
    "sender": {"userid": 1470672572998750208, "pet_id":1471356116662226944},
    "recipient":{"userid":1471303620497510400, "pet_id":1484199740592623616},
    "msg_type": "text",   //消息类型，text，image
    "msg": {}  //格式如下
}

msg_type为text时，msg格式如：
{
    "text": "hello",  //文本消息
}

msg_type为image时，msg格式如：
{
    "attachments": [   //附件，目前只支持图片类型
        {
            "type":"image",
            "payload": {
                "url": "http://..."
            }
        },
        ......
    ]
}

返回：
{
    "code": 0,
    "message": "success",
    "cmd": "send_msg",
    "data": {
        "mid": "222222"  //消息ID
    }
}
```

##### 6. push_msg

推送消息到APP（有新消息到来时，由服务器主动推送）

```
{
    "cmd": "push_msg",
    "data": {
        "list": [
            {
                "mid": "222222",
                "sender": {"userid":1470672572998750208, "pet_id":1471356116662226944, "name":"", "avt":""},
                "recipient": {"userid":1471303620497510400, "pet_id":1484199740592623616, "name":"", "avt":""},
                "msg_type": "text",
                "msg": {"text": "hello"},
                "send": true,  //消息类型，true: 发送；false: 接收
                "ts": 1635148286111  //时间戳，单位为毫秒
            },
            ......
        ]
    }
}
```

### 五. 消息推送

#### 1. 官方消息（FCM数据载荷）

```
{
    "title": "",
    "text": "",
    "image_url": ""
}
```

#### 2. GET /v1/push_msg/{pid}?page=1&size=10

查询消息列表

```
{
    "list": [
        {
            "mid": 111,
            "title": "",
            "text": "",
            "image_url": "",
            "ts":  //ms
        }
    ]
}
```

### 六. 设备消息通知（websocket实现）

#### 1. websocket建连

wss://api.followcat.me/v1/notify/ws

注：以下协议采用websocket协议的二进制格式进行通信，其中数据为json格式

#### 2. handshake

握手

```
{
    "cmd": "handshake",
    "access_token": ""  //jwt access_token
}

{
    "code": 0,               //int, 错误码，0:成功；其他：见错误码表，服务端主动断连
    "message": "success",	  //string, 错误信息
    "cmd": "handshake"
}
```

#### 3. push_msg

服务器通知设备消息到app

```
{
	"cmd": "push_msg",
	"data": {
		"cid": "001.112233",
		"seq": 111,
		"cmd": 1001, //设备操作码 
		"code": 0,  //0: 成功；其他：失败
		"msg": ""  //string, 错误消息 或 附加消息
	}
}

设备操作码：
1: 更新工作模式
3: 开关蜂鸣器
4: 升级
//5: 查询电量
6: 连接WiFi
7: 复位 
1001: 设备注册
1002: 电量通知, msg字段为电量值
1003: 设备硬件自检异常
1004: 设备网络变更，msg字段为网络连接方式, "1": wifi, "2": 4g
1005: 拍照完成，msg字段pic_id
1006: 设备上下线, msg字段为online或offline
```

### 错误码

| errcode | const        | desc                              |
| ------- | ------------ | --------------------------------- |
| 401     | UNAUTHORIZED | 操作无权限,access_token为空或过期 |
| 403     | FORBIDDEN    | 禁止访问                          |
| 500     | INTERNAL     | 内部错误                          |
| ......  |              |                                   |