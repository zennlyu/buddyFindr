<template>
  <div class="login_page padding_l_r">
    <div class="header_top_div">
      <div class="left_btn" @click="backBtn">
        <img src="../assets/back_icon.png" alt="" />
      </div>
      <!-- <div class="right_btn" @click="personBtn">
          <img src="../assets/person_icon.png" alt="" />
        </div> -->
    </div>
    <!-- <div id="container" style="height: 200px"></div> -->

    <div class="login_title">{{ $t("lostInfo") }}</div>
    <div class="login_form">
      <div class="form_title_sub">{{ $t("lostDescription") }}</div>
      <div class="login_list">
        <mt-field
            type="text"
            :label="$t('title')"
            v-model="lostInfo.title"
            :attr="{ maxlength: 24 }"
        ></mt-field>
      </div>
      <div class="login_list">
        <mt-field
            type="textarea"
            :label="$t('describe')"
            rows="8"
            :placeholder="$t('upTo')"
            :attr="{ maxlength: 500 }"
            v-model="lostInfo.info"
        ></mt-field>
      </div>

      <div class="form_title_sub">{{ $t("lostDatePlace") }}</div>

      <div class="login_list">
        <mt-field
            :label="$t('dateofLost')"
            type="text"
            readonly
            v-model="lostInfo.lostTs"
            style="color: #888"
        >
          <div @click="showDatePicker" class="lost_info_address">
            <img src="../assets/clock_icon.png" alt="" />
          </div>
        </mt-field>
      </div>
      <div class="login_list">
        <mt-field
            :label="$t('placeofLost')"
            readonly
            type="text"
            v-model="lostInfo.lonlat"
            :disableClear="true"
        >
          <div @click="showMap" class="lost_info_address">
            <img src="../assets/address_icon.png" alt="" />
          </div>
        </mt-field>
      </div>
      <div class="login_list form_list">
        <div class="form_left">{{ $t("rewards") }}</div>
        <div class="form_right">
          <div class="rewards_div">
            <div
                class="rewards_bg"
                :style="{
                left: (rewardsActive - 1) * 90 + 4 + 'px',
              }"
            ></div>
            <div
                class="rewards_left"
                @click="rewardsFun(1)"
                :class="{ rewardsActive: rewardsActive === 1 }"
            >
              {{ $t("$") }} {{ lostInfo.reward | formatNum }}
            </div>
            <div
                class="rewards_right"
                @click="rewardsFun(2)"
                :class="{ rewardsActive: rewardsActive === 2 }"
            >
              {{ $t("negotiable") }}
            </div>
          </div>
        </div>
      </div>
      <div class="login_button">
        <mt-button @click="nextFun" size="normal" class="radius_btn long_btn">{{
            $t("save")
          }}</mt-button>
      </div>
    </div>
    <mt-popup
        class="popup_box"
        v-model="showMapBoxPopup"
        popup-transition="popup-fade"
    >
      <div class="map_reminder_wrap">
        <div class="left_back_map" @click="leftBackMapBoxPopup">
          <img
              src="../assets/back_icon.png"
              alt=""
              width="25"
          />
        </div>
        <div class="popup_suggestion">
          {{$t("mapClickWarning")}}
        </div>
        <div></div>
      </div>
      <div class="popup_title">{{ mapObj.address }}</div>
      <div class="popup_content">
        <div class="map_div">
          <MapBoxVue
              v-if="showMapBoxPopup"
              :isFixed=true
              :allowClick=true
              :defaultLng="mapLng"
              :defaultLat="mapLat"
              :defaultAddress="mapAddress"
              :isShowSearch="false"
              @lnglatEmit="lnglatFun"
              :id="'selectMapbox'"
              :transfer="true"
              :styleObj="{
                height: '500px',
              }"
          ></MapBoxVue>
          <!-- @addressEmit="addressFun"
          @lngEmit="lngFun"
          @latEmit="latFun" -->
        </div>
        <div style="margin-top: 16px">
          <mt-button
              :disabled="mapObj.address ? false : true"
              style="width: 100%"
              @click="okMap"
          >{{ $t("ok") }}</mt-button
          >
        </div>
      </div>
    </mt-popup>
    <div class="el-dialog_list">
      <el-dialog
          custom-class="el-dialog"
          :visible.sync="showDatePickerPopUp"
          top="70%"
          width="80%"
          :destroy-on-close="true"
          :show-close="false"
      >
        <el-date-picker
            v-model='lostInfo.lostTs'
            value-format="yyyy-MM-dd"
            align="center"
            type="date"
            :picker-options="pickerOptions0"
            :transfer="true"
        >
        </el-date-picker>
        <div style="margin-top: 20px">
          <mt-button
              :disabled="this.lostInfo.lostTs ? false : true"
              style="width: 100%"
              @click="okDatePicker"
          >{{ $t("ok") }}</mt-button
          >
        </div>
      </el-dialog>

    </div>

    <mt-popup
        class="popup_box"
        v-model="showRewards"
        popup-transition="popup-fade"
    >
      <div class="popup_title">{{ $t("enterRemuneration") }}</div>
      <div class="popup_content">
        <div class="login_list input_color_yellow">
          <mt-field
              type="text"
              label=""
              :disableClear="true"
              v-model="lostInfo.reward"
              style="color: #ffb40c"
              :attr="{ maxlength: 6 }"
          >{{ $t("$") }}</mt-field
          >
        </div>
      </div>
      <div class="popup_footer">
        <div style="height: 10px"></div>
        <mt-button class="radius_btn" @click="rewordsOK">{{
            $t("ok")
          }}</mt-button>
      </div>
    </mt-popup>
  </div>
