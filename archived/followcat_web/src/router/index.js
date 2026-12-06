import Vue from "vue";
import Router from "vue-router";

Vue.use(Router);

// const Home = r => require.ensure([], () => r(require("@/views/home.vue")), "Home");
const Scan = r => require.ensure([], () => r(require("@/views/scan.vue")), "Scan");
const Login = r => require.ensure([], () => r(require("@/views/login.vue")), "Login");
const ContactInfo = r => require.ensure([], () => r(require("@/views/contactInfo.vue")), "ContactInfo");
const AddEdit = r => require.ensure([], () => r(require("@/views/addEdit.vue")), "AddEdit");
const AddEdits = r => require.ensure([], () => r(require("@/views/addEdits.vue")), "AddEdits");
const List = r => require.ensure([], () => r(require("@/views/list.vue")), "List");
const LostInfo = r => require.ensure([], () => r(require("@/views/lostInfo.vue")), "LostInfo");
const Detail = r => require.ensure([], () => r(require("@/views/detail.vue")), "Detail");
const Loading = r => require.ensure([], () => r(require("@/views/loading.vue")), "Loading");


export default new Router({
  routes: [
    {
      path: "/",
      name: "Index",
      component: Login,
    },
    {
      path: "/scan",
      name: "Scan",
      component: Scan
    },
    {
      path: "/contactInfo",
      name: "Contact Info",
      component: ContactInfo
    },
    {
      path: "/addEdit",
      name: "Add Edit",
      component: AddEdit
    },
    {
      path: "/addEdits",
      name: "Add Edits",
      component: AddEdits
    },
    {
      path: "/list",
      name: "List",
      component: List
    },
    {
      path: "/lostInfo",
      name: "LostInfo",
      component: LostInfo
    },
    {
      path: "/detail",
      name: "Detail",
      component: Detail
    },
    {
      path: "/loading",
      name: "Loading",
      component: Loading
    },
  ]
});