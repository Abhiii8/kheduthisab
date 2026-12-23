import 'dart:ui';
import 'package:flutter/material.dart';
import '../utils/app_theme.dart';

class PremiumCard extends StatelessWidget {
  final Widget child;
  final Color? color;
  final EdgeInsets? padding;
  final EdgeInsets? margin;
  final bool withShadow;
  final VoidCallback? onTap;
  final Gradient? gradient;
  final bool isGlass;

  const PremiumCard({
    super.key,
    required this.child,
    this.color,
    this.padding,
    this.margin,
    this.withShadow = true,
    this.onTap,
    this.gradient,
    this.isGlass = false,
  });

  @override
  Widget build(BuildContext context) {
    final BoxDecoration decoration = gradient != null
        ? BoxDecoration(
            gradient: gradient,
            borderRadius: BorderRadius.circular(24),
            boxShadow: withShadow
                ? [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.05),
                      blurRadius: 20,
                      offset: const Offset(0, 10),
                    ),
                  ]
                : null,
          )
        : AppTheme.getCardDecoration(color: color, withShadow: withShadow).copyWith(
            borderRadius: BorderRadius.circular(24),
          );

    if (onTap != null) {
      return Container(
        margin: margin ?? const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(24),
            child: Container(
      padding: padding ?? const EdgeInsets.all(16),
              decoration: decoration.copyWith(color: isGlass ? color?.withAlpha(180) ?? Colors.white.withAlpha(180) : null),
              child: isGlass 
                  ? ClipRRect(
                      borderRadius: BorderRadius.circular(24),
                      child: BackdropFilter(
                        filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
                        child: child,
                      ),
                    )
                  : child,
            ),
          ),
        ),
      );
    }

    return Container(
      padding: padding ?? const EdgeInsets.all(16),
      margin: margin ?? const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: decoration.copyWith(color: isGlass ? color?.withAlpha(180) ?? Colors.white.withAlpha(180) : null),
      child: isGlass 
          ? ClipRRect(
              borderRadius: BorderRadius.circular(24),
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
                child: child,
              ),
            )
          : child,
    );
  }
}
