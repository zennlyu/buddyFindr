// //对于axios进行二次封装，想用它的请求和响应拦截器
// import axios from "axios";
// import { Indicator } from 'mint-ui';
// import Toast from "mint-ui/packages/toast/src/toast";
// import router from '../router/index'
// // axios.defaults.withCredentials = true
// // axios.defaults.crossDomain = true
// // 配置请求的根路径
// // axios.defaults.baseURL = '/v1/'
// //1：利用axios对象的方法create，去创建一个axios实例
// //2：requeset就是axios，只不过稍微配置一下
// const requests = axios.create({
//     //配置对象
//     // 基础路径，发请求时候，路径中会出现api
//     // baseURL: "/api",
//     //代表请求超时的时间5s
//     timeout: 30000,
// });
//
// //请求拦截器：在发请求之前，请求拦截器可以检测到，可以在请求发出去之前做一些事情
// requests.interceptors.request.use((config) => {
//     //config：配置对象，对象里面有一个属性很重要，headers请求头
//     console.log(config);
//     if (config.method === 'post' || config.method === 'put') {
//         config.headers["fc-sign"] = 'REDACTED';
//         // config.headers["fc-sign"] = window.md5.hamcHex("REDACTED", 'REDACTED');
//     }
//     let token = localStorage.getItem('followcat_accessToken');
//     // config.headers["FC-Sign"] = 'REDACTED';
//     if (!config.url.includes('vcode')) {
//         if (token) {
//             config.headers["Authorization"] = 'Bearer ' + token;
//         }
//     }
//     Indicator.open();
//     return config;
// });
//
// //响应拦截器
// requests.interceptors.response.use((res) => {
//     //成功的回调函数：服务器响应数据回来以后，响应拦截器可以检测到，可以做一些事情
//     Indicator.close();
//     return res.data;
// }, (error) => {
//     console.error(error);
//     Indicator.close();
//     // error.response.status === 0
//     // if ((error.response.status === 401) && !error.config.url.includes("api.mapbox.com")) {
//     if ((error.response.status === 401) && !error.config.url.includes("api.mapbox.com")) {
//         let urls = window.API_ROUTER.apiUrl + "refresh";
//         let pid = localStorage.getItem("followcat_visitorId");
//         let userid = localStorage.getItem("followcat_userid");
//         let refreshT = localStorage.getItem("followcat_refreshToken");
//         // Toast('Please login');
//         // window.localStorage.setItem("followcat_accessToken", "");
//         // window.localStorage.setItem("followcat_refreshToken", "");
//         // window.localStorage.setItem("followcat_userid", "");
//         // window.localStorage.setItem("followcat_userInfo", "");
//         // window.localStorage.setItem("followcat_visitorId", "");
//         // router.push('/')
//         this.$http.post(urls, {
//             client_ver: "1.0.1",
//             pid: pid,
//             userid: userid,
//             refresh_token: refreshT
//         }).then((res) => {
//             window.localStorage.setItem("followcat_accessToken", res.accessToken);
//             window.localStorage.setItem("followcat_refreshToken", res.refreshToken);
//             window.localStorage.setItem("followcat_userid", res.userid);
//             localStorage.setItem("followcat_accessToken", res.accessToken);
//             localStorage.setItem("followcat_refreshToken", res.refreshToken);
//             localStorage.setItem("followcat_userid", res.userid);
//         }).catch(
//             Toast(this.$t("expire")),
//             router.push('/')
//         )
//     } else {
//         // Toast().close();
//         // Toast(error.response.data.message || error.response.data.reason);
//     }
//     //响应失败的回调函数
//     return Promise.reject(error);
// })
//
// // // 定义一个函数，用来获取 accesstoken 和 refreshtoken
// // function getToken() {
// //     // 发送请求，获取 accesstoken 和 refreshtoken
// //     this.$http.get('/v1/token').then(res => {
// //         // 获取到 accesstoken 和 refreshtoken 后，将其存储到 token 变量中
// //         token.accesstoken = res.data.accesstoken;
// //         token.refreshtoken = res.data.refreshtoken;
// //     })
// // }
// //
// // // 定义一个函数，用来刷新 accesstoken
// // function refreshToken() {
// //     // 发送请求，刷新 accesstoken
// //     this.$http.post('/v1/refresh', {
// //         userid: this.userid,
// //         refresh_token: localStorage.getItem("followcat_refreshToken")
// //     }).then(res => {
// //         // 刷新 accesstoken 成功后，将新的 accesstoken 存储到 token 变量中
// //         token.accesstoken = res.data.accesstoken;
// //         // eslint-disable-next-line
// //     }).catch(err => {
// //         // 刷新 accesstoken 失败后，提示用户重新登录
// //         alert('accesstoken 已过期，请重新登录！');
// //     })
// // }
//
//
// // // 定义一个函数，用来检查 accesstoken 是否过期
// // function checkToken() {
// //     // 发送请求，检查 accesstoken 是否过期
// //     this.$http.get('/v1/check', {
// //         params: {
// //             accesstoken: token.accesstoken
// //         }
// //     }).then(res => {
// //         // 如果 accesstoken 未过期，则正常返回数据
// //         // 如果 accesstoken 已过期，则调用 refreshToken 函数，刷新 accesstoken
// //         if (res.data.code === 401) {
// //             refreshToken();
// //         }
// //     })
// // }
// //
// // // 在页面加载完成后，调用 getToken 函数，获取 accesstoken 和 refreshtoken
// // window.onload = function() {
// //     console.log()
// //     getToken();
// // }
// //
// // // 在每次发送请求前，调用 checkToken 函数，检查 accesstoken 是否过期
// // this.$http.interceptors.request.use(config => {
// //     checkToken();
// //     return config;
// // })
//
//
// //对外暴露
// export default requests;

