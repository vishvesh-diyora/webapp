import 'package:flutter/material.dart';

/// Soft mesh backdrop for dashboard shell tabs (not template previews).
class DashboardAmbientBackground extends StatelessWidget {
  const DashboardAmbientBackground({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFFF8FAFF), Color(0xFFF1F5F9), Color(0xFFEEF2FF)],
          stops: [0.0, 0.55, 1.0],
        ),
      ),
      child: Stack(
        fit: StackFit.expand,
        children: [
          const _GlowOrb(top: -80, right: -40, size: 220, color: Color(0xFF818CF8), opacity: 0.22),
          const _GlowOrb(bottom: 120, left: -60, size: 200, color: Color(0xFF38BDF8), opacity: 0.16),
          const _GlowOrb(top: 280, left: 40, size: 140, color: Color(0xFFC084FC), opacity: 0.12),
          child,
        ],
      ),
    );
  }
}

class _GlowOrb extends StatelessWidget {
  const _GlowOrb({
    required this.size,
    required this.color,
    required this.opacity,
    this.top,
    this.bottom,
    this.left,
    this.right,
  });

  final double size;
  final Color color;
  final double opacity;
  final double? top;
  final double? bottom;
  final double? left;
  final double? right;

  @override
  Widget build(BuildContext context) {
    return Positioned(
      top: top,
      bottom: bottom,
      left: left,
      right: right,
      child: IgnorePointer(
        child: Container(
          width: size,
          height: size,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: RadialGradient(
              colors: [
                color.withValues(alpha: opacity),
                color.withValues(alpha: 0),
              ],
            ),
          ),
        ),
      ),
    );
  }
}