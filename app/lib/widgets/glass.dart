import 'dart:ui';

import 'package:flutter/material.dart';

import '../models.dart';

/// Colours shared with the design prototype.
class CF {
  static const tint = Color(0xFF0C7C72);
  static const ink = Color(0xFF0B0F14);
  static const muted = Color(0xFF545862);
  static const background = Color(0xFFEEF1F5);
  static const red = Color(0xFFD92D20);
}

/// Soft coloured shapes behind the glass, like the prototype.
class GlassBackground extends StatelessWidget {
  const GlassBackground({super.key, required this.child, this.warning = false});
  final Widget child;
  final bool warning; // red tint for emergencies

  @override
  Widget build(BuildContext context) {
    final colours = warning
        ? const [Color(0xFFFF8A80), Color(0xFFFFC2A8), Color(0xFFFFB3C7)]
        : const [Color(0xFF7FD6C8), Color(0xFF9CC8FF), Color(0xFFD3C2FF)];
    Widget blob(Color c, double size) => Container(
          width: size,
          height: size,
          decoration: BoxDecoration(shape: BoxShape.circle, color: c.withValues(alpha: 0.55)),
        );
    return Stack(children: [
      const Positioned.fill(child: ColoredBox(color: CF.background)),
      Positioned(left: -110, top: -80, child: blob(colours[0], 320)),
      Positioned(right: -120, top: 260, child: blob(colours[1], 300)),
      Positioned(left: -60, bottom: -90, child: blob(colours[2], 280)),
      Positioned.fill(
        child: BackdropFilter(filter: ImageFilter.blur(sigmaX: 60, sigmaY: 60), child: const SizedBox()),
      ),
      Positioned.fill(child: child),
    ]);
  }
}

/// Frosted glass card.
class GlassCard extends StatelessWidget {
  const GlassCard({super.key, required this.child, this.padding = const EdgeInsets.all(18), this.radius = 24, this.tint});
  final Widget child;
  final EdgeInsets padding;
  final double radius;
  final Color? tint;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(radius),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 24, sigmaY: 24),
        child: Container(
          padding: padding,
          decoration: BoxDecoration(
            color: tint ?? Colors.white.withValues(alpha: 0.6),
            borderRadius: BorderRadius.circular(radius),
            border: Border.all(color: Colors.white.withValues(alpha: 0.75)),
          ),
          child: child,
        ),
      ),
    );
  }
}

/// Pill-shaped main button.
class PillButton extends StatelessWidget {
  const PillButton({super.key, required this.label, required this.onPressed, this.colour = CF.tint, this.icon, this.loading = false});
  final String label;
  final VoidCallback? onPressed;
  final Color colour;
  final IconData? icon;
  final bool loading;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 54,
      width: double.infinity,
      child: FilledButton(
        style: FilledButton.styleFrom(
          backgroundColor: colour,
          shape: const StadiumBorder(),
          textStyle: const TextStyle(fontSize: 17, fontWeight: FontWeight.w600),
        ),
        onPressed: loading ? null : onPressed,
        child: loading
            ? const SizedBox(width: 22, height: 22, child: CircularProgressIndicator(strokeWidth: 2.5, color: Colors.white))
            : Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                if (icon != null) ...[Icon(icon, size: 20), const SizedBox(width: 8)],
                Text(label),
              ]),
      ),
    );
  }
}

class PriorityChip extends StatelessWidget {
  const PriorityChip(this.priority, {super.key});
  final Priority priority;

  @override
  Widget build(BuildContext context) {
    final (bg, fg) = switch (priority) {
      Priority.emergency => (CF.red, Colors.white),
      Priority.urgent => (const Color(0x33FF9500), const Color(0xFF8A4B00)),
      Priority.routine => (const Color(0x1F007AFF), const Color(0xFF0A4FB0)),
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(999)),
      child: Text(priority.label, style: TextStyle(color: fg, fontSize: 12, fontWeight: FontWeight.w600)),
    );
  }
}

/// Large iOS-style title.
class LargeTitle extends StatelessWidget {
  const LargeTitle(this.text, {super.key});
  final String text;
  @override
  Widget build(BuildContext context) => Text(text,
      style: const TextStyle(fontSize: 34, fontWeight: FontWeight.w700, letterSpacing: -0.6, height: 1.12, color: CF.ink));
}