</template>

<script>
import { Toast } from "mint-ui";
import MapBoxVue from "../components/MapBoxVue.vue";

export default {
  name: "AddEdit",
  data() {
    return {
      pickerOptions0: {
        disabledDate(time) {
          return time.getTime() > Date.now() - 8.64e6
        }
      },
      showMapBoxPopup: false,
      showDatePickerPopUp: false,
      mapAddress: "",
      mapLng: 0,
      mapLat: 0,
      rewardsActive: 2,
      showRewards: false,
      showMapPopup: false,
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
        lonlat: "",
        intro: "",
      },
      curPosition: [114.060974, 22.541825],
      position: [],
      map: null,
      marker: null,
      curLanguage: "EN",
      mapObj: {
        address: "",
        lng: 0,
        lat: 0,
      },
    };
  },
  filters: {
    formatNum(v) {
      if (v > 0) {
        return String(v).replace(/\d{1,3}(?=(\d{3})+$)/g, "$&,");
      } else {
        return 0;
      }
    },
  },
  methods: {
    init() {
      this.curLanguage = window.API_ROUTER.curLanguage;
      if (this.$route.query.tagId) {
        this.getLostFun();
      }
      //获取当前经纬度
      const position = sessionStorage.getItem("followcat_position");
      if (position) {
        // 有本地定位
        this.position = JSON.parse(position);
        this.initAddress(this.position[0], this.position[1]);
      } else {
        // 没有获取定位地址
        if (navigator.geolocation) {
          this.getLoaction();
        } else {
          // 获取不到定位地址
          this.initAddress(0, 0);
        }
      }
    },
    lnglatFun(address, lng, lat) {
      console.log(address, lng, lat);
      this.mapObj = {
        address: address,
        lng: lng,
        lat: lat,
      };
    },
    initAddress(lo, la) {
      if (!lo || !la) {
        this.mapAddress = "";
        this.lostInfo.lonlat = "";
        this.lostInfo.lo = 0;
        this.lostInfo.la = 0;
        this.mapLng = 0;
        this.mapLat = 0;
        return;
      }
      this.$http
          .get(
              `https://api.mapbox.com/geocoding/v5/mapbox.places/${lo},${la}.json?language=zh&types=poi&access_token=pk.REDACTED`
          )
          .then((res) => {
            console.log(res);
            if (res && res.features.length > 0) {
              this.mapAddress = res.features[0].text;
              this.lostInfo.lonlat = res.features[0].text;
            } else {
              this.mapAddress = "";
              this.lostInfo.lonlat = "";
            }
          });
    },
    okMap() {
      if (this.mapObj.address) {
        this.lostInfo.lo = this.mapObj.lng;
        this.lostInfo.la = this.mapObj.lat;
        this.lostInfo.lonlat = this.mapObj.address;
        this.showMapBoxPopup = false;
        console.log(this.mapObj);
      } else {
        Toast(this.$t("selectAddress"));
        this.showMapBoxPopup = true;
      }
    },
    okDatePicker() {
      this.showDatePickerPopUp = false;
    },
    // addressFun(data) {
    //   console.log(data);
    //   this.mapAddress = "";
    //   if (data) {
    //     this.mapObj.address = data;
    //     this.mapObj.lo = this.mapLng;
    //     this.mapObj.la = this.mapLat;
    //   } else {
    //     this.mapObj.address = "";
    //     this.mapObj.lo = "";
    //     this.mapObj.la = "";
    //   }
    // },
    // lngFun(data) {
    //   console.log(data);
    //   // this.mapLng = data;
    //   this.lostInfo.lo = data;
    // },
    // latFun(data) {
    //   console.log(data);
    //   // this.mapLat = data;
    //   this.lostInfo.la = data;
    // },
    // positionClick() {
    //   this.curPosition = [0, 0];
    //   setTimeout(() => {
    //     this.curPosition = this.position;
    //   }, 300);
    // },
    getLoaction() {
      navigator.geolocation.getCurrentPosition(
          (position) => {
            const arr = [position.coords.longitude, position.coords.latitude];
            this.initAddress(arr[0], arr[1]);
            const str = JSON.stringify(arr);
            window.sessionStorage.setItem("followcat_position", str);
          },
          function (e) {
            // 获取不到定位地址
            this.initAddress(0, 0);
            throw e.message;
          }
      );
    },
    // onHotspotClick(e) {
    //   if (e && e.lnglat) {
    //     this.curPosition = [e.lnglat.lng, e.lnglat.lat];
    //   }
    // },
    backBtn() {
      this.nextFun("back");
    },
    leftBackMapBoxPopup() {
      this.showMapBoxPopup = false;
    },

    leftBackDatePickerPopUp() {
      this.showDatePickerPopUp = false;
    },
    showDatePicker() {
      this.lostInfo.lostTs = "";
      this.showDatePickerPopUp = true;
    },
    initTime(v) {
      let d = new Date(v);
      let M =
          d.getMonth() + 1 < 10 ? "0" + (d.getMonth() + 1) : d.getMonth() + 1;
      let D = d.getDate() < 10 ? "0" + d.getDate() : d.getDate();
      return `${d.getFullYear()}-${M}-${D}`;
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
              this.lostInfo = res;
              if (res.reward > 0) {
                this.rewardsActive = 1;
              }
              if (res.lostTs == "0") {
                this.lostInfo.lostTs = this.initTime(new Date());
              } else {
                this.lostInfo.lostTs = this.initTime(Number(res.lostTs));
              }
              if (res.lo && res.la) {
                this.initAddress(res.lo, res.la);
              }
            }
          });
    },
    showMap() {
      // this.showMapPopup = true;
      this.showMapBoxPopup = true;
      if (this.lostInfo.lo && this.lostInfo.la) {
        this.mapLng = this.lostInfo.lo;
        this.mapLat = this.lostInfo.la;
      }
    },
    mapOK() {
      this.showMapPopup = false;
      this.lostInfo.lonlat = JSON.stringify(this.curPosition);
      this.lostInfo.lo = this.curPosition[0];
      this.lostInfo.la = this.curPosition[1];
    },
    onMapClick(e) {
      console.log(e);
      let lnglat = [e.lnglat.lng, e.lnglat.lat];
      this.curPosition = lnglat;
    },
    onMarkerClick(data) {
      console.log(data);
    },
    rewordsOK() {
      if (isNaN(this.lostInfo.reward)) {
        Toast(this.$t("PleaseInputNumber"));
        return;
      }
      if (this.lostInfo.reward % 1 !== 0) {
        Toast(this.$t("enterInt"));
        return;
      }
      if (this.lostInfo.reward) {
        this.showRewards = false;
        this.rewardsActive = 1;
      } else {
        Toast(this.$t("fillInfo"));
      }
    },
    nextFun(back) {
      console.log(this.lostInfo);
      if (!this.lostInfo.title) {
        Toast("Title cannot be empty");
        return;
      }
      if (!this.lostInfo.info) {
        Toast("Describe cannot be empty");
        return;
      }
      if (!this.lostInfo.lostTs) {
        Toast("Date of Lost cannot be empty");
        return;
      }
      if (!this.lostInfo.lo || !this.lostInfo.la) {
        Toast("Place of Lost cannot be empty");
        return;
      }
      let query = {
        title: this.lostInfo.title,
        info: this.lostInfo.info,
        reward: Number(this.lostInfo.reward),
        lost_ts:
            new Date(this.lostInfo.lostTs).getTime() +
            new Date().getTimezoneOffset() * 60 * 1000,
        lo: this.lostInfo.lo,
        la: this.lostInfo.la,
      };
      // console.warn(query);
      let url = window.API_ROUTER.apiUrl + "lost/" + this.$route.query.tagId;
      this.$http.post(url, query).then((res) => {
        console.log(res);
        if (res && res.ok) {
          this.isLost(1, back);
        } else {
          Toast(this.$t("error"));
        }
      });
    },
    isLost(v, back) {
      let url =
          window.API_ROUTER.apiUrl +
          "tag/" +
          this.$route.query.tagId +
          "/is_lost";
      let query = {
        is_lost: v,
      };
      this.$http.put(url, query).then((res) => {
        if (res && res.ok) {
          if (back) {
            this.$router.go(-1);
          } else {
            Toast(this.$t("saveSuccessfully"));
            this.$router.push({
              path: "/detail",
              query: {
                tagId: this.$route.query.tagId,
              },
            });
          }
        } else {
          Toast(this.$t("error"));
        }
      });
    },
    rewardsFun(num) {
      if (num === 1) {
        this.showRewards = true;
        if (this.lostInfo.reward <= 0) {
          this.lostInfo.reward = null;
        }
      } else {
        this.lostInfo.reward = 0;
        this.rewardsActive = num;
      }
    },
    markerClick(data) {
      console.log(data);
    },
    mapClick(data) {
      console.log(data);
      this.map = null;
      this.marker = null;
      this.curPosition = [data.lnglat.lng, data.lnglat.lat];
      this.initMap();
    },
    initMap() {
      this.map = new window.AMap.Map("container", {
        resizeEnable: true,
        lang: "en", // 地图语言（en英文）
        center: this.curPosition,
        zoom: 11,
      });
      this.initMarker();
      this.map.on("click", this.mapClick);
    },
    initMarker() {
      this.marker = new window.AMap.Marker({
        position: this.curPosition,
        map: this.map,
      });
      this.marker.on("click", this.markerClick);
    },
  },
  created() {
    this.init();
  },
  mounted() {
    // this.initMap();
  },
  components: {
    MapBoxVue,
  },
};
</script>


