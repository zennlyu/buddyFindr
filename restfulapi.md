以下是 `FService` 中定义和使用的所有 RESTful API 总结：

### 1. POST /v1/check_email
**描述**: 检查邮箱是否重复  
**请求参数**:

```json
{
    "email": "",
    "pid": ""
}
```
**响应**:
```json
{
    "ok": true //true：成功；false: 失败
}
```

### 2. POST /v1/check_user
**描述**: 检查用户名是否重复  
**请求参数**:
```json
{
    "user": "",
    "pid": ""
}
```
**响应**:
```json
{
    "ok": true //true：成功；false: 失败
}
```

### 3. POST /v1/check_phone
**描述**: 检查手机号是否重复  
**请求参数**:
```json
{
    "zone": "",
    "phone": "",
    "pid": ""
}
```
**响应**:
```json
{
    "ok": true //true：成功；false: 失败
}
```

### 4. POST /v1/register
**描述**: 使用邮箱注册  
**请求参数**:
```json
{
    "email": "",
    "vcode": "",
    "pid": "",
    "user": ""
}
```
**响应**:
```json
{
    "ok": true //true：成功；false: 失败
}
```

### 5. POST /v1/vcode/register
**描述**: 发送注册验证码到邮箱  
**请求参数**:
```json
{
    "pid": "",
    "email": ""
}
```
**响应**:
```json
{
    "ok": true //true：成功；false: 失败
}
```

### 6. POST /v1/vcode/login
**描述**: 发送登录验证码到邮箱  
**请求参数**:
```json
{
    "pid": "",
    "email": ""
}
```
**响应**:
```json
{
    "ok": true //true：成功；false: 失败
}
```

### 7. POST /v1/login/vcode
**描述**: 使用邮箱和验证码登录  
**请求参数**:
```json
{
    "email": "",
    "vcode": "",
    "pid": ""
}
```
**响应**:
```json
{
    "accessToken": "",
    "refreshToken": "",
    "userid": "",
    "ok": true //true：成功；false: 失败
}
```

### 8. POST /v1/login
**描述**: 使用用户名和密码登录  
**请求参数**:
```json
{
    "user": "",
    "pwd": "",
    "pid": ""
}
```
**响应**:
```json
{
    "accessToken": "",
    "refreshToken": "",
    "userid": "",
    "ok": true //true：成功；false: 失败
}
```

### 9. POST /v1/third_login
**描述**: 使用第三方登录  
**请求参数**:
```json
{
    "third_access_token": "",
    "channel": 1, //1: Facebook; 2: Google
    "avt": "",
    "pid": ""
}
```
**响应**:
```json
{
    "accessToken": "",
    "refreshToken": "",
    "userid": "",
    "ok": true //true：成功；false: 失败
}
```

### 10. POST /v1/sms/send
**描述**: 发送短信验证码  
**请求参数**:
```json
{
    "pid": "",
    "lang": "EN",
    "zone": "",
    "phone": ""
}
```
**响应**:
```json
{
    "ok": true //true：成功；false: 失败
}
```

### 11. POST /v1/sms/login
**描述**: 使用短信验证码登录  
**请求参数**:
```json
{
    "vcode": "",
    "zone": "",
    "phone": ""
}
```
**响应**:
```json
{
    "accessToken": "",
    "refreshToken": "",
    "userid": "",
    "ok": true //true：成功；false: 失败
}
```

### 12. PUT /v1/user/{userid}/pwd
**描述**: 重置用户密码  
**请求参数**:
```json
{
    "old_pwd": "",
    "new_pwd": ""
}
```
**响应**:
```json
{
    "ok": true //true：成功；false: 失败
}
```

### 13. PUT /v1/user/{userid}/wifi
**描述**: 设置用户 WiFi  
**请求参数**:
```json
{
    "wifi": {
        "ssid": "",
        "pwd": ""
    },
    "cid": ""
}
```
**响应**:
```json
{
    "ok": true //true：成功；false: 失败
}
```

### 14. PUT /v1/user/{userid}/hotspot
**描述**: 设置用户热点  
**请求参数**:
```json
{
    "hotspots": []
}
```
**响应**:
```json
{
    "ok": true //true：成功；false: 失败
}
```

### 15. POST /v1/collar
**描述**: 绑定设备（项圈）  
**请求参数**:
```json
{
    "cid": "",
    "pid": "",
    "name": "",
    "type": "",
    "status": ""
}
```
**响应**:
```json
{
    "ok": true //true：成功；false: 失败
}
```

