<template>
  <div class="detail_page">
    <div class="padding_l_r">
      <div class="header_top_div">
        <div class="left_btn" @click="backBtn">
          <img src="../assets/back_icon.png" alt="" />
        </div>
        <!-- <div
          class="right_btn"
          style="width: 20px; height: 20px"
          @click="shareBtn"
        >
          <img src="../assets/share_icon.png" alt="" />
        </div> -->
      </div>
    </div>
    <div
      class="detail_banner"
      :style="{ height: screenWidth + 'px' }"
      v-if="lostInfo.photos.length > 0"
    >
      <mt-swipe :auto="50000">
        <mt-swipe-item v-for="(item, index) in lostInfo.photos" :key="index">
          <div class="banner_image">
            <!-- <img src="../assets/banner_bg.png" /> -->
            <img :src="item" />
          </div>
        </mt-swipe-item>
      </mt-swipe>
    </div>
    <div class="detail_content">
      <div class="detail_info">
        <div class="form_profile">
          <div class="profile_image" v-if="lostInfo.avt">
            <!-- <img src="../assets/banner.png" alt="" /> -->
            <!-- v-if="lostInfo.avt && lostInfo.avt.includes('.png')"
            :src="require('../assets/profile/' + lostInfo.avt)" -->
            <img
              v-if="lostInfo.avt && lostInfo.avt.includes('http')"
              :src="lostInfo.avt"
              alt=""
            />
            <div class="profile_pen" @click="profileEdit" v-if="isMe"></div>
          </div>
        </div>
        <div class="info_list">
          <div class="detail_name">{{ lostInfo.name }}</div>
          <template v-if="isLostInfo">
            <div class="detail_sub" v-if="lostInfo.lostTs">
              <i class="clock_icon"></i>
              {{ $t("lostTime") }}
              {{ lostInfo.lostTs | formatTime }}<br />
              <i class="address_icon"></i>
              {{ curKM }}
            </div>
            <div class="detail_number" v-if="lostInfo.reward > 0">
              {{ $t("$") }} {{ lostInfo.reward | formatNum }}
            </div>
            <div class="detail_number" v-else>{{ $t("negotiable") }}</div>
          </template>
          <template v-else>{{ lostInfo.intro }}</template>
        </div>
      </div>
      <div class="phone_email">
        <div class="email_btn" @click="emailBtn">
          <img src="../assets/email_icon.png" alt="" />
        </div>
        <div class="phone_btn" @click="phoneBtn">
          <img src="../assets/phone_icon.png" alt="" />
        </div>
      </div>
      <div v-if="isLostInfo">
        <div class="detail_desc">
          <div class="edit_icon" @click="descEdit" v-if="isMe">
            <img src="../assets/edit_btn.png" />
          </div>
          <div class="desc_title">{{ lostInfo.title }}</div>
          <div class="desc_content">
            {{ lostInfo.info }}
          </div>
        </div>
        <div class="detail_map">
          <MapBoxVue
              :isFixed=1
              :allowClick=0
              :defaultAddress="'show'"
              :defaultLng="curPosition[0]"
              :defaultLat="curPosition[1]"
              @lnglatEmit="lnglatFun"
              :id="'showMapbox'"
              :styleObj="{ height: '300px',}"
          ></MapBoxVue>
        </div>
      </div>
    </div>
    <mt-popup
      class="popup_box"
      v-model="showEmail"
      popup-transition="popup-fade"
    >
      <div class="popup_title">{{ $t("emails") }} {{ lostInfo.name }}</div>
      <div class="popup_content">
        <div class="email_color_blue">{{ lostInfo.email }}</div>
      </div>
      <div class="popup_footer">
        <div style="height: 30px"></div>
        <mt-button class="radius_btn" @click="emailOK">{{
          $t("ok")
        }}</mt-button>
      </div>
    </mt-popup>
    <mt-popup
      class="popup_box"
      v-model="showPhone"
      popup-transition="popup-fade"
    >
      <div class="popup_title">{{ $t("call") }} {{ lostInfo.name }}</div>
      <div class="popup_content">
        <div class="email_color_blue">{{ lostInfo.phone }}</div>
      </div>
      <div class="popup_footer">
        <div style="height: 30px"></div>
        <mt-button class="radius_btn" @click="phoneOK">{{
          $t("ok")
        }}</mt-button>
      </div>
    </mt-popup>
    <mt-popup
      class="popup_box"
      v-model="showShare"
      popup-transition="popup-fade"
    >
      <div class="popup_title">{{ $t("shareTo") }}</div>
      <div class="popup_content">
        <div style="height: 30px"></div>
        <div class="share_div_box">
          <a
            class="share_icon_a"
            href="https://www.facebook.com/sharer/sharer.php?u=https://tag.followcat.net&text=Followcat"
            target="_self"
          >
            <img src="../assets/Facebook.png" />
          </a>
          <a
            class="share_icon_a"
            href="https://api.whatsapp.com/send?url=https://tag.followcat.net&text=Followcat"
            target="_self"
          >
            <img src="../assets/WhatsApp.png" />
          </a>
          <a
            class="share_icon_a"
            href="https://t.me/share?url=https://tag.followcat.net&title=Followcat"
            target="_self"
          >
            <img src="../assets/Telegram.png" />
          </a>
          <a
            class="share_icon_a"
            href="https://twitter.com/intent/tweet?url=https://tag.followcat.net&text=Followcat"
            target="_self"
          >
            <img src="../assets/Twitter.png" />
          </a>
          <!-- encodeURIComponent -->
        </div>
      </div>
    </mt-popup>
  </div>
