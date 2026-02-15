import 'package:flutter/material.dart';

class BlinkingIndicator extends StatefulWidget {
  const BlinkingIndicator({super.key, this.size, this.duration, this.decoration});
  final double? size;
  final Duration? duration;
  final BoxDecoration? decoration;

  @override
  State<BlinkingIndicator> createState() => _BlinkingIndicatorState();
}

class _BlinkingIndicatorState extends State<BlinkingIndicator> with SingleTickerProviderStateMixin {
  static const _duration = Duration(milliseconds: 300);
  static const _size = 12.0;

  late AnimationController _controller;
  late Animation<double> _opacityAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(duration: widget.duration ?? _duration, vsync: this)
      ..repeat(reverse: true);
    _opacityAnimation = Tween<double>(begin: 0.3, end: 1.0).animate(_controller);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: _opacityAnimation,
      child: Container(
        width: widget.size ?? _size,
        height: widget.size ?? _size,
        decoration: widget.decoration ?? BoxDecoration(color: Colors.red, shape: BoxShape.circle),
      ),
    );
  }
}
