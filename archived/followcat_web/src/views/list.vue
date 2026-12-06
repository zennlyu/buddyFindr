<template>
  <div class="list_page padding_l_r">
    <div class="header_top_div">
      <!-- <div class="left_btn" @click="backBtn">
          <img src="../assets/back_icon.png" alt="" />
        </div> -->
      <div>
        <!-- <mt-button type="default">
        </mt-button> -->
      </div>
      <div class="right_btn" @click="personBtn">
        <img src="../assets/person_icon.png" alt="" />
      </div>
    </div>
    <div class="login_title">
      {{ $t("hi") }}<span v-if="userInfo.name">, {{ userInfo.name }}</span>
    </div>
    <div class="login_title_sub">{{ $t("listInfo") }}</div>
    <div class="list_div">
      <div
        class="list_margin_bottom"
        v-for="(item, index) in dataArr"
        :key="index"
      >
        <mt-cell-swipe
          class="list_cell_swipe"
          title=""
          :ref="'zsz' + item.tagId"
          :right="[
            {
              content: deleteName + '?',
              style: { background: '#F3693E', color: '#fff' },
              handler: () => {
                sureDelete(item, index);
              },
            },
          ]"
        >
          <div class="list_box" @click.stop="imageClickFun(item)">
            <div
              class="list_image"
              v-if="item.avt && item.avt.includes('http')"
            >
              <!-- <img src="../assets/banner.png" alt="" /> -->
              <!-- :src="
                  require('../assets/profile/' + item.avt || 'orthers1.png')
                " -->
              <img v-if="item.avt.includes('http')" :src="item.avt" alt="" />
            </div>
            <div class="list_name">{{ item.name }}</div>
            <div
              class="list_dot"
              :class="'color' + item.color"
              @click.stop="showColorBtn(item, index)"
            ></div>
          </div>
          <mt-switch
            class="list_switch"
            v-model="item.isLost"
            @change="switchChange($event, item)"
            >{{ item.isLost ? $t("lost") : $t("safe") }}</mt-switch
          >
        </mt-cell-swipe>
      </div>

      <mt-popup
        class="popup_box"
        v-model="showSelectColor"
        popup-transition="popup-fade"
      >
        <div class="popup_title">{{ $t("selectColor") }}</div>
        <div class="popup_content">
          <div
            class="three_color"
            :class="[
              activeColor === item - 1 ? 'activeColor' : '',
              'color' + item,
            ]"
            v-for="item in 6"
            :key="item"
            @click="selectColorFun(item)"
          ></div>
        </div>
        <div class="popup_footer">
          <div style="height: 40px"></div>
          <mt-button class="radius_btn" @click="selectColorOK">{{$t("ok")}}</mt-button>
        </div>
      </mt-popup>
    </div>
    <div class="scan_group">
      <div class="scan_button" @click="cameraOK">+</div>
    </div>
    <mt-popup
        class="popup_box"
        popup-transition="popup-fade"
        v-model="showScanPopUp"
    >
      <div class="self-scan-reminder">
        {{$t("scanInfo")}}
      </div>
    </mt-popup>
    <div class="bottom_expansion">
      B
    </div>
  </div>
