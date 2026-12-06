<template>
  <div :id="id" :style="styleObj">
    <div v-if="map && this.allowClick === true" class="amap_position" @click="positionClick"></div>
    <div v-if="map && this.allowClick === false" class="amap_position" @click="positionLostClick"></div>
  </div>
</template>

<script>
import mapboxgl from "mapbox-gl/dist/mapbox-gl";
import MapboxLanguage from "@mapbox/mapbox-gl-language";
import { location } from "../config/aMapLocation";
import { Toast } from "mint-ui";

export default {
  data() {
    return {
      map: null,
      marker: null,
      curLanguage: "EN",
      initialLng: Number,
      initialLat: Number,
    };
  },
  props: {
    defaultAddress: String,
    defaultLng: Number,
    defaultLat: Number,
    lat: Number,
    lng: Number,
    id: {
      Type: String,
      default: "mapboxId",
    },
    styleObj: Object,
    isShowSearch: Boolean,
    isFixed: Boolean,
    allowClick: Boolean,
    positionClicks: Function,
  },
  methods: {
    getAmapLocation() {
      let _that = this;
      let geolocation = location.initMap("map-container");
      console.log("getAmapLocation is ongoing!")
      console.log(_that.lat, _that.lng)
      window.AMap.event.addListener(geolocation, "complete", result => {
        _that.lat = result.position.lat;
        _that.lng = result.position.lng;
      });
      // geolocation.on("complete", (result) => {
      //   _that.lat = result.position.lat;
      //   _that.lng = result.position.lng;
      // })
      console.log(_that.lat, _that.lng)
    },

    mapboxFun(lng, lat) {
      // let arr = [113.926642, 22.767072];
      let arr = [lng, lat];
      console.log("当前位置在: " + arr);
      mapboxgl.accessToken = "pk.REDACTED";

      this.map = new mapboxgl.Map({
        container: this.id, // container ID
        style: "mapbox://styles/mapbox/streets-v11", // style URL
        center: arr, // starting position [lng, lat]
        zoom: 15, // starting zoom
        trackResize: true,
        interactive: this.isFixed,
      });

      this.marker = new mapboxgl.Marker({
        draggable: false,
        color: "#6C7EF4",
      });

      const mapG = new window.MapboxGeocoder({ // eslint-disable-line no-unused-vars
        accessToken: mapboxgl.accessToken,
        mapboxgl,
        language: this.curLanguage === "EN" ? "en" : "zh",
        // language: "zh",
        limit: 5,
        // enableGeolocation: true,
        // worldview: "cn",
        // collapsed: true,
        countries: this.curLanguage === "EN" ? "" : "cn",
      });

      // const geolocate = new mapboxgl.GeolocateControl({
      //   positionOptions: {
      //     enableHighAccuracy: true
      //   },
      //   trackUserLocation: true
      // });

      // const position = sessionStorage.getItem("followcat_position");
      // if (position) {
      //   arr = JSON.parse(position);
      // }
      if (this.defaultAddress) {
        arr = [this.defaultLng, this.defaultLat];
      }

      if (this.defaultAddress) {
        this.map.setCenter(arr);
        this.marker.setLngLat(arr);
        this.marker.addTo(this.map);
      }

      // this.map.addControl(mapG, "top-left");
      // this.map.addControl(new mapboxgl.NavigationControl());
      // this.map.addControl(geolocate, "top-right")
      if (this.allowClick) {
        this.map.on("click", (e) => {
          const features = this.map.queryRenderedFeatures(e.point);
          if (features.length === 0) {
            Toast(this.$t("invalidAddress"));
            return;
          }
          let address = "";
          const { lng } = e.lngLat;
          const { lat } = e.lngLat;
          if (Object.keys(features[0].properties).includes("name")) {
            address = features[0].properties.name;
          } else {
            // Toast("没有名字");
            Toast(this.$t("invalidAddress"));
            // address = `[ ${lng}, ${lat} ]`;
            address = "";
          }
          console.log(address);
          /* console.log(features);
                  // console.log(e); */
          // this.$emit("addressEmit", address);
          // this.$emit("lngEmit", lng);
          // this.$emit("latEmit", lat);

          this.$emit("lnglatEmit", address, lng, lat);

          this.map.setCenter(e.lngLat);
          this.marker.setLngLat(e.lngLat);
          this.marker.addTo(this.map);
        });
      }

      // if (this.isShowSearch) {
      //   const mapG = new window.MapboxGeocoder({
      //     accessToken: mapboxgl.accessToken,
      //     mapboxgl,
      //     language: this.curLanguage === "EN" ? "en" : "zh",
      //     // language: "zh",
      //     limit: 5,
      //     // enableGeolocation: true,
      //     // worldview: "cn",
      //     // collapsed: true,
      //     countries: this.curLanguage === "EN" ? "" : "cn",
      //   });
      //   this.map.addControl(mapG, "top-left");
      //   this.map.addControl(new mapboxgl.NavigationControl());
      //   this.map.on("click", (e) => {
      //     const features = this.map.queryRenderedFeatures(e.point);
      //     if (features.length === 0) {
      //       Toast(this.$t("invalidAddress"));
      //       return;
      //     }
      //     let address = "";
      //     const { lng } = e.lngLat;
      //     const { lat } = e.lngLat;
      //     if (Object.keys(features[0].properties).includes("name")) {
      //       address = features[0].properties.name;
      //     } else {
      //       // Toast("没有名字");
      //       Toast(this.$t("invalidAddress"));
      //       // address = `[ ${lng}, ${lat} ]`;
      //       address = "";
      //     }
      //     console.log(address);
      //     /* console.log(features);
      //             // console.log(e); */
      //     // this.$emit("addressEmit", address);
      //     // this.$emit("lngEmit", lng);
      //     // this.$emit("latEmit", lat);
      //
      //     this.$emit("lnglatEmit", address, lng, lat);
      //
      //     this.marker.setLngLat(e.lngLat);
      //     this.marker.addTo(this.map);
      //   });
      //   mapG.on("result", (e) => {
      //     mapG.clear();
      //     console.log(e);
      //     const address = e.result.text;
      //     const lng = e.result.center[0];
      //     const lat = e.result.center[1];
      //     // this.$emit("addressEmit", address);
      //     // this.$emit("lngEmit", lng);
      //     // this.$emit("latEmit", lat);
      //     this.$emit("lnglatEmit", address, lng, lat);
      //     this.marker.setLngLat(e.result.center);
      //     this.marker.addTo(this.map);
      //   });
      // }

      // 设置语言
      if (mapboxgl.getRTLTextPluginStatus() === "unavailable") {
        var language = new MapboxLanguage({
          defaultLanguage: this.curLanguage === "EN" ? "en" : "zh-Hans",
        });
        // var language = new MapboxLanguage({ defaultLanguage: "zh-Hans" });
        this.map.addControl(language);
      }
    },

    positionClick() {
      // let arr = [this.defaultLng, this.defaultLat];
      let current_arr = [this.initialLng, this.initialLat];
      console.log("initialLatLng", this.initialLat, this.initialLng);
      console.log(current_arr);
      this.map.setCenter(current_arr);
      // this.marker.setLngLat(current_arr);
      // this.marker.addTo(this.map);
    },
    positionLostClick() {
      let current_arr = [this.defaultLng, this.defaultLat];
      console.log(current_arr);
      this.map.setCenter(current_arr);
    },
    positionClickFixed() {
      // let arr = [this.defaultLng, this.defaultLat];
      // let current_arr = [this.lng, this.lat];
      // console.log(current_arr);
      // this.map.setCenter(current_arr);
      // this.marker.setLngLat(current_arr);
      // this.marker.addTo(this.map);
    },
  },

  beforeCreate() {
    this.curLanguage = window.API_ROUTER.curLanguage;
    let geolocation = location.initMap("map-container");
    console.log("getAmapLocation is ongoing!")
    window.AMap.event.addListener(geolocation, "complete", result => {
      this.lat = result.position.lat;
      this.lng = result.position.lng;
    });
    console.log("Mounted jieduan", this.lat, this.lng)
  },

  created() {
    // this.getLocationCurrent();

    // geolocation.on("complete", (result) => {
    //   _that.lat = result.position.lat;
    //   _that.lng = result.position.lng;
    // })
    // // 获取当前位置的经纬度
    // let data = {
    //   key: "XYVBZ-5IL6X-W6W44-ZQ6BP-UAM33-RTB7F" //这个key就是你申请的密钥
    // };
    // let url = "https://apis.map.qq.com/ws/location/v1/ip"; //这个就是地理位置信息的接口
    // data.output = "jsonp";
    // this.$jsonp(url, data).then(res => {
    //   console.log(res,123);
    //   this.lat = res.result.location.lat;
    //   this.lng = res.result.location.lng;
    //   console.log(this.lat, this.lng)
    //   // console.log(res.result.location,1234);
    // }).catch(error => {
    //   console.log(error,456);
    // });
  },

  mounted() {
    this.curLanguage = window.API_ROUTER.curLanguage;
    let geolocation = location.initMap("map-container");
    console.log("getAmapLocation is ongoing!")
    window.AMap.event.addListener(geolocation, "complete", result => {
      this.lat = result.position.lat;
      this.lng = result.position.lng;
      this.initialLat = result.position.lat;
      this.initialLng = result.position.lng;
      console.log(this.lat, this.lng);
      console.log("initialLatLng", this.initialLat, this.initialLng);
      this.mapboxFun(this.lng, this.lat);
    });
  },
};
</script>

<style lang="less"></style>
