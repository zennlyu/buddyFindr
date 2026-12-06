import Vue from 'vue'
import App from './App.vue'
import router from './router/index'

import MintUI from 'mint-ui'
import 'mint-ui/lib/style.css'
Vue.use(MintUI)
// import Axios from 'axios';
import Axios from './config/axios';
Vue.prototype.$http = Axios;
import "./style/public.less";
import 'mapbox-gl/dist/mapbox-gl.css';
Vue.config.productionTip = false;

import "../public/hmac.md5";

// 2022-09-24-引入指纹
import { fpjsPlugin } from '@fingerprintjs/fingerprintjs-pro-vue-v2';
Vue.use(fpjsPlugin, {
  loadOptions: {
    apiKey: "3ywC5iDFdI31ae0cVjBF",
  },
});

// 2022-10-11-加入中英文
import VueI18n from 'vue-i18n';
Vue.use(VueI18n);
import { messages } from './config/language';

// 通过选项创建 VueI18n 实例
const i18n = new VueI18n({
  locale: 'EN', // 设置地区
  messages, // 设置地区信息
})


// 2022-10-30-谷歌登录
import GSignInButton from 'vue-google-signin-button'
Vue.use(GSignInButton);

window.MyVue = new Vue({
  router,
  i18n,
  render: h => h(App),
}).$mount('#app')

// 2022-11-30-引入高德地图
import { VueJsonp } from 'vue-jsonp'
Vue.use(VueJsonp)

// 引入 Element-UI 以实现国际化
import ElementUI from 'element-ui'
// eslint-disable-next-line
import zhLocale from 'element-ui/lib/locale/lang/zh-CN'
// eslint-disable-next-line
import locale from 'element-ui/lib/locale/lang/en'
//eslint-disable-next-line
import ElementLocale from 'element-ui/lib/locale'
import 'element-ui/lib/theme-chalk/index.css';
// ElementLocale.i18n((key, value) => i18n.t(key, value))
Vue.use(ElementUI, {i18n: (key, value) => i18n.t(key,value)})


// 引入 ant-deign-vue
import Antd from 'ant-design-vue'
import 'ant-design-vue/dist/antd.css';
import moment from 'moment';
import 'moment/locale/zh-cn';
moment.locale('zh-cn');
Vue.use(Antd)
