/// 时间选择器 所显示样式
/// 16 种时间样式
///
enum DateMode {
  /// 【yyyy-MM-dd HH:mm:ss】YearMonthDay时分秒
  YMDHMS,

  /// 【yyyy-MM-dd HH:mm】YearMonthDay时分
  YMDHM,

  /// 【yyyy-MM-dd HH】YearMonthDay时
  YMDH,

  /// 【yyyy-MM-dd】YearMonthDay
  YMD,

  /// 【yyyy-MM】YearMonth
  YM,

  /// 【yyyy】Year
  Y,

  /// 【MM-dd HH:mm:ss】MonthDay时分秒
  MDHMS,

  /// 【MM-dd HH:mm】MonthDay时分
  MDHM,

  /// 【MM-dd HH:mm】MonthDay时
  MDH,

  /// 【MM-dd】MonthDay
  MD,

  /// 【HH:mm:ss】时分秒
  HMS,

  /// 【HH:mm】时分
  HM,

  /// 【mm:ss】分秒
  MS,

  /// 【ss】秒
  S,

  /// 【MM】Month
  M,

  /// 【HH】时
  H,
}

