<template>
  <div class="login_page padding_l_r">
    <div class="header_top_div">
      <div class="left_btn" @click="backBtn">
        <img src="../assets/back_icon.png" alt="" />
      </div>
      <div class="quit_icon" @click="quitBtn">
        <img src="../assets/quit_icon.png" />
      </div>
    </div>
    <div class="login_title">{{ $t("accountSetting") }}</div>
    <div class="login_title_sub">{{ $t("accountInfo") }}</div>
    <div style="height: 40px"></div>
    <div class="login_form">
      <div class="login_list">
        <mt-field
          type="text"
          :label="$t('myName')"
          v-model="name"
          :attr="{ maxlength: 24 }"
        ></mt-field>
      </div>

      <div class="login_list">
        <mt-field
          type="tel"
          :label="$t('mobile')"
          v-model="phone"
          :attr="{ maxlength: 11 }"
          :disabled="curLanguage === 'CN'"
        >
          <div>{{ showZone }}</div>
          <select
            class="select_phone_num"
            v-model="zone"
            :disabled="curLanguage === 'CN'"
            @change="changePhoneFun"
          >
            <option
              v-for="(item, index) in zoneList"
              :key="index"
              :value="item.name"
              :label="item.name"
            >
              <div slot>{{ item.name }}</div>
            </option>
          </select>
        </mt-field>
      </div>
      <div class="login_list">
        <mt-field
          type="email"
          :label="$t('email')"
          v-model="email"
          :disabled="curLanguage === 'EN'"
        ></mt-field>
      </div>
      <div class="login_button">
        <mt-button @click="nextFun" size="normal" class="radius_btn long_btn">{{
          $t("set")
        }}</mt-button>
      </div>
    </div>
  </div>
</template>

<script>
import { Toast, MessageBox } from "mint-ui";
export default {
  name: "ContactInfo",
  data() {
    return {
      email: "",
      name: "",
      phone: "",
      zone: "",
      showZone: "",
      userId: "",
      zoneList: [],
      curLanguage: "",
    };
  },
  methods: {
    init() {
      this.curLanguage = window.API_ROUTER.curLanguage;
      this.userId = localStorage.getItem("followcat_userid");
      this.getUserInfo();
      this.getZones();
      // this.getUser();
    },
    getUserInfo() {
      let url = window.API_ROUTER.apiUrl + "user";
      this.$http.get(url + "/" + this.userId).then((res) => {
        console.log(res);
        this.name = res.name;
        this.phone = res.phone;
        this.email = res.email;
        // this.userId = res.userid;
      });
    },
    getUser() {
      if (!this.userId) {
        this.$router.push("/");
      }
      let url = window.API_ROUTER.apiUrl + "user/" + this.userId;
      this.$http.get(url).then((res) => {
        console.log(res);
        if (res) {
          this.email = res.email;
          this.phone = res.phone;
          this.name = res.name;
          if (res.zone) {
            this.showZone = res.zone;
          }
        }
      });
    },
    changePhoneFun() {
      for (const v of this.zoneList) {
        if (v.name === this.zone) {
          this.showZone = v.zone;
          this.zone = v.zone;
        }
      }
    },
    backBtn() {
      // this.$router.go(-1);
      this.$router.push({
        path: "/list",
      });
    },
    quitBtn() {
      MessageBox({
        title: "",
        message: this.$t("logout") + "?",
        confirmButtonText: this.$t("ok"),
        cancelButtonText: this.$t("cancel"),
        showCancelButton: true,
      }).then((v) => {
        // console.log(v);
        if (v === "confirm") {
          window.localStorage.setItem("followcat_accessToken", "");
          window.localStorage.setItem("followcat_refreshToken", "");
          window.localStorage.setItem("followcat_userid", "");
          window.localStorage.setItem("followcat_userInfo", "");
          window.localStorage.setItem("followcat_visitorId", "");
          this.$router.push("/");
        }
      });
    },
    getZones() {
      let url = window.API_ROUTER.apiUrl + "zones";
      this.$http.get(url).then((res) => {
        console.log(res);
        if (res.list.length > 0) {
          let arr = [];
          for (const v of res.list) {
            if (!v.zone.includes("+")) {
              v.zone = "+" + v.zone;
            }
            arr.push({
              zone: v.zone,
              name: v.zone + " " + (this.curLanguage === "CN" ? v.zh : v.en),
            });
          }
          this.zoneList = arr;
          this.initZone();
        } else {
          this.zoneList = [];
        }
      });
    },
    initZone() {
      if (this.curLanguage === "CN") {
        this.showZone = "+86";
        this.zone = "+86";
      } else {
        this.showZone = "+1";
        this.zone = "+1";
      }
      this.getUser();
    },
    nextFun() {
      let query = {
        email: this.email,
        name: this.name,
        zone: this.showZone,
      };
      // let regEmail = /^[A-Za-z0-9\u4e00-\u9fa5]+@[a-zA-Z0-9_-]+(\.[a-zA-Z0-9_-]+)+$/
      // eslint-disable-next-line
      let regEmail = /^([a-zA-Z0-9]+[_|\_|\.]?)*[a-zA-Z0-9]+@([a-zA-Z0-9]+[_|\_|\.]?)*[a-zA-Z0-9]+\.[a-zA-Z]{2,3}$/
      if (!this.name) {
        Toast(this.$t("fillName"));
        return;
      }
      if (this.curLanguage === "CN") {
        if (!this.phone) {
          Toast(this.$t("fillPhone"));
          return;
        }
        if (!regEmail.test(this.email)) {
          // !this.email &&
          Toast(this.$t("fillEmail"));
          return;
        }

        query.phone = this.phone;
        query.email = this.email;
      } else {
        if (!this.email) {
          Toast(this.$t("fillEmail"));
          return;
        }
        query.phone = this.phone;
        query.email = this.email;
      }
      let url = window.API_ROUTER.apiUrl + "user/" + this.userId;
      this.$http.put(url, query).then((res) => {
        console.log(res);
        console.log(this.email);
        let params = {
          name: this.name,
          phone: this.phone,
          email: this.email,
          userid: res.userid,
          zone: this.zone,
          showZone: this.showZone,
        };
        localStorage.setItem("followcat_userInfo", JSON.stringify(params));
        Toast(this.$t("saveSuccessfully"));
        this.$router.push({
          path: "/list",
        });
        //eslint-disable-next-line
      }).catch(err => {
        Toast("邮箱不可重复注册");
        // console.log("ERR:", err);
      });
    },
  },
  created() {
    this.init();
  },
};
</script>
  <style lang="less" scoped>
</style>
  