module.exports = {
  publicPath: './',
  productionSourceMap: false,

  devServer: {
    https: true
  },

  chainWebpack: config => {
    if (process.env.NODE_ENV === 'production') {
      config.output.filename('js/[name].js').end();
      config.output.chunkFilename('js/[name].js').end();
      // 修改生产配置
      config.plugin('extract-css').tap(args => [{
        filename: `css/[name].css`,
        chunkFilename: `css/[name].css`
      }])
    }
  },
  // devServer: {
  //   // the proxy setting: to solve CORS
  //   // port: 4000,//vue网页访问的端口
  //   // host: "127.0.0.1",//vue网页访问的地址
  //   https: false,
  //   hotOnly: false,
  //   /* 使用代理 */
  //   proxy: { // string | Object
  //     '/api': {
  //       /* 目标代理服务器地址 */
  //       target: 'http://127.0.0.1:8081',
  //       /* 允许跨域 */
  //       changeOrigin: true,
  //       pathRewrite: {
  //         '^/api': '' //规定请求地址以什么作为开头
  //       },
  //       headers: {
  //         'Referer': 'http://api.cn.followcat1.net'
  //       }
  //     },
  //   }
  // }
}
