import 'package:flutter/material.dart';
import 'package:webapp/features/templates/preview/layout_theme.dart';

/// Opaque catalog push routes — avoids list bleed-through during nested [Navigator] transitions.
Route<void> catalogOpaquePageRoute({
  required RouteSettings settings,
  required LayoutTheme theme,
  required Widget child,
  bool animate = true,
}) {
  final duration = animate ? const Duration(milliseconds: 220) : Duration.zero;
  return PageRouteBuilder<void>(
    settings: settings,
    opaque: true,
    barrierColor: theme.background,
    transitionDuration: duration,
    reverseTransitionDuration: duration,
    pageBuilder: (_, _, _) => ColoredBox(
      color: theme.background,
      child: child,
    ),
    transitionsBuilder: (_, animation, _, child) {
      if (!animate) return child;
      final curved = CurvedAnimation(parent: animation, curve: Curves.easeOutCubic, reverseCurve: Curves.easeInCubic);
      return FadeTransition(
        opacity: curved,
        child: SlideTransition(
          position: Tween<Offset>(begin: const Offset(0.04, 0), end: Offset.zero).animate(curved),
          child: child,
        ),
      );
    },
  );
}