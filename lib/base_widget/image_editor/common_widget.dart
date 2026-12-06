import 'package:extended_image/extended_image.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

// FlatButton is deprecated in Flutter 3. Replaced with TextButton.icon
class FlatButtonWithIcon extends TextButton {
  FlatButtonWithIcon({
    Key? key,
    required VoidCallback onPressed,
    ValueChanged<bool>? onHighlightChanged,
    ButtonTextTheme? textTheme,
    Color? textColor,
    Color? disabledTextColor,
    Color? color,
    Color? disabledColor,
    Color? focusColor,
    Color? hoverColor,
    Color? highlightColor,
    Color? splashColor,
    Brightness? colorBrightness,
    EdgeInsetsGeometry? padding,
    ShapeBorder? shape,
    Clip clipBehavior = Clip.none,
    FocusNode? focusNode,
    MaterialTapTargetSize? materialTapTargetSize,
    required Widget icon,
    required Widget label,
  }) : super(
          key: key,
          onPressed: onPressed,
          style: TextButton.styleFrom(
            foregroundColor: textColor,
            disabledForegroundColor: disabledTextColor,
            backgroundColor: color,
            padding: padding,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              icon,
              const SizedBox(height: 5.0),
              label,
            ],
          ),
        );
}

// FlatButton is deprecated. This class wraps TextButton to maintain the old API.
class AspectRatioItem {
  AspectRatioItem({
    this.text,
    this.value,
  });

  final String? text;
  final dynamic value;
}

/// Helper widget rendering an aspect-ratio preview tile used by the cropping
/// demo dialog. (Originally part of extended_image's example common_widget.dart.)
class AspectRatioWidget extends StatelessWidget {
  const AspectRatioWidget({
    Key? key,
    this.aspectRatio,
    this.aspectRatioS,
    this.isSelected = false,
  }) : super(key: key);

  final dynamic aspectRatio;
  final String? aspectRatioS;
  final bool isSelected;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      size: const Size(100, 100),
      painter: _AspectRatioPainter(
        aspectRatio: aspectRatio,
        text: aspectRatioS ?? '',
        selected: isSelected,
      ),
    );
  }
}

class _AspectRatioPainter extends CustomPainter {
  _AspectRatioPainter({
    required this.aspectRatio,
    required this.text,
    required this.selected,
  });

  final dynamic aspectRatio;
  final String text;
  final bool selected;

  @override
  void paint(Canvas canvas, Size size) {
    final Paint paint = Paint()
      ..color = selected ? Colors.blue : Colors.white
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.0;
    canvas.drawRect(Offset.zero & size, paint);

    final double aspect =
        aspectRatio is double ? aspectRatio : 1.0;
    double w = size.width - 20;
    double h = w / aspect;
    if (h > size.height - 20) {
      h = size.height - 20;
      w = h * aspect;
    }
    final Paint fill = Paint()
      ..color = (selected ? Colors.blue : Colors.grey).withValues(alpha: 0.4)
      ..style = PaintingStyle.fill;
    final Rect rect = Rect.fromCenter(
      center: size.center(Offset.zero),
      width: w,
      height: h,
    );
    canvas.drawRect(rect, fill);

    final TextPainter tp = TextPainter(
      text: TextSpan(
        text: text,
        style: TextStyle(
          color: selected ? Colors.blue : Colors.black,
          fontSize: 12.0,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    tp.paint(
      canvas,
      Offset(
        (size.width - tp.width) / 2,
        size.height - tp.height - 4.0,
      ),
    );
  }

  @override
  bool shouldRepaint(covariant _AspectRatioPainter oldDelegate) =>
      oldDelegate.aspectRatio != aspectRatio ||
      oldDelegate.text != text ||
      oldDelegate.selected != selected;
}
