import 'dart:math' as math;
import 'dart:ui' show ImageFilter;
import 'package:flutter/material.dart';
import '../core/theme.dart';

/// Frosted-glass card.
class Glass extends StatelessWidget {
  const Glass({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16),
    this.radius = 24,
  });
  final Widget child;
  final EdgeInsetsGeometry padding;
  final double radius;

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    return ClipRRect(
      borderRadius: BorderRadius.circular(radius),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 14, sigmaY: 14),
        child: Container(
          padding: padding,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(radius),
            color: Colors.white.withValues(alpha: dark ? .07 : .75),
            border: Border.all(
                color: dark ? Colors.white.withValues(alpha: .12) : Colors.black12),
          ),
          child: child,
        ),
      ),
    );
  }
}

/// Animated circular progress ring. [value] is 0..1.
class Ring extends StatelessWidget {
  const Ring({
    super.key,
    required this.value,
    required this.color,
    this.size = 56,
    this.stroke = 6,
    this.child,
  });
  final double value, size, stroke;
  final Color color;
  final Widget? child;

  @override
  Widget build(BuildContext context) => TweenAnimationBuilder<double>(
        tween: Tween(end: value.clamp(0.0, 1.0)),
        duration: const Duration(milliseconds: 900),
        curve: Curves.easeOutCubic,
        builder: (context, v, _) => SizedBox(
          width: size,
          height: size,
          child: CustomPaint(
            painter: _RingPainter(v, color, stroke),
            child: Center(child: child),
          ),
        ),
      );
}

class _RingPainter extends CustomPainter {
  _RingPainter(this.v, this.color, this.stroke);
  final double v, stroke;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final r = (Offset.zero & size).deflate(stroke / 2);
    final base = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..strokeCap = StrokeCap.round
      ..color = color.withValues(alpha: .18);
    canvas.drawArc(r, 0, math.pi * 2, false, base);
    if (v > 0) {
      final fg = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = stroke
        ..strokeCap = StrokeCap.round
        ..color = color;
      canvas.drawArc(r, -math.pi / 2, math.pi * 2 * v, false, fg);
    }
  }

  @override
  bool shouldRepaint(_RingPainter o) =>
      o.v != v || o.color != color || o.stroke != stroke;
}

/// Fades and slides its child up when first shown.
class Appear extends StatelessWidget {
  const Appear({super.key, required this.child, this.index = 0});
  final Widget child;
  final int index;

  @override
  Widget build(BuildContext context) => TweenAnimationBuilder<double>(
        tween: Tween(begin: 0.0, end: 1.0),
        duration: Duration(milliseconds: 400 + math.min(index, 8) * 90),
        curve: Curves.easeOutCubic,
        builder: (context, v, ch) => Opacity(
          opacity: v,
          child: Transform.translate(offset: Offset(0, 26 * (1 - v)), child: ch),
        ),
        child: child,
      );
}

/// Circle avatar with a gradient picked from the student's name.
class GradAvatar extends StatelessWidget {
  const GradAvatar(this.name, {super.key, this.size = 46});
  final String name;
  final double size;

  static const _pairs = [
    [AppTheme.violet, AppTheme.blue],
    [Color(0xFFFF7EB3), Color(0xFFFF5C7A)],
    [Color(0xFF43E97B), Color(0xFF38C9D7)],
    [Color(0xFFFFB84D), Color(0xFFFF7A59)],
    [Color(0xFF4C8DFF), Color(0xFF3DDC97)],
  ];

  @override
  Widget build(BuildContext context) {
    final c = _pairs[name.isEmpty ? 0 : name.codeUnitAt(0) % _pairs.length];
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: LinearGradient(
          colors: c,
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Text(
        name.isEmpty ? '?' : name[0].toUpperCase(),
        style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.w800,
            fontSize: size * .4),
      ),
    );
  }
}