### 16. PUT /v1/collar/{cid}/mode
**描述**: 设置项圈的工作模式  
**请求参数**:
```json
{
    "mode": 0 //0: 普通模式, 1: 省电模式, 2: 高频模式
}
```
**响应**:
```json
{
    "ok": true //true：成功；false: 失败
}
```

### 17. PUT /v1/collar/{cid}/visible
**描述**: 设置项圈是否可见  
**请求参数**:
```json
{
    "visible": 1 //0: 不可见, 1: 可见
}
```
**响应**:
```json
{
    "ok": true //true：成功；false: 失败
}
```

### 18. PUT /v1/collar/{cid}/snapshot
**描述**: 控制项圈拍照  
**请求参数**:
```json
{
    "type": 0,
    "flash": 2
}
```
**响应**:
```json
{
    "ok": true //true：成功；false: 失败
}
```

### 19. PUT /v1/collar/{cid}/buzz
**描述**: 控制项圈报警  
**请求参数**:
```json
{
    "open": true //true: 开启报警, false: 关闭报警
}
```
**响应**:
```json
{
    "ok": true //true：成功；false: 失败
}
```

### 20. PUT /v1/collar/{cid}/hotspot
**描述**: 设置项圈热点  
**请求参数**:
```json
{
    "hotspots": [],
    "type": 2 //1: 设置 WiFi, 2: 设置热点, 3: 修改 WiFi
}
```
**响应**:
```json
{
    "ok": true //true：成功；false: 失败
}
```

### 21. PUT /v1/collar/{cid}/battery
**描述**: 更新项圈当前电量  
**请求参数**:
```json
{
    "ts": 1660033424 //时间戳
}
```
**响应**:
```json
{
    "ok": true //true：成功；false: 失败
}
```

### 22. PUT /v1/collar/{cid}/reset
**描述**: 项圈复位  
**请求参数**:
```json
{
    "ts": 1660033424 //时间戳
}
```
**响应**:
```json
{
    "ok": true //true：成功；false: 失败
}
```

### 23. DELETE /v1/collar/{cid}
**描述**: 解绑设备  
**请求参数**:
```json
{
    "vcode": ""
}
```
**响应**:
```json
{
    "ok": true //true：成功；false: 失败
}
```

### 24. GET /v1/collars/{userid}
**描述**: 获取用户管理的项圈  
**请求参数**:
无

**响应**:
```json
{
    "list": [
        {
            "collarId": "",
            "petId": "",
            "status": "",
            "battery": ""
        }
    ],
    "ok": true //true：成功；false: 失败
}
```

### 25. GET /v1/collar/{cid}
**描述**: 获取指定项圈  
**请求参数**:
无

**响应**:

```json
{
    "collarId": "",
    "petId": "",
    "status": "",
    "battery": "",
    "ok": true //true：成功；false: 失败
}
```

### 26 . GET /v1/gps/{pid}

**描述**: 获取我的猫的定位信息  
**请求参数**: 无

**响应**:

```json
{
    "latitude": 71.2222222,
    "longitude": 80.1111111,
    "timestamp": 1660033424,
    "ok": true //true：成功；false: 失败
}
```

### 27. GET /v1/neighbours
**描述**: 获取周边猫的位置（按条件筛选）  
**请求参数**:
```json
{
    "latitude": 71.2222222,
    "longitude": 80.1111111,
    "radius": 500
}
```
**响应**:
```json
{
    "list": [
        {
            "petId": "",
            "name": "",
            "age": "",
            "type": "",
            "breed": ""
        }
    ],
    "ok": true //true：成功；false: 失败
}
```

### 28. GET /v1/track/{pid}
**描述**: 获取设备最近时间的轨迹  
**请求参数**:
```json
{
    "duration": 3600
}
```
**响应**:
```json
{
    "list": [
        {
            "latitude": 71.2222222,
            "longitude": 80.1111111,
            "timestamp": 1660033424
        }
    ],
    "ok": true //true：成功；false: 失败
}
```

### 29. GET /v1/pic/{picId}
**描述**: 获取指定抓拍图片  
**请求参数**:
无

**响应**:
```json
{
    "url": "",
    "timestamp": 1660033424,
    "ok": true //true：成功；false: 失败
}
```

### 30. GET /v1/pics/{petId}
**描述**: 获取用户猫图库  
**请求参数**:
无

**响应**:
```json
{
    "list": [
        {
            "url": "",
            "timestamp": 1660033424
        }
    ],
    "ok": true //true：成功；false: 失败
}
```

