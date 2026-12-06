import 'package:flutter/material.dart';
import 'package:pull_to_refresh/pull_to_refresh.dart';
import 'package:followcat/common/language.dart';

class FSmartRefresher extends StatefulWidget {
  final Widget? child;
  final Function? onLoading;
  final Function? onRefresh;
  final RefreshController? controller;
  final bool? enablePullDown;
  final bool? enablePullUp;
  const FSmartRefresher(
      {this.child,
      this.controller,
      this.onLoading,
      this.onRefresh,
      this.enablePullDown,
      this.enablePullUp,
      super.key});

  @override
  State<FSmartRefresher> createState() => _FSmartRefresherState();
}

class _FSmartRefresherState extends State<FSmartRefresher> {
  @override
  Widget build(BuildContext context) {
    return SmartRefresher(
      enablePullUp: widget.enablePullUp ?? true,
      enablePullDown: widget.enablePullDown ?? true,
      footer: CustomFooter(
        builder: (BuildContext context, LoadStatus? mode) {
          Widget body;
          if (mode == LoadStatus.idle) {
            body = Text('Pull up to load more'.tr);
          } else if (mode == LoadStatus.loading) {
            body = const Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  SizedBox(
                      width: 25,
                      height: 25,
                      child: CircularProgressIndicator(strokeWidth: 3)),
                  SizedBox(width: 5),
                  Text('正在加载...')
                ]);
          } else if (mode == LoadStatus.canLoading) {
            body = Container();
          } else {
            body = Text('No more data'.tr);
          }
          return SizedBox(
            height: 50.0,
            child: Center(child: body),
          );
        },
      ),
      header: CustomHeader(
        builder: (BuildContext context, mode) {
          Widget body;
          if (mode == RefreshStatus.idle) {
            body = Text('Pull down to refresh'.tr);
          } else if (mode == RefreshStatus.refreshing) {
            body = Text('Refreshing...'.tr);
          } else if (mode == RefreshStatus.completed) {
            body = Text('Refresh succeeded'.tr);
          } else {
            body = Text('Refreshing...'.tr);
          }
          return Container(
              height: 50.0,
              alignment: Alignment.center,
              child:
                  Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                const SizedBox(
                    width: 25,
                    height: 25,
                    child: CircularProgressIndicator(strokeWidth: 3)),
                const SizedBox(width: 5),
                body
              ]));
        },
      ),
      onLoading: () => widget.onLoading?.call(),
      onRefresh: () => widget.onRefresh?.call(),
      controller: widget.controller!,
      child: widget.child,
    );
  }
}