</template>
<script>
import { MessageBox, Toast } from "mint-ui";
export default {
  name: "List",
  data() {
    return {
      showSelectColor: false,
      showScanPopUp: false,
      activeColor: 0,
      activeIndex: -1,
      dataArr: [],
      activeItem: {
        avt: "",
        color: 0,
        isLost: 0,
        name: "",
        tagId: "",
      },
      userInfo: {
        name: "",
      },
      curPosition: [],
      deleteName: "",
    };
  },
  methods: {
    init() {
      this.deleteName = this.$t("delete");
      let str = localStorage.getItem("followcat_userInfo");
      if (str) {
        this.userInfo = JSON.parse(str);
      }
      this.getAllTags();
      this.getTagFun();
      /* if (navigator.geolocation) {
        console.log(navigator.geolocation);
      }
      setTimeout(() => {
        if (navigator.geolocation) {
          this.getLoaction();
        }
      }, 1200); */
    },
    /* getLoaction() {
      navigator.geolocation.getCurrentPosition(
        (position) => {
          console.log(position);
          this.curPosition = [
            position.coords.longitude,
            position.coords.latitude,
          ];
        },
        function (e) {
          throw e.message;
        }
      );
    }, */
    personBtn() {
      this.$router.push({
        path: "/contactInfo",
      });
    },
    imageClickFun(item) {
      // console.log(item);
      // return;
      this.$router.push({
        path: "/detail",
        query: {
          tagId: item.tagId,
        },
      });
    },
    switchChange(v, item) {
      // console.log(v);
      // console.log(item);
      if (!v) {
        // 丢失
        Toast({
          message: this.$t("switchLost"),
          duration: 6000,
        });
        this.$router.push({
          path: "/lostInfo",
          query: {
            tagId: item.tagId,
          },
        });
      } else {
        // 没有丢失
        this.closeLost(item);
      }
    },
    closeLost(item) {
      let url = window.API_ROUTER.apiUrl + "tag/" + item.tagId + "/is_lost";
      let query = {
        is_lost: 0,
      };
      this.$http.put(url, query).then((res) => {
        if (res && res.ok) {
          // Toast(this.$t("saveSuccessfully"));
          Toast({
            message: this.$t("switchSafe"),
            duration: 6000,
          });
          // this.$router.push({
          //   path: "/detail",
          //   query: {
          //     tagId: item.tagId,
          //   },
          // });
        } else {
          Toast(this.$t("error"));
        }
      });
    },
    scanBtnFun() {
      this.$router.push({
        path: "/scan",
      });
    },
    cameraOK() {
      this.showScanPopUp = true;
      window.location.href("weixin://scanqrcode");
      // window.location.href = "tel:" + this.lostInfo.phone;
    },
    showColorBtn(item, index) {
      console.log(item, index);
      this.activeItem = item;
      this.activeColor = item.color;
      this.activeIndex = index;
      this.showSelectColor = true;
    },
    selectColorFun(item) {
      this.activeColor = Number(item) - 1;
    },
    selectColorOK() {
      let url = window.API_ROUTER.apiUrl + "tag/";
      this.$http
        .put(url + this.activeItem.tagId + "/color", {
          color: this.activeColor,
        })
        .then((res) => {
          console.log(res);
          if (res && res.ok) {
            this.showSelectColor = false;
            this.getAllTags();
          } else {
            Toast(this.$t("error"));
          }
        });
    },
    sureDelete(item, index) {
      console.log(item, index);
      const sure = this.$t("sureDelete");
      MessageBox({
        title: "",
        message: `${sure} <strong>${item.name}</strong> ? `,
        confirmButtonText: this.$t("ok"),
        cancelButtonText: this.$t("cancel"),
        showCancelButton: true,
      }).then((res) => {
        // console.log(res);
        if (res === "confirm") {
          let url = window.API_ROUTER.apiUrl + "tag/" + item.tagId;
          this.$http.delete(url).then((res) => {
            console.log(res);
            if (res) {
              Toast({
                message: this.$t("deletedSuccessfully"),
              });
              this.getAllTags();
            } else {
              Toast({
                message: this.$t("error"),
              });
            }
          });
        }
      });
    },
    nextFun() {
      this.$router.push({
        path: "/addEdit",
      });
    },
    getAllTags() {
      let url = window.API_ROUTER.apiUrl + "tags";
      // let url = window.API_ROUTER.apiUrl + "breeds";
      this.$http
        .get(url, {
          headers: {
            // access_token: localStorage.getItem("followcat_accessToken"),
          },
        })
        .then((res) => {
          console.log(res);
          if (res.list && res.list.length > 0) {
            let arr = [];
            for (const v of res.list) {
              v.isLost = v.isLost === 0 ? false : true;
              arr.push(v);
            }
            this.dataArr = arr;
            console.log(arr);
          } else {
            let arr = [];
            for (const v of res.list) {
              v.isLost = v.isLost === 0 ? false : true;
              arr.push(v);
            }
            this.dataArr = arr;
            console.log(arr);
          }
        });
    },
  },
  created() {
    this.init();
  },
  components: {},
};
</script>
<style lang="less" scoped>
.scan_button {
  width: 40px;
  height: 40px;
  position: relative;

  border-radius: 50%;
  background: #ffb40c;
  //transform: translateX(-300%);
  display: flex;
  align-items: center;
  justify-content: center;
  color: #fff;
  //font-size: 24px;
  margin-right: 4px;
}
.self-scan-reminder {
  //position: absolute;
  //left: 46%;
  //bottom: 11.3%;
  //border-radius: 50%;
  //transform: translateX(-30%);
  display: flex;
  padding: 50px;
  align-items: center;
  justify-content: center;
  text-align:center;
  font-size: 15px;
}
.scan_group {
  display: flex;
  align-items: center;
  justify-content: center;
}
.list_page {
  position: relative;
}
.list_name {
  word-break: break-all;
}
.bottom_expansion {
  margin: 25px;
  color: white;
}
</style>
    