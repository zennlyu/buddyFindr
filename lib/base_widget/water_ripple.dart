import 'dart:async';
import 'package:flutter/material.dart';


class WaterRipple extends StatefulWidget {
  final Color color;
  final Duration duration;
  final Curve curve;
  final double? radius;
  final int count;
  final double? childWidth; //中心头像的宽
  final double? opacity; //透明度，设置值时固定。为null时透明度渐变
  final String? uid;
  final bool isLoop; //是否循环播放动画

  const WaterRipple(
      {Key? key,
      this.color = Colors.white,
      this.count = 4, this.radius,
      this.childWidth = 0,
      this.opacity,
      this.isLoop = true,
      this.uid,
      this.duration = const Duration(milliseconds: 1200),
      this.curve = Curves.linear})
      : super(key: key);

  @override
  _WaterRippleState createState() => _WaterRippleState();
}

class _WaterRippleState extends State<WaterRipple>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation _animation;
  late StreamSubscription eventSubscription;
  bool isPlay = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: widget.duration);
    _animation = CurveTween(curve: widget.curve).animate(_controller);
    if (widget.isLoop && widget.uid == null) {
      _controller.repeat();
    } else {
      _controller.addStatusListener((status) {
        if (status == AnimationStatus.completed) {
          _controller.reset();
          if (isPlay) {
            _controller.forward();
            isPlay = false;
          }
        }
      });
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    eventSubscription.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        return CustomPaint(
          painter: WaterRipplePainter(
            _animation.value,
            count: widget.count,
            color: widget.color,
            radius: _controller.isAnimating ? widget.radius : 0,
            childWidth: widget.childWidth,
            opacity: widget.opacity,
          ),
        );
      },
    );
  }
}

class WaterRipplePainter extends CustomPainter {
  final double progress;
  final int count;
  final Color color;
  final double? radius;
  final double? childWidth;
  final double? opacity;
  final Paint _paint = Paint()..style = PaintingStyle.fill;

  WaterRipplePainter(
    this.progress, {
    this.count = 3,
    this.color = const Color(0xFF0080ff), this.radius, this.childWidth,
    this.opacity,
  });

  @override
  void paint(Canvas canvas, Size size) {
    var radius = (this.radius ?? 0) - (childWidth ?? 0) / 2;
    for (int i = count; i >= 0; i--) {
      //透明度，设置值时固定。为null时透明度渐变
      final double _opacity = opacity ?? (1.0 - ((i + progress) / (count + 1)));
      _paint.color = color.withValues(alpha: _opacity);
      double _radius = radius * ((i + progress) / (count + 1)) + (childWidth ?? 0) / 2;
      canvas.drawCircle(
          Offset(size.width / 2, size.height / 2), _radius, _paint);
    }
  }

  @override
  bool shouldRepaint(covariant WaterRipplePainter old) {
    return progress != old.progress || color != old.color || count != old.count;
  }
}
