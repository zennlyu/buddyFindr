import 'package:flutter/material.dart';

/// Drop-in replacement for the removed `m_loading` `BallCirclePulseLoading`
/// widget (the package had no null-safety support and was unused except here).
/// Renders three pulsing dots in the given [color], visually close to the
/// original "ball circle pulse" loader.
class BallCirclePulseLoading extends StatefulWidget {
  final BallStyle ballStyle;

  const BallCirclePulseLoading({Key? key, required this.ballStyle})
      : super(key: key);

  @override
  State<BallCirclePulseLoading> createState() => _BallCirclePulseLoadingState();
}

class _BallCirclePulseLoadingState extends State<BallCirclePulseLoading>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final size = widget.ballStyle.size;
    final color = widget.ballStyle.color;
    return Center(
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: List.generate(3, (i) {
          return AnimatedBuilder(
            animation: _controller,
            builder: (_, __) {
              // Stagger each dot by 1/3 of the cycle.
              final t = (_controller.value + i / 3) % 1.0;
              final scale = 0.5 + 0.5 * (0.5 - (t - 0.5).abs() * 2).abs();
              return Padding(
                padding: EdgeInsets.symmetric(horizontal: size * 0.25),
                child: Transform.scale(
                  scale: scale,
                  child: widget.ballStyle.ballType == BallType.solid
                      ? Container(
                          width: size,
                          height: size,
                          decoration: BoxDecoration(
                              color: color, shape: BoxShape.circle),
                        )
                      : Container(
                          width: size,
                          height: size,
                          decoration: BoxDecoration(
                            color: Colors.transparent,
                            shape: BoxShape.circle,
                            border: Border.all(color: color, width: 1.5),
                          ),
                        ),
                ),
              );
            },
          );
        }),
      ),
    );
  }
}

/// Mirror of the removed `m_loading` `BallStyle` API.
class BallStyle {
  final double size;
  final Color color;
  final BallType ballType;

  const BallStyle({
    required this.size,
    required this.color,
    this.ballType = BallType.solid,
  });
}

/// Mirror of the removed `m_loading` `BallType` enum.
enum BallType { solid, outline }
