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
    <div class="login_title">
      {{ $t("addEdit") }}<br />{{ $t("yourThing") }}
    </div>
    <div class="login_form">
      <div class="login_list form_list">
        <div class="form_left">{{ $t("profile") }}</div>
        <div class="form_right" style="text-align: center">
          <div class="form_profile">
            <div class="profile_image" @click="selectProfile">
              <!-- <img src="../assets/banner.png" alt="" /> -->
              <img
                v-if="tagInfo.avt && tagInfo.avt.includes('http')"
                :src="tagInfo.avt"
                alt=""
              />

              <div class="profile_pen">
                <!-- <input
                  type="file"
                  class="profile_file"
                  accept="image/png, image/jpeg, image/jpg, image/gif"
                  @change="uploadFile($event)"
                /> -->
              </div>
            </div>
          </div>
        </div>
      </div>

      <div class="login_list">
        <mt-field
          type="text"
          :label="$t('name')"
          v-model="tagInfo.name"
          :attr="{ maxlength: 20 }"
        ></mt-field>
      </div>

      <div class="login_list">
        <mt-field
          type="text"
          :label="$t('intro')"
          :placeholder="$t('breedsOrOther')"
          v-model="tagInfo.intro"
          :attr="{ maxlength: 30 }"
        ></mt-field>
      </div>

      <div class="login_list form_list">
        <div class="form_left">{{ $t("photos") }} <br />{{ $t("up4") }}</div>
        <div class="form_right">
          <div class="form_photos">
            <div
              class="photo_div"
              @click="deleteImg(item, index)"
              v-for="(item, index) in photos"
              :key="index"
              v-show="index < 4"
            >
              <!-- <img src="../assets/banner.png" /> -->
              <img :src="item" />
              <!-- <div class="photo_add" v-else>+</div> -->
              <div class="photo_delete"></div>
              <!-- <input
                class="photo_file"
                type="file"
                multiple="multiple"
                accept="image/png, image/jpeg, image/jpg, image/gif"
                @change="inputImage($event, index)"
              /> -->
            </div>
            <!-- 添加图片按钮 -->
            <div class="photo_div" v-if="photos.length <= 3">
              <div class="photo_add">+</div>
              <input
                class="photo_file"
                type="file"
                multiple="multiple"
                accept="image/png, image/jpeg, image/jpg, image/gif"
                @change="inputImage"
              />
            </div>
          </div>
        </div>
      </div>

      <div class="login_list form_list" style="padding-top: 12px">
        <div class="form_left">{{ $t("tagColor") + "*" }}</div>
        <div class="form_right">
          <div
            class="list_dot"
            style="margin-left: 20px"
            :class="'color' + tagInfo.color"
            @click.stop="showColorBtn()"
          ></div>
        </div>
      </div>

      <div class="login_button">
        <mt-button @click="nextFun" size="normal" class="radius_btn long_btn">{{
          $t("ok")
        }}</mt-button>
      </div>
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
        <mt-button class="radius_btn" @click="selectColorOK">
          {{$t("ok")}}
        </mt-button>
      </div>
    </mt-popup>

    <mt-popup
      class="popup_box"
      v-model="showSelectProfile"
      popup-transition="popup-fade"
    >
      <div class="popup_title">
        {{ $t("pickProfile") }}
        <mt-button
          @click="pickFun"
          class="radius_btn select_profile_btn"
          size="small"
          >{{ $t("pick") }}
        </mt-button>
      </div>
      <!-- <div class="popup_content"> -->
      <div class="show_cur_profile">
        <!-- <img :src="require('../assets/profile/' + pickName)" /> -->
        <img :src="pickName" />
      </div>
      <!-- </div> -->
      <div class="show_profile_list">
        <div class="profile_li" v-for="(item, key) in profileArr" :key="key">
          <div class="li_tit">{{ key }}</div>
          <img
            v-for="(ite, ind) in item"
            :key="ind"
            :class="{ active: ite.active }"
            @click="selectCurImg(ite, ind, key)"
            :src="ite.name"
          />
        </div>
      </div>
    </mt-popup>

  </div>
