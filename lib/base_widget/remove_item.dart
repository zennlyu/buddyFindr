import 'package:flutter/material.dart';
import 'package:flutter_slidable/flutter_slidable.dart';

class RemoveItem extends StatefulWidget {
  final Widget child;
  final Function? remove;
  final int index;
  const RemoveItem(this.child, this.index, {super.key, this.remove});

  @override
  State<RemoveItem> createState() => _RemoveItemState();
}

class _RemoveItemState extends State<RemoveItem> {
  @override
  Widget build(BuildContext context) {
    return Slidable(
      key: ValueKey("${widget.index}"),
      direction: Axis.horizontal,
      endActionPane: ActionPane(
        motion: const DrawerMotion(),
        children: [
          SlidableAction(
            icon: Icons.delete_outline,
            backgroundColor: Colors.red,
            onPressed: (_) {
              widget.remove?.call(widget.index);
            },
            autoClose: true,
          ),
        ],
      ),
      child: widget.child,
    );
  }
}
