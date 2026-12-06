<template>
  <div class="loading_page">
    <div class="follow_cat"></div>
    <div class="follow_your_heart">Follow your heart</div>
  </div>
</template>
<style lang="less" scoped>
 .loading_page {
   height: 100%;
   background: linear-gradient(270deg, #4d5dfa 0%, #ebecfa 100%);
   position: relative;
   .follow_cat {
     width: 280px;
     height: 27px;
     background: url(../assets/follow_cat.png);
     background-size: 100% 100%;
     position: absolute;
     left: 50%;
     top: 30%;
     transform: translate(-50%, -50%);
   }
   .follow_your_heart {
     font-style: normal;
     font-weight: 400;
     font-size: 16px;
     line-height: 24px;
     text-align: center;
     letter-spacing: 4px;
     color: #ffffff;
     position: absolute;
     width: 100%;
     left: 0;
     bottom: 20%;
   }
 }
</style>