<style lang="less" scoped>
// 对话框样式
.lost_info_address {
  width: 22px;
  img {
    display: block;
    width: 100%;
  }
}
.map_reminder_wrap {
  display: flex;
  justify-content: space-between;
}
.left_back_map {
  width: 10px;
  display: inline;
}
.rewards_div {
  height: 40px;
  width: 190px;
  background: #f2f2f2;
  border-radius: 34px;
  margin: 0 auto;
  padding: 4px;
  position: relative;
  text-align: center;
  .rewards_left {
    width: 50%;
    height: 100%;
    // background: red;
    border-radius: 34px;
    display: inline-block;
    color: #b2b2b2;
    line-height: 30px;
    position: relative;
    z-index: 1;
    overflow: hidden;
    text-overflow: ellipsis;
    white-space: nowrap;
    vertical-align: middle;
  }
  .rewards_right {
    width: 50%;
    height: 100%;
    line-height: 30px;
    // background: green;
    border-radius: 34px;
    display: inline-block;
    color: #b2b2b2;
    position: relative;
    z-index: 1;
    font-size: 14px;
  }
  .rewards_bg {
    width: calc(50% - 4px);
    height: calc(100% - 8px);
    background: #ffb40c;
    border-radius: 34px;
    display: inline-block;
    position: absolute;
    left: 4px;
    top: 4px;
    transition: 0.5s;
    z-index: 0;
  }
  .rewardsActive {
    color: #fff;
    transition: 0.5s;
  }
}

</style>

<style lang="less">
.map_div {
  .mapboxgl-ctrl-geocoder--input:focus {
    outline: none;
  }
}

.el-dialog__wrapper {
  .el-dialog {
    border-radius: 20px;
  }
}

.el-dialog{
  display: flex;
  flex-direction: column;
  align-items: center;
  margin:0 !important;
  position:absolute;
  top:50%;
  left:50%;
  transform:translate(-50%,-50%);
}

.el-dialog .el-dialog__body{
  flex:1;
}

</style>

