import 'package:followcat/common/f_color.dart';
import 'package:followcat/util/f_util.dart';
import 'package:flutter/material.dart';
import 'package:flutter_chat_bubble/bubble_type.dart';
import 'package:flutter_chat_bubble/chat_bubble.dart';
import 'package:flutter_chat_bubble/clippers/chat_bubble_clipper_1.dart';
import 'package:flutter_chat_bubble/clippers/chat_bubble_clipper_3.dart';
import 'package:flutter_chat_bubble/clippers/chat_bubble_clipper_4.dart';
import 'package:flutter_chat_bubble/clippers/chat_bubble_clipper_5.dart';
import 'package:flutter_chat_bubble/clippers/chat_bubble_clipper_6.dart';
import 'package:flutter_chat_bubble/clippers/chat_bubble_clipper_9.dart';

import 'package:flutter_screenutil/flutter_screenutil.dart';

import 'FChatBubbleClipper.dart';

class Bubble extends StatefulWidget {
  final String text;
  final Color backGroundColor;
  final FBubbleType fBubbleType;
  final ValueChanged<String> onChanged;
  Bubble(this.text,
      {this.backGroundColor,
      this.fBubbleType = FBubbleType.top,
      this.onChanged});
  @override
  _BubbleState createState() => _BubbleState();
}

class _BubbleState extends State<Bubble> {
  @override
  void initState() {
    // TODO: implement initState
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    if (FUtil.isEmptyString(widget.text))
      return Container(
        height: 0,
      );

    switch (widget.fBubbleType) {
      case FBubbleType.left:
        return ChatBubble(
          alignment: Alignment.bottomLeft,
          backGroundColor: widget.backGroundColor ?? FColor.textClick,
          clipper:
              ChatBubbleClipper4(type: BubbleType.receiverBubble, radius: 3),
          child: Text(widget.text ?? '', style: FStyle.getHTS(16.sp,color: Colors.black)),
        );
      case FBubbleType.right:
        return ChatBubble(
          alignment: Alignment.bottomRight,
          backGroundColor: widget.backGroundColor ?? FColor.textClick,
          clipper: ChatBubbleClipper4(type: BubbleType.sendBubble, radius: 3),
          child: Text(widget.text ?? '', style: FStyle.getWTS(16.sp)),
        );
        break;
      case FBubbleType.bottom:
        return ChatBubble(
          alignment: Alignment.topLeft,
          backGroundColor: widget.backGroundColor ?? FColor.textClick,
          clipper: ChatBubbleClipper9(type: BubbleType.sendBubble, radius: 3),
          child: Text(widget.text ?? '', style: FStyle.getWTS(16.sp)),
        );
        break;
      default:
        return ChatBubble(
          alignment: Alignment.center,
          backGroundColor: widget.backGroundColor ?? FColor.textClick,
          clipper: ChatBubbleClipper9(type: BubbleType.receiverBubble),
          child: Container(
            height: 20,
            width: 50,
            alignment: Alignment.center,
            child: TextFormField(
              key: Key('${widget.text} chat'),
              textAlign: TextAlign.center,
              initialValue: widget.text ?? '',
              style: TextStyle(color: Colors.white),
              onChanged: widget.onChanged,
              decoration: InputDecoration(
                  border: UnderlineInputBorder(
                      borderSide: BorderSide(color: Colors.white)),
                  focusedBorder: UnderlineInputBorder(
                      borderSide: BorderSide(color: Colors.white)),
                  enabledBorder: UnderlineInputBorder(
                      borderSide: BorderSide(color: Colors.white))),
            ),
          ),
        );
    }
  }
}

enum FBubbleType { top, left, right, bottom }
