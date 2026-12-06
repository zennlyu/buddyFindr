<template>
  <div id="app">
    <router-view></router-view>
    <div class="loading_page" v-if="loading">
      <img class="followcat_logo" src="./assets/followcat_logo.svg">
      <div class="follow_cat"></div>
<!--      <div class="follow_your_heart">Follow your cat. Follow your love.</div>-->
    </div>
  </div>
</template>

<script>
export default {
  name: "App",
  data() {
    return {
      loading: true,
      chinaLanguage: ["CN", "MO"],
    };
  },
  methods: {
    init() {
      setTimeout(() => {
        this.loading = false;
      }, 1000);
      this.initLanguage();
      // this.isChina();
      this.fingerPrint();
    },
    initLanguage() {
      this.$i18n.locale = window.API_ROUTER.curLanguage;
      // console.log(window.API_ROUTER.curLanguage);
    },
    isChina() {
      window.geoip2.country(
        (res) => {
          // 成功
          // console.log(res);
          // 大陆和澳门为中文版本，其它的英文
          let code = res.country.iso_code;
          if (this.chinaLanguage.includes(code)) {
            localStorage.setItem("followcat_isChina", code);
            this.$i18n.locale = code;
          } else {
            localStorage.setItem("followcat_isChina", "");
            this.$i18n.locale = "EN";
          }
        },
        (res) => {
          // 失败
          if (window.navigator.language === "zh-CN") {
            localStorage.setItem("followcat_isChina", "zh-CN");
            this.$i18n.locale = "CN";
          } else {
            localStorage.setItem("followcat_isChina", "");
            this.$i18n.locale = "EN";
          }
          console.log(res);
        },
        (res) => {
          console.log(res);
        }
      );
    },
    async fingerPrint() {
      const visitorData = await this.$fpjs.getVisitorData({
        extendedResult: true,
      });
      // Use visitorData
      // console.log(visitorData);
      // console.log(visitorData.visitorId);
      localStorage.setItem("followcat_visitorId", visitorData.visitorId);
    },
  },
  created() {
    this.init();
  },
  mounted() {
    // d26fIEmu2ystPeRbhvez
  },
};
</script>

<style lang="less">
#app {
  font-family: "Inter";
  /* text-align: center; */
  height: 100%;
}
@font-face {
  font-family: "Inter";
  src: url("./assets/Inter.ttf");
}
.amap-logo {
  display: none;
  opacity: 0 !important;
}
.amap-copyright {
  opacity: 0;
}
.loading_page {
  position: fixed;
  left: 0;
  top: 0;
  height: 100%;
  width: 100%;
  //background: linear-gradient(270deg, #4d5dfa 0%, #ebecfa 100%);
  background-color: #6c7ae0;
  // position: relative;
  z-index: 100000;
  //.follow_cat {
  //  width: 280px;
  //  height: 27px;
  //  background: url(./assets/follow_cat.png);
  //  //background-color: #4a9bc8;
  //  background-size: 100% 100%;
  //  position: absolute;
  //  left: 50%;
  //  top: 40%;
  //  transform: translate(-50%, -50%);
  //}
  .followcat_logo {
    width: 20%;
    height: 20%;
    //background: url(./assets/follow_cat.png);
    //background-color: #4a9bc8;
    background-size: 100% 100%;
    position: absolute;
    left: 50%;
    top: 40%;
    transform: translate(-50%, -50%);
  }
  //.follow_your_heart {
  //  font-family: "Inter";
  //  font-style: normal;
  //  font-weight: 400;
  //  font-size: 16px;
  //  line-height: 24px;
  //  text-align: center;
  //  letter-spacing: 4px;
  //  color: #ffffff;
  //  position: absolute;
  //  width: 100%;
  //  left: 0;
  //  bottom: 20%;
  //  font-family: "Inter";
  //}
}
</style>