//对于axios进行二次封装，想用它的请求和响应拦截器
import axios from "axios";
import { Indicator, Toast } from 'mint-ui';
import router from '../router/index'
// axios.defaults.withCredentials = true
// axios.defaults.crossDomain = true
// 配置请求的根路径
// axios.defaults.baseURL = '/v1/'
//1：利用axios对象的方法create，去创建一个axios实例
//2：requeset就是axios，只不过稍微配置一下
const requests = axios.create({
    //配置对象
    // 基础路径，发请求时候，路径中会出现api
    // baseURL: "/api",
    //代表请求超时的时间5s
    // timeout: 100000,
});
//请求拦截器：在发请求之前，请求拦截器可以检测到，可以在请求发出去之前做一些事情
requests.interceptors.request.use((config) => {
    //config：配置对象，对象里面有一个属性很重要，headers请求头
    console.log(config);
    if (config.method === 'post' || config.method === 'put') {
        config.headers["fc-sign"] = 'REDACTED';
        // config.headers["fc-sign"] = window.md5.hamcHex("REDACTED", 'REDACTED');
    }
    let token = localStorage.getItem('followcat_accessToken');
    // config.headers["FC-Sign"] = 'REDACTED';
    if (!config.url.includes('vcode')) {
        if (token) {
            config.headers["Authorization"] = 'Bearer ' + token;
        }
    }
    Indicator.open();
    return config;
});
//响应拦截器
requests.interceptors.response.use((res) => {
    //成功的回调函数：服务器响应数据回来以后，响应拦截器可以检测到，可以做一些事情
    Indicator.close();
    return res.data;
}, (error) => {
    console.error(error);
    Indicator.close();
    // error.response.status === 0
    if ((error.response.status === 401) && !error.config.url.includes("api.mapbox.com")) {
        // Toast('Please login');
        window.localStorage.setItem("followcat_accessToken", "");
        window.localStorage.setItem("followcat_refreshToken", "");
        window.localStorage.setItem("followcat_userid", "");
        window.localStorage.setItem("followcat_userInfo", "");
        window.localStorage.setItem("followcat_visitorId", "");
        router.push('/')
    } else {
        // Toast().close();
        Toast(error.response.data.message || error.response.data.reason);
    }
    //响应失败的回调函数
    return Promise.reject(error);
})

//对外暴露
export default requests;