</template>
<script>
import { Toast, MessageBox } from "mint-ui";
export default {
  name: "AddEdit",
  data() {
    return {
      showSelectColor: false,
      activeColor: 1,
      profileList: {
        cat: [
          {
            name: "cat1.png",
            active: true,
          },
          {
            name: "cat2.png",
            active: false,
          },
          {
            name: "cat3.png",
            active: false,
          },
        ],
        dog: [
          {
            name: "dog1.png",
            active: false,
          },
          {
            name: "dog2.png",
            active: false,
          },
          {
            name: "dog3.png",
            active: false,
          },
        ],
        people: [
          {
            name: "people1.png",
            active: false,
          },
          {
            name: "people2.png",
            active: false,
          },
          {
            name: "people3.png",
            active: false,
          },
        ],
        backpack: [
          {
            name: "backpack1.png",
            active: false,
          },
        ],
        bike: [
          {
            name: "bike1.png",
            active: false,
          },
        ],
        camera: [
          {
            name: "camera1.png",
            active: false,
          },
        ],
        handbag: [
          {
            name: "handbag1.png",
            active: false,
          },
        ],
        headphones: [
          {
            name: "headphones1.png",
            active: false,
          },
        ],
        keys: [
          {
            name: "keys1.png",
            active: false,
          },
        ],
        luggage: [
          {
            name: "luggage1.png",
            active: false,
          },
        ],
        umbrella: [
          {
            name: "umbrella1.png",
            active: false,
          },
        ],
        wallet: [
          {
            name: "wallet1.png",
            active: false,
          },
        ],
        orthers: [
          {
            name: "orthers1.png",
            active: false,
          },
        ],
      },
      showSelectProfile: false,
      photos: [],
      tagInfo: {
        userid: "",
        tagId: "",
        name: "",
        avt: "https://tag.followcat.net/res/avt/tag_official/others/others.svg",
        intro: "",
        photos: [],
        zone: "",
        phone: "",
        email: "",
        color: 0,
      },
      pickName: "https://tag.followcat.net/res/avt/tag_official/others/others.svg",
      profileArr: [],
    };
  },
  methods: {
    init() {
      const token = localStorage.getItem("followcat_accessToken");
      if (token && !this.$route.query.tagId) {
        console.log("Token 是: ", token);
        this.$router.push({
          path: "/addEdit",
        });
      }
      this.getAvatars();
      this.getTagFun();
    },

    getAvatars() {
      let url = window.API_ROUTER.apiUrl + "avatars";
      this.$http.get(url).then((res) => {
        // console.warn(res);
        if (res && res.list.length > 0) {
          let all = {};
          for (const v of res.list) {
            let arr = [];
            for (const k of v.avts) {
              arr.push({
                name: k,
                active: false,
              });
            }
            console.log(v.categ);
            all[v.categ] = arr;
          }
          console.warn(all);
          this.profileArr = all;
        } else {
          this.profileArr = [];
        }
      });
    },

    selectColorOK() {
      this.tagInfo.color = this.activeColor;
      this.showSelectColor = false;
    },

    selectColorFun(item) {
      this.activeColor = Number(item) - 1;
    },

    showColorBtn() {
      this.activeColor = this.tagInfo.color;
      this.showSelectColor = true;
    },

    pickFun() {
      this.showSelectProfile = false;
      this.tagInfo.avt = this.pickName;
    },

    selectCurImg(ite, ind, key) {
      for (const k in this.profileArr) {
        if (Object.hasOwnProperty.call(this.profileArr, k)) {
          for (const v of this.profileArr[k]) {
            v.active = false;
          }
        }
      }
      this.profileArr[key][ind].active = true;
      this.pickName = this.profileArr[key][ind].name;
    },

    selectProfile() {
      if (this.tagInfo.avt && this.tagInfo.avt.includes("http")) {
        this.pickName = this.tagInfo.avt;
        for (const k in this.profileArr) {
          if (Object.hasOwnProperty.call(this.profileArr, k)) {
            for (const v of this.profileArr[k]) {
              v.active = false;
            }
          }
        }
      }
      this.showSelectProfile = true;
    },

    deleteImg(item, index) {
      console.log(item, index);
      let uuid = "";
      if (item.includes("/")) {
        let arr = item.split("/");
        uuid = arr[arr.length - 1];
      } else {
        return;
      }
      console.log(uuid);
      const sure = this.$t("sureDelete");
      MessageBox({
        title: "",
        message: `${sure} ? `,
        confirmButtonText: this.$t("ok"),
        cancelButtonText: this.$t("cancel"),
        showCancelButton: true,
      }).then((res) => {
        console.log(res);
        if (res === "confirm") {
          let url = window.API_ROUTER.apiUrl + "upload/avt/" + uuid;
          this.$http.delete(url).then((res) => {
            console.log(res);
            if (res && res.ok) {
              this.photos.splice(index, 1);
              this.tagInfo.photos.splice(index, 1);
              Toast({
                message: this.$t("deletedSuccessfully"),
              });
              // this.init();
            } else {
              Toast({
                message: this.$t("error"),
              });
            }
          });
        }
      });
    },

    backBtn() {
      // if (this.$route.query.scan == 1) {
      //   this.nextFun();
      // } else {
      //   this.nextFun("back");
      // }
      this.$router.push({
        path: "/list",
      });
    },

    nextFun(back) {
      if (!this.tagInfo.name) {
        Toast(this.$t("fillName"));
        return;
      }
      if (!this.tagInfo.intro) {
        Toast(this.$t("fillIntro"));
        return;
      }
      if (!this.tagInfo.photos) {
        Toast(this.$t("fillPhotos"));
        return;
      }
      if (this.tagInfo.photos.length === 0) {
        Toast(this.$t("fillPhotos"));
        return;
      }
      let url = window.API_ROUTER.apiUrl + "tag/";
      let pic = [];
      for (const v of this.tagInfo.photos) {
        if (v) {
          pic.push(v);
        }
      }
      let query = {
        tag_id: this.$route.query.tagId,
        name: this.tagInfo.name,
        avt: this.tagInfo.avt,
        photos: pic,
        intro: this.tagInfo.intro,
        color: this.tagInfo.color,
      };
      this.selectColorOKFun();
      this.$http.post(url + this.$route.query.tagId, query).then((res) => {
        console.log(res);
        console.log(back);
        if (res && res.ok) {
          if (back === "back") {
            this.$router.go(-1);
          } else {
            Toast(this.$t("saveSuccessfully"));
            this.$router.push({
              path: "/list",
            });
          }
        } else {
          this.$router.push({
            path: "/list",
          });
          Toast(this.$t("error"));
        }
      });
    },

    selectColorOKFun() {
      let url = window.API_ROUTER.apiUrl + "tag/";
      this.$http
        .put(url + this.$route.query.tagId + "/color", {
          color: this.tagInfo.color,
        })
        .then((res) => {
          console.log(res);
        });
    },

    getTagFun() {
      // let url = window.API_ROUTER.apiUrl + "tag/";
      let url = window.API_ROUTER.apiUrl + "lost/";
      this.$http
        .get(url + this.$route.query.tagId, {
          params: {
            scan: this.$route.query.scan || 0,
          },
        }).then(res => {
          console.log("getTagFun ->", res);
          if (res) {
            console.log("已经编辑过吊牌信息")
            // 已经编辑过吊牌信息
            // console.log(this.$route.query.scan);
            // console.log(typeof this.$route.query.scan);
            this.tagInfo = res;
            if (res.photos) {
              this.photos = res.photos;
            }
            if (this.$route.query.scan == "1") {
              this.$router.push({
                path: "/detail",
                query: {
                  tagId: this.$route.query.tagId,
                },
              });
            } else {
              // test
              // this.$set(this.tagInfo, "color", 1);
              // this.photos = [];
              // for (let i = 0; i < res.photos.length; i++) {
              //   this.photos.push(res.photos[i]);
              // }
            }
          } else {
            console.log("还没编辑吊牌信息")
            Toast("还没编辑吊牌信息");
            // 还没编辑吊牌信息
          }
        }).catch(err => {
          // Toast("该吊牌尚未被绑定");
          console.log("ERR:", err);//代码错误、请求失败捕获
      });
    },

    inputImage(e) {
      if (e.target.files.length + this.photos.length > 4) {
        Toast(this.$t("noMorePhotos"));
        return;
      }
      let file = e.target.files;
      console.warn(file.length);
      // if (file.length === 1) {
      //   // eslint-disable-next-line
      //   this.inputFile(file[0], index);
      // } else {
      //   this.photos = ["", "", "", ""];
      //   this.tagInfo.photos = [];
      //   for (let i = 0; i < file.length; i++) {
      //     this.inputFile(file[i], i);
      //   }
      // }
      // this.photos = [];
      for (let i = 0; i < file.length; i++) {
        this.inputFile(file[i], i);
        console.log(this.photos.length)
      }
    },

    inputFile(file, index) {
      console.warn(index);
      // let str = this.tagInfo.photos[index] || "";
      let url = window.API_ROUTER.apiUrlUpload + "upload/avt";
      /* if (str.includes("/")) {
        let arr = str.split("/");
        let val = arr[arr.length - 1];
        if (val && val.length > 35) {
          this.deleteFile(val);
        }
      } */
      // console.log(url);
      // let file = e.target.files[0];
      // 上传之前要处理一下文件 因为文件是二进制的，要利用 FormData 实例对象进行处理
      const formData = new FormData();
      // append方法把文件添加到 FormData实例对象中 第一个参数：文件名 第二个参数：要上传的文件
      formData.append("file", file);
      // let zui = file.type.slice(file.type.indexOf("/") + 1, file.type.length);
      console.log(this.photos.length)
      setTimeout(() => {
        this.$http
          .post(url, formData)
          // .post(url, file)
          .then((res) => {
            // console.log(res);
            if (res && res.path) {
              console.log("Post 之前", this.photos.length, res.path)
              this.tagInfo.photos.push(res.path);
              this.photos.push(res.path);
              // this.$set(this.photos, index, "");
              // setTimeout(() => {
              //   this.$set(this.photos, index, res.path);
              // }, 300);
              // this.photos[index] = res.path;
              console.log("Post 之后",this.photos.length)
              console.log(this.photos.length)
            } else {
              console.log(this.photos.length)
              this.tagInfo.photos[index] = "";
              Toast(this.$t("error"));
            }
            console.log(this.photos.length)
          });
      }, 300);
    },

    uploadFile(e) {
      // console.log(e);
      // return;
      let arr = this.tagInfo.avt.split("/");
      let val = arr[arr.length - 1];
      let url = window.API_ROUTER.apiUrlUpload + "upload/avt";
      if (val && val.length > 35) {
        // 有uuid
        this.deleteFile(val);
      }
      let file = e.target.files[0];
      // 上传之前要处理一下文件 因为文件是二进制的，要利用 FormData 实例对象进行处理
      const formData = new FormData();
      // append方法把文件添加到 FormData实例对象中 第一个参数：文件名 第二个参数：要上传的文件
      formData.append("file", file);
      this.$http
        .post(url, formData)
        // .post(url, file)
        .then((res) => {
          if (res && res.path) {
            // this.tagInfo.avt = res.path + ".png";
            this.tagInfo.avt = "";
            setTimeout(() => {
              this.tagInfo.avt = res.path;
            }, 1000);
          } else {
            this.tagInfo.avt = "";
            Toast(this.$t("error"));
          }
          // console.log(res);
        });
    },

    deleteFile(uuid) {
      let url = window.API_ROUTER.apiUrlUpload + "upload/avt/" + uuid;
      this.$http.delete(url).then((res) => {
        console.log(res);
      });
    },

  },

  created() {
    this.init();
  },
};
</script>
    