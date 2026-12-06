<template>
  <div class="login_page padding_l_r">
    <div class="login_title" style="padding-top: 30px">
      {{ $t("LoginSignin") }}
    </div>
    <div class="login_form">
      <div class="login_list" v-if="curLanguage === 'CN'">
        <mt-field
          type="phone"
          :placeholder="$t('phone')"
          :attr="{ maxlength: 11 }"
          v-model="phone"
        ></mt-field>
      </div>
      <div class="login_list" v-if="curLanguage === 'EN'">
        <mt-field
          type="email"
          :placeholder="$t('emails')"
          v-model="email"
        ></mt-field>
      </div>
      <div class="login_list">
        <mt-field
          type="text"
          :placeholder="$t('code')"
          v-model="code"
          :attr="{ maxlength: 6 }"
        >
          <div v-if="time > 0 && clearTime">{{ time }} s</div>
          <div class="send_color"  v-else @click="sendFun">{{ $t("send") }}</div>
        </mt-field>
      </div>
      <div class="login_button">
        <mt-button
          size="normal"
          class="radius_btn long_btn"
          @click="loginFun"
          >{{ $t("LoginSignin") }}</mt-button
        >
      </div>
    </div>
    <div class="agree_div">
      {{ $t("agreeInfo")}}
      <span @click="showAgreeBtn">{{ $t("agreeInfoClick") }}</span>
    </div>
<!--    <div class="third_box">-->
<!--      <div class="third_name">{{ $t("OrContinueWith") }}</div>-->
<!--      <div class="third_button" v-if="curLanguage === 'EN'">-->
<!--        <div class="third_btn" @click="checkLoginState">-->
<!--          <img src="../assets/facebook_icon.png" alt="" />-->
<!--        </div>-->
<!--        <div class="third_btn">-->
<!--          <g-signin-button-->
<!--            :params="googleSignInParams"-->
<!--            @success="onSignInSuccess"-->
<!--            @error="onSignInError"-->
<!--          >-->
<!--            <img-->
<!--              style="width: 20px; padding-top: 3px"-->
<!--              src="../assets/google_icon.png"-->
<!--              alt=""-->
<!--            />-->
<!--          </g-signin-button>-->
<!--        </div>-->
<!--      </div>-->
<!--      <div class="third_button" v-if="curLanguage === 'CN'">-->
<!--        <div class="third_btn">-->
<!--          <img src="../assets/wechat_icon.png" alt="" />-->
<!--        </div>-->
<!--      </div>-->
<!--    </div>-->
<!--    <fb:login-button-->
<!--      scope="public_profile,email"-->
<!--      onlogin="checkLoginState()"-->
<!--    >-->
<!--    </fb:login-button>-->
<!--    <div class="third_btn">-->
<!--      <img src="../assets/apple_icon.png" alt="" />-->
<!--    </div>-->
    <mt-popup
      class="popup_box"
      v-model="showAgree"
      popup-transition="popup-fade"
    >
      <!-- <div class="popup_title"></div> -->
      <div class="left_back_agree" @click="leftBack">
        <img
            src="../assets/back_icon.png"
            alt=""
            width="20"
        />
      </div>
      <div class="popup_content">
        {{ $t("agreeInfo") }}
        <span>{{ $t("agreeInfoClick") }}</span>
        <br>
        <br>
        <div class="agree_official">
          {{ $t("agreeGeneral") }}
        </div>
        <div class="agree_official">
          {{ $t("agreeOfficial") }}
        </div>
      </div>
<!--      <div class="popup_agreeInfo">-->
<!--        {{ $t("agreeOfficial") }}-->
<!--      </div>-->
    </mt-popup>
  </div>