### 31. DELETE /v1/pic/{pic_id}
**描述**: 删除图片  
**请求参数**:
无

**响应**:
```json
{
    "ok": true //true：成功；false: 失败
}
```

### 32. POST /v1/following
**描述**: 关注宠物  
**请求参数**:
```json
{
    "pet_id": "",
    "friend_pet_id": ""
}
```
**响应**:
```json
{
    "ok": true //true：成功；false: 失败
}
```

### 33. DELETE /v1/following/{petId}/{friendPetId}
**描述**: 取关宠物  
**请求参数**:
无

**响应**:
```json
{
    "ok": true //true：成功；false: 失败
}
```

### 34. GET /v1/following/{petId}
**描述**: 获取关注列表  
**请求参数**:
无

**响应**:
```json
{
    "list": [
        {
            "petId": "",
            "name": "",
            "age": "",
            "type": "",
            "breed": ""
        }
    ],
    "ok": true //true：成功；false: 失败
}
```

### 35. DELETE /v1/user/{userid}
**描述**: 注销账号  
**请求参数**:
```json
{
    "vcode": ""
}
```
**响应**:
```json
{
    "ok": true //true：成功；false: 失败
}
```

### 36. POST /v1/lost
**描述**: 发布丢失信息  
**请求参数**:
```json
{
    "title": "",
    "info": "",
    "reward": 100,
    "lost_ts": 1660033424,
    "lo": 80.1111111,
    "la": 71.2222222,
    "addr": ""
}
```
**响应**:
```json
{
    "ok": true //true：成功；false: 失败
}
```

### 37. GET /v1/lost/{data}
**描述**: 获取丢失信息  
**请求参数**:
无

**响应**:
```json
{
    "title": "",
    "info": "",
    "reward": 100,
    "lost_ts": 1660033424,
    "lo": 80.1111111,
    "la": 71.2222222,
    "addr": "",
    "ok": true //true：成功；false: 失败
}
```

### 38. DELETE /v1/lost/{petId}
**描述**: 删除丢失信息  
**请求参数**:
无

**响应**:
```json
{
    "ok": true //true：成功；false: 失败
}
```

### 39. GET /v1/lost_pets
**描述**: 获取用户丢失宠物列表  
**请求参数**:
无

**响应**:
```json
{
    "list": [
        {
            "petId": "",
            "title": "",
            "info": "",
            "reward": 100,
            "lost_ts": 1660033424,
            "lo": 80.1111111,
            "la": 71.2222222,
            "addr": ""
        }
    ],
    "ok": true //true：成功；false: 失败
}
```

### 40. GET /v1/neighbours/lost_pets?lo={lo}&la={la}
**描述**: 获取附近丢失列表  
**请求参数**:
无

**响应**:
```json
{
    "list": [
        {
            "petId": "",
            "title": "",
            "info": "",
            "reward": 100,
            "lost_ts": 1660033424,
            "lo": 80.1111111,
            "la": 71.2222222,
            "addr": ""
        }
    ],
    "ok": true //true：成功；false: 失败
}
```

### 41. POST /v1/lost_collection
**描述**: 收藏丢失信息  
**请求参数**:
```json
{
    "userid": "",
    "pet_id": ""
}
```
**响应**:
```json
{
    "ok": true //true：成功；false: 失败
}
```

### 42. DELETE /v1/lost_collection/{userid}/{pet_id}
**描述**: 取消收藏丢失信息  
**请求参数**:
无

**响应**:
```json
{
    "ok": true //true：成功；false: 失败
}
```

### 43. GET /v1/lost_collection/{userid}
**描述**: 获取用户收藏的丢失信息  
**请求参数**:
无

**响应**:
```json
{
    "list": [
        {
            "petId": "",
            "title": "",
            "info": "",
            "reward": 100,
            "lost_ts": 1660033424,
            "lo": 80.1111111,
            "la": 71.2222222,
            "addr": ""
        }
    ],
    "ok": true //true：成功；false: 失败
}
```

### 44. PUT /v1/lost/{petId}/is_lost
**描述**: 打开/关闭丢失开关  
**请求参数**:

```json
{
    "is_lost": 1 //0: 关闭, 1: 开启
}
```
**响应**:

```json
{
    "ok": true //true：成功；false: 失败
}
```

---

以上是 `FService` 中定义的所有 RESTful API 的详细总结。每个 API 的路径、请求方法、请求参数和响应结构都已列出。这些 API 涉及用户认证、配置管理、设备管理、宠物管理、丢失信息管理、社交功能等。