</template>
<script>
// import mapboxgl from "mapbox-gl/dist/mapbox-gl";
import MapBoxVue from "../components/MapBoxVue.vue";
import * as turf from "@turf/turf";
export default {
  name: "Detail",
  data() {
    return {
      curKM: 0,
      showEmail: false,
      showPhone: false,
      curPosition: [114.060974, 22.541825],
      position: [],
      /* tagInfo: {
        userid: "",
        tagId: "",
        name: "",
        avt: "",
        intro: "",
        photos: [],
        zone: "",
        phone: "",
        email: "",
        color: 0,
      }, */
      isMe: false,
      isLostInfo: false,
      lostInfo: {
        petId: "",
        phone: "",
        email: "",
        info: "",
        reward: 0,
        photos: [],
        lostTs: "",
        lo: 0,
        la: 0,
        avt: "",
        isLost: 0,
        name: "",
        title: "",
        zone: "",
        intro: "",
      },
      showShare: false,
      curLanguage: "EN",
      linestring: {
        type: "Feature",
        geometry: {
          type: "LineString",
          coordinates: [114.060974, 22.541825],
        },
      },
      screenWidth: 375,
    };
  },
  filters: {
    formatTime(v) {
      // console.log(v);
      if (isNaN(v)) {
        return;
      } else {
        let d = new Date(Number(v));
        if (window.API_ROUTER.curLanguage === "EN") {
          return d.toDateString();
        } else {
          return `${d.getFullYear()}-${d.getMonth() + 1}-${d.getDate()}`;
        }
      }
    },
    formatNum(v) {
      console.log(v);
      if (v > 0) {
        return String(v).replace(/\d{1,3}(?=(\d{3})+$)/g, "$&,");
      } else {
        return 0;
      }
    },
  },
  methods: {
    init() {
      this.screenWidth = window.screen.width;
      this.curLanguage = window.API_ROUTER.curLanguage;
      // this.getTagFun();
      this.getLostFun();
      const position = sessionStorage.getItem("followcat_position");
      if (position) {
        this.position = JSON.parse(position);
      } else {
        if (navigator.geolocation) {
          this.getLoaction();
        }
      }
    },
    getDistance(a, b) {
      if (this.curLanguage === "EN") {
        this.curKM =
          (
            turf.distance(turf.point(a), turf.point(b), {
              units: "kilometers",
            }) * 0.62137
          ).toFixed(2) + this.$t("away"); //转换单位 米
      } else {
        this.curKM =
          turf
            .distance(turf.point(a), turf.point(b), {
              units: "kilometers",
            })
            .toFixed(2) + this.$t("away"); //转换单位 米
      }
    },
    lnglatFun(address, lng, lat) {
      console.log(address, lng, lat);
      // this.mapObj = {
      //   address: address,
      //   lng: lng,
      //   lat: lat,
      // };
    },
    getLoaction() {
      navigator.geolocation.getCurrentPosition(
        (position) => {
          const arr = [position.coords.longitude, position.coords.latitude];
          this.position = arr;
          window.sessionStorage.setItem(
            "followcat_position",
            JSON.stringify(arr)
          );
        },
        function (e) {
          throw e.message;
        }
      );
    },
    positionClick() {
      this.curPosition = [0, 0];
      setTimeout(() => {
        this.curPosition = this.position;
      }, 300);
    },
    shareBtn() {
      this.showShare = true;
    },
    getLostFun() {
      let url = window.API_ROUTER.apiUrl + "lost/";
      this.$http
        .get(url + this.$route.query.tagId, {
          params: {
            scan: this.$route.query.scan ? 1 : 0,
          },
        })
        .then((res) => {
          console.log(res);
          if (res) {
            // if (res.petId == "0") {
            //   this.$router.push({
            //     path: "/lostInfo",
            //     query: {
            //       tagId: this.$route.query.tagId,
            //     },
            //   });
            //   return;
            // }
            if (res.isLost !== 0) {
              // 还未编辑该吊牌的丢失信息
              this.isLostInfo = true;
            } else {
              this.isLostInfo = false;
            }
            let userid = localStorage.getItem("followcat_userid");
            if (userid === res.userid) {
              console.log("  this.isMe = true; ");
              console.log("res.userid: ", res.userid);
              this.isMe = true;
            } else {
              console.log("  this.isMe = false; ")
              console.log("res.userid: ", res.userid);
              this.isMe = false;
            }
            this.lostInfo = res;
            this.curPosition = [res.lo, res.la];
            this.getDistance(this.position, this.curPosition);
          }
        });
    },

    emailBtn() {
      this.showEmail = true;
    },
    emailOK() {
      this.showEmail = false;
      // let email = "jm43@gmail.com";
      // let sub = "Subject";
      // let body = "Body";
      // let cc = "cc@hotmail.com";
      // location = `mailto:${email}?subject=${sub}&cc=${cc}&body=${body}`;
      location = `mailto:${this.lostInfo.email}`;
    },
    phoneBtn() {
      this.showPhone = true;
    },
    phoneOK() {
      this.showPhone = false;
      // window.location.href = "camera://"
      window.location.href = "tel:" + this.lostInfo.phone;
    },
    backBtn() {
      // this.$router.go(-1);
      this.$router.push({
        path: "/list",
      });
    },

    profileEdit() {
      this.$router.push({
        path: "/addEdits",
        query: {
          tagId: this.$route.query.tagId,
          scan: 0,
        },
      });
    },
    descEdit() {
      this.$router.push({
        path: "/lostInfo",
        query: {
          tagId: this.$route.query.tagId,
          scan: 0,
        },
      });
    },
    onMarkerClick(e) {
      console.log(e);
    },
    onMapClick(e) {
      console.log(e);
      let lnglat = [e.lnglat.lng, e.lnglat.lat];
      this.curPosition = lnglat;
    },
  },
  mounted() {
    this.init();
  },
  components: {
    MapBoxVue,
  },
};
</script>
<style lang="less">
.detail_map {
  margin-top: 20px;
  overflow: hidden;
  height: 300px;
  border-radius: 20px;
  .mapbox_div {
    width: 100%;
    .mapboxgl-control-container {
      display: none;
    }
  }
}
.share_div_box {
  img {
    width: 48px;
    margin: 0 6px;
  }
}
</style>
<style lang="less" scoped>
.email_color_blue {
  font-weight: 800;
  font-size: 18px;
  text-align: center;

  color: #4d5dfa;
}
.detail_page {
  padding-bottom: 20px;
}
.detail_banner {
  height: 375px;
  .banner_image {
    height: 100%;
    img {
      max-width: 100%;
      width: 100%;
      height: 100%;
      display: block;
      object-fit: cover;
      // object-fit: contain;
    }
  }
}
.detail_content {
  background: #ffffff;
  // box-shadow: 0px 5px 10px #e1e1e1;
  box-shadow: 0px 0px 20px rgba(0, 0, 0, 0.15);
  border-radius: 20px;
  padding: 20px;
  margin: 20px;
  .form_profile {
    padding-right: 12px;
    .profile_image {
      width: 70px;
      height: 70px;
    }
  }
  .detail_info {
    display: flex;
    min-height: 70px;
    // align-items: center;
    .info_list {
      flex: 1;
    }
    .detail_name {
      font-size: 18px;
      font-weight: bold;
    }
    .detail_sub {
      font-size: 12px;
      color: #808080;
      padding-top: 3px;
    }
    .detail_number {
      color: #ffb40c;
      padding-top: 6px;
      padding-left: 4px;
    }
    .clock_icon {
      width: 12px;
      height: 12px;
      background: url(../assets/clock_icon.png);
      background-size: 100% 100%;
      display: inline-block;
      vertical-align: text-bottom;
      margin-left: 3px;
      margin-bottom: 2px;
    }
    .address_icon {
      width: 12px;
      height: 12px;
      background: url(../assets/address_icon.png);
      background-size: 100% 100%;
      display: inline-block;
      vertical-align: middle;
      margin-left: 3px;
      margin-bottom: 2px;
    }
  }
  .phone_email {
    height: 30px;
    display: flex;
    justify-content: space-between;
    padding: 20px 0;

    .email_btn,
    .phone_btn {
      height: 30px;
      width: calc(50% - 10px);
      border-radius: 30px;
      display: flex;
      align-items: center;
      justify-content: center;
    }
    .email_btn {
      background: #ebecfa;
      img {
        width: 18px;
        height: 18px;
        display: block;
      }
    }
    .phone_btn {
      background: #4d5dfa;
      img {
        width: 14px;
        height: 14px;
        display: block;
      }
    }
  }

  .detail_desc {
    font-family: "Inter";
    position: relative;
    .desc_title {
      font-weight: 800;
      font-size: 18px;
      padding-top: 24px;
    }
    .desc_content {
      font-weight: 600;
      font-size: 14px;
      color: #808080;
      padding-top: 12px;
    }
  }
  .edit_icon {
    position: absolute;
    right: 0;
    top: 20px;
    img {
      display: block;
      width: 24px;
    }
  }
}
</style>
