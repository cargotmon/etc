import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

// ---------------------------------------------------------
// 1. TangleWrapper: 기존의 Box(Container)들을 감싸는 용도
// ---------------------------------------------------------
class TangleWrapper extends StatefulWidget {
  final Widget child;
  final VoidCallback? onTap;

  const TangleWrapper({super.key, required this.child, this.onTap});

  @override
  State<TangleWrapper> createState() => _TangleWrapperState();
}

class _TangleWrapperState extends State<TangleWrapper> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animX;
  late Animation<double> _animY;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: const Duration(milliseconds: 600));

    final curve = CurvedAnimation(parent: _controller, curve: Curves.easeInOut);

    _animX = TweenSequence<double>([
      TweenSequenceItem(tween: Tween(begin: 1.0, end: 1.25), weight: 30),
      TweenSequenceItem(tween: Tween(begin: 1.25, end: 0.75), weight: 10),
      TweenSequenceItem(tween: Tween(begin: 0.75, end: 1.15), weight: 10),
      TweenSequenceItem(tween: Tween(begin: 1.15, end: 0.95), weight: 15),
      TweenSequenceItem(tween: Tween(begin: 0.95, end: 1.05), weight: 10),
      TweenSequenceItem(tween: Tween(begin: 1.05, end: 1.0), weight: 25),
    ]).animate(curve);

    _animY = TweenSequence<double>([
      TweenSequenceItem(tween: Tween(begin: 1.0, end: 0.75), weight: 30),
      TweenSequenceItem(tween: Tween(begin: 0.75, end: 1.25), weight: 10),
      TweenSequenceItem(tween: Tween(begin: 1.25, end: 0.85), weight: 10),
      TweenSequenceItem(tween: Tween(begin: 0.85, end: 1.05), weight: 15),
      TweenSequenceItem(tween: Tween(begin: 1.05, end: 0.95), weight: 10),
      TweenSequenceItem(tween: Tween(begin: 0.95, end: 1.0), weight: 25),
    ]).animate(curve);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        HapticFeedback.mediumImpact();
        _controller.forward(from: 0.0);
        if (widget.onTap != null) widget.onTap!();
      },
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, child) => Transform.scale(
          scaleX: _animX.value,
          scaleY: _animY.value,
          child: child,
        ),
        child: widget.child,
      ),
    );
  }
}

// ---------------------------------------------------------
// 2. TangleIcon: 정보 페이지 등에서 아이콘 단독으로 쓸 용도
// ---------------------------------------------------------
class TangleIcon extends StatefulWidget {
  final IconData icon;
  final Color color;
  final double size;

  const TangleIcon({
    super.key,
    required this.icon,
    this.color = Colors.pinkAccent,
    this.size = 50.0,
  });

  @override
  State<TangleIcon> createState() => _TangleIconState();
}

class _TangleIconState extends State<TangleIcon> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animX;
  late Animation<double> _animY;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: const Duration(milliseconds: 600));

    _animX = TweenSequence<double>([
      TweenSequenceItem(tween: Tween(begin: 1.0, end: 1.25), weight: 30),
      TweenSequenceItem(tween: Tween(begin: 1.25, end: 0.75), weight: 10),
      TweenSequenceItem(tween: Tween(begin: 0.75, end: 1.15), weight: 10),
      TweenSequenceItem(tween: Tween(begin: 1.15, end: 0.95), weight: 15),
      TweenSequenceItem(tween: Tween(begin: 0.95, end: 1.05), weight: 10),
      TweenSequenceItem(tween: Tween(begin: 1.05, end: 1.0), weight: 25),
    ]).animate(_controller);

    _animY = TweenSequence<double>([
      TweenSequenceItem(tween: Tween(begin: 1.0, end: 0.75), weight: 30),
      TweenSequenceItem(tween: Tween(begin: 0.75, end: 1.25), weight: 10),
      TweenSequenceItem(tween: Tween(begin: 1.25, end: 0.85), weight: 10),
      TweenSequenceItem(tween: Tween(begin: 0.85, end: 1.05), weight: 15),
      TweenSequenceItem(tween: Tween(begin: 1.05, end: 0.95), weight: 10),
      TweenSequenceItem(tween: Tween(begin: 0.95, end: 1.0), weight: 25),
    ]).animate(_controller);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        HapticFeedback.mediumImpact();
        _controller.forward(from: 0.0);
      },
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, child) => Transform.scale(
          scaleX: _animX.value,
          scaleY: _animY.value,
          child: child,
        ),
        child: Container(
          width: 100,
          height: 100,
          decoration: BoxDecoration(
            color: widget.color.withOpacity(0.1),
            borderRadius: BorderRadius.circular(25),
            border: Border.all(color: widget.color.withOpacity(0.3), width: 2),
          ),
          child: Icon(widget.icon, size: widget.size, color: widget.color),
        ),
      ),
    );
  }
}