</template>
<script>
import { Toast } from "mint-ui";
export default {
  name: "Login",
  data() {
    return {
      // email: "308588365@qq.com",
      phone: "",
      email: "",
      code: "",
      time: 60,
      clearTime: null,
      loginInfo: {},
      visitorId: "",
      curLanguage: "EN",
      showAgree: false,
      googleSignInParams: {
        client_id:
          "813253928551-vgt0bbjr9mdteksinoprg7mikieedqsu.apps.googleusercontent.com",
      },
    };
  },
  methods: {
    init() {
      this.visitorId = localStorage.getItem("followcat_visitorId");
      const token = localStorage.getItem("followcat_accessToken");
      if (token && !this.$route.query.tagId) {
        console.log(token);
        this.$router.push({
          path: "/list",
        });
      }
      this.curLanguage = window.API_ROUTER.curLanguage;
    },
    onSignInSuccess(googleUser) {
      console.log(googleUser);
      const profile = googleUser.getBasicProfile();
      console.log(profile);
    },
    onSignInError(error) {
      console.log("OH NOES", error);
    },

    thirdLogin() {
      const u = "http://arservice.arupneuron.com:8720/followcat/#/list";
      let pages =
          "https://open.weixin.qq.com/connect/oauth2/authorize?appid=wx2cb4cd42ad825747&redirect_uri="
          + encodeURIComponent(u)
          + "&response_type=code&scope=snsapi_base&state=1#wechat_redirect";

      window.location.href = pages;
    },

    showAgreeBtn() {
      this.showAgree = true;
    },

    leftBack() {
      this.showAgree = false;
    },

    sendFun() {
      if (this.curLanguage === "EN") {
        // 英文版
        if (this.email) {
          if (
            !/^\w+([-+.]\w+)*@\w+([-.]\w+)*\.\w+([-.]\w+)*$/.test(this.email)
          ) {
            Toast(this.$t("emailError"));
            return;
          }
          this.sendCode();
        } else {
          Toast(this.$t("fillInfo"));
          return;
        }
      } else {
        // 中文版
        if (this.phone) {
          if (
              !/^1(0|1|2|3|4|5|6|7|8|9)\d{9}$/.test(this.phone)
          ) {
            Toast(this.$t("mobileError"));
            return;
          }
          this.sendPhoneCode();
        } else {
          Toast(this.$t("fillInfo"));
          return;
        }
      }
    },
    sendCode() {
      let url = window.API_ROUTER.apiUrl + "email/vcode";
      this.$http
        .post(url, {
          email: this.email,
          pid: this.visitorId,
        })
        .then((res) => {
          console.log(res);
          this.code = "";
          this.clearTime = setInterval(() => {
            this.time--;
            if (!this.time) {
              clearInterval(this.clearTime);
              this.time = 60;
              this.clearTime = null;
            }
          }, 1000);
        })
        .catch(() => {
          clearInterval(this.clearTime);
          this.time = 60;
          this.clearTime = null;
        });
    },
    sendPhoneCode() {
      let url = window.API_ROUTER.apiUrl + "sms/vcode";
      this.$http
        .post(url, {
          zone: this.curLanguage === "CN" ? "+86" : "+1",
          phone: this.phone,
          pid: this.visitorId,
          lang: this.curLanguage,
        })
        .then((res) => {
          console.log(res);
          this.code = "";
          this.clearTime = setInterval(() => {
            this.time--;
            if (!this.time) {
              clearInterval(this.clearTime);
              this.time = 60;
              this.clearTime = null;
            }
          }, 1000);
        })
        .catch(() => {
          clearInterval(this.clearTime);
          this.time = 60;
          this.clearTime = null;
        });
    },

    loginCode(key) {
      let url = "";
      let query = {
        vcode: this.code,
        pid: this.visitorId,
      };
      if (key === "phone") {
        url = window.API_ROUTER.apiUrl + "sms/login";
        this.$set(query, "zone", this.curLanguage === "CN" ? "+86" : "+1");
        this.$set(query, "phone", this.phone);
      } else {
        url = window.API_ROUTER.apiUrl + "email/login";
        this.$set(query, "email", this.email);
      }
      this.$http
        .post(url, query, {
          headers: {
            // "FC-Sign": this.$md5("6haggb2ys1o216q7nojsptkzn1sasjtu", query),
            // "FC-Sign": 666,
            // Host: "api.cn.followcat1.net",
            // Referer: "http://api.cn.followcat1.net",
          },
        })
        .then((res) => {
          console.log(res);
          if (res) {
            const data = res;
            this.loginInfo = data;
            this.getUserInfo();
            localStorage.setItem("followcat_accessToken", data.accessToken);
            localStorage.setItem("followcat_refreshToken", data.refreshToken);
            localStorage.setItem("followcat_userid", data.userid);
          }
        }).catch(err => {
          Toast(this.$t("keyNotExist"));
          // 代码错误、请求失败捕获
          console.log(err);
      });
    },

    getUserInfo() {
      let url = window.API_ROUTER.apiUrl + "user";
      this.$http.get(url + "/" + this.loginInfo.userid).then((res) => {
        console.log(res);
        if (res.name) {
          if (this.$route.query.tagId) {
            this.isBing();
          } else {
            this.$router.push({
              path: "/list",
            });
          }
        } else {
          // 没有填写用户信息
          this.$router.push({
            path: "/contactInfo",
          });
        }
        localStorage.setItem("followcat_userInfo", JSON.stringify(res));
      });
    },

    isBing() {
      let url = window.API_ROUTER.apiUrl + "tag/" + this.$route.query.tagId;

      this.$http.get(url).then((res) => {
        console.log(res);
        if (res.userid !== "0") {
          console.log(res.userid);
          console.log("需要跳转到 detail 页面的")
          // 已经绑定
          this.$router.push({
            path: "/detail",
            query: {
              tagId: this.$route.query.tagId,
            },
          });
        } else {
          // 未绑定
          console.log("需要跳转到 addEdit 页面的")
          this.$router.push({
            path: "/addEdit",
            query: {
              tagId: this.$route.query.tagId,
            },
          });
        }
      });
    },

    loginFun() {
      if (this.email && this.code && this.curLanguage === "EN") {
        this.loginCode();
      } else if (this.phone && this.code && this.curLanguage === "CN") {
        this.loginCode("phone");
      } else {
        Toast(this.$t("fillInfo"));
      }
    },

    googleLogin(token) {
      let url = window.API_ROUTER.apiUrl + "third_login";
      this.$http
        .post(url, {
          third_access_token: token,
          pid: this.visitorId,
          channel: 2,
        })
        .then((res) => {
          console.log(res);
        });
    },

    statusChangeCallback(res) {
      console.log(res);
    },

    checkLoginState() {
      window.FB.getLoginStatus((response) => {
        this.statusChangeCallback(response);
      });
    },
  },

  created() {
    this.init();
  },

  mounted() {
     window.geoip2.country(this.onSuccess(), this.onError(), this.options());
     this.$http.get("//freegeoip.net/json/").then((res) => {
       console.log(res);
     });
     window.addEventListener("message", ({ data }) => {
      // console.log(data);
      // console.log(typeof data);
      if (typeof data === "string" && data.includes("token")) {
        let obj = JSON.parse(data);
        console.log(obj);
        // console.log(obj.params.authResult.id_token);
        let token = obj.params.authResult.id_token;
        if (token) {
          this.googleLogin(token);
        }
      }
    });
    window.FB.getLoginStatus((response) => {
     this.statusChangeCallback(response);
    });
  },
};

</script>

<style lang="less" scoped>
.third_box {
  // position: fixed;
  // left: 0;
  // bottom: 10%;
  width: 100%;
  font-size: 12px;
  text-align: center;
  position: relative;
  margin-top: 20px;
  &::before {
    content: "";
    display: block;
    width: calc(100% - 40px);
    height: 1px;
    background: #ccc;
    position: absolute;
    left: 20px;
    top: 6px;
    z-index: 0;
  }
  .third_name {
    display: inline-block;
    background: #fff;
    position: relative;
    z-index: 1;
    padding: 0 10px;
  }
  .third_button {
    padding-top: 10px;
    .third_btn {
      width: 24px;
      height: 24px;
      display: inline-block;
      margin: 10px;
      img {
        width: 100%;
        display: block;
      }
    }
  }
}
.agree_div {
  font-size: 12px;
  text-align: center;
  color: #808080;
  margin-top: 130px;
  span {
    color: #536aff;
  }
}
.left_back_agree {
  width: 10px;
  display: flex;
}
</style>
