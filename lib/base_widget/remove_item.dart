import 'package:followcat/common/f_color.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_slidable/flutter_slidable.dart';

class RemoveItem extends StatefulWidget {
  final Widget child;
  final Function remove;
  final int index;
  RemoveItem(this.child, this.index, {this.remove});

  @override
  _RemoveItemState createState() => _RemoveItemState();
}

class _RemoveItemState extends State<RemoveItem> {
  @override
  Widget build(BuildContext context) {
    return Slidable(
      key: ValueKey("${widget.index}"),
      //左滑删除
      //dismissal: buildSlidableDismissal(),
      //滑动方向
      direction: Axis.horizontal,
      //配置的是左侧
      actions: [],
      //配置的是右侧
      secondaryActions: [
        IconSlideAction(
          icon: Icons.delete_outline,
          color: Colors.red,
          onTap: () {
            widget.remove?.call(widget.index);
          },
          closeOnTap: true,
        ),
      ],
      //滑动的交互效果
      // SlidableDrawerActionPane 从左逐渐压缩进来 折叠
      // SlidableScrollActionPane 相当于是从屏幕左侧滑动进来
      // SlidableBehindActionPane 直接显示在背面
      // SlidableStrechActionPane 从左侧压缩滑动进来
      actionPane: SlidableDrawerActionPane(),
      //列表显示的子Item
      child: widget.child,
    );
  }
}
