import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:sonic/core/theme/sonic_ui_system.dart';

class SonicGlassPanel extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;
  final double? width;
  final double? height;
  final double borderRadius;

  const SonicGlassPanel({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(20),
    this.width,
    this.height,
    this.borderRadius = 24.0,
  });

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(SonicUI.radius),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
        child: Container(
          width: width,
          height: height,
          padding: padding,
          decoration: SonicUI.glass,
          child: child,
        ),
      ),
    );
  }
}
