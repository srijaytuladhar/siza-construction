import 'package:flutter/material.dart';

class GlassCard extends StatelessWidget {
  final Widget child;
  final double borderRadius;
  final double blurSigma;
  final Color? bordercolor;
  final Color? color;
  final EdgeInsetsGeometry padding;
  final double? width;
  final double? height;

  const GlassCard({
    super.key,
    required this.child,
    this.borderRadius = 16.0,
    this.blurSigma = 12.0,
    this.bordercolor,
    this.color,
    this.padding = const EdgeInsets.all(16.0),
    this.width,
    this.height,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    
    // Curated premium glassmorphic background colors that perform exceptionally
    final glassColor = color ?? (isDark 
        ? const Color(0xff1b2336).withOpacity(0.7) 
        : Colors.white.withOpacity(0.85));
    
    final finalBorderColor = bordercolor ?? (isDark 
        ? Colors.white.withOpacity(0.08) 
        : Colors.black.withOpacity(0.04));

    return Container(
      width: width,
      height: height,
      padding: padding,
      decoration: BoxDecoration(
        color: glassColor,
        borderRadius: BorderRadius.circular(borderRadius),
        border: Border.all(
          color: finalBorderColor,
          width: 1.2,
        ),
        boxShadow: [
          BoxShadow(
            color: isDark 
                ? Colors.black.withOpacity(0.2) 
                : Colors.black.withOpacity(0.03),
            blurRadius: 24,
            spreadRadius: -4,
            offset: const Offset(0, 8),
          )
        ],
      ),
      child: child,
    );
  }
}
