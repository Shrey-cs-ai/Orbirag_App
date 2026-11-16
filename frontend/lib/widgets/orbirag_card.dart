import 'package:flutter/material.dart';
import '../utils/app_colors.dart';
import '../utils/app_constants.dart';

/// Generic Orbirag Card Component
///
/// Features:
/// - Warm Ivory card background (or custom color/gradient)
/// - Modern 16px rounded corners (8-point grid compatible)
/// - Ambient plum-tinted soft shadow
/// - Subtle warm border
/// - Optional interactive touch feedback (InkWell)
class OrbiragCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry? padding;
  final EdgeInsetsGeometry? margin;
  final Color? backgroundColor;
  final Gradient? gradient;
  final BorderRadius? borderRadius;
  final Color? borderColor;
  final bool showBorder;
  final bool showShadow;
  final VoidCallback? onTap;
  final double? width;
  final double? height;

  const OrbiragCard({
    super.key,
    required this.child,
    this.padding,
    this.margin,
    this.backgroundColor,
    this.gradient,
    this.borderRadius,
    this.borderColor,
    this.showBorder = true,
    this.showShadow = true,
    this.onTap,
    this.width,
    this.height,
  });

  /// Factory constructor for a flat, border-only card without shadows
  factory OrbiragCard.flat({
    Key? key,
    required Widget child,
    EdgeInsetsGeometry? padding,
    EdgeInsetsGeometry? margin,
    Color? backgroundColor,
    Color? borderColor,
    BorderRadius? borderRadius,
    VoidCallback? onTap,
    double? width,
    double? height,
  }) {
    return OrbiragCard(
      key: key,
      padding: padding,
      margin: margin,
      backgroundColor: backgroundColor,
      borderColor: borderColor,
      borderRadius: borderRadius,
      showShadow: false,
      showBorder: true,
      onTap: onTap,
      width: width,
      height: height,
      child: child,
    );
  }

  /// Factory constructor for hero / prominent plum cards
  factory OrbiragCard.primary({
    Key? key,
    required Widget child,
    EdgeInsetsGeometry? padding,
    EdgeInsetsGeometry? margin,
    VoidCallback? onTap,
    double? width,
    double? height,
  }) {
    return OrbiragCard(
      key: key,
      padding: padding,
      margin: margin,
      backgroundColor: AppColors.primary,
      gradient: AppColors.primaryGradient,
      showBorder: false,
      showShadow: true,
      onTap: onTap,
      width: width,
      height: height,
      child: child,
    );
  }

  /// Factory constructor for sage green accent cards
  factory OrbiragCard.accent({
    Key? key,
    required Widget child,
    EdgeInsetsGeometry? padding,
    EdgeInsetsGeometry? margin,
    VoidCallback? onTap,
    double? width,
    double? height,
  }) {
    return OrbiragCard(
      key: key,
      padding: padding,
      margin: margin,
      backgroundColor: AppColors.sageLight,
      borderColor: AppColors.accent,
      showBorder: true,
      showShadow: false,
      onTap: onTap,
      width: width,
      height: height,
      child: child,
    );
  }

  @override
  Widget build(BuildContext context) {
    final effectiveRadius = borderRadius ?? BorderRadius.circular(AppRadius.lg);
    final effectiveBgColor = gradient == null ? (backgroundColor ?? AppColors.cardBg) : null;
    final effectiveBorderColor = borderColor ?? AppColors.border;

    Widget cardContent = Container(
      width: width,
      height: height,
      padding: padding ?? const EdgeInsets.all(AppSpacing.lg),
      child: child,
    );

    if (onTap != null) {
      cardContent = Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: effectiveRadius,
          onTap: onTap,
          splashColor: AppColors.primary.withValues(alpha: 0.08),
          highlightColor: AppColors.primary.withValues(alpha: 0.04),
          child: cardContent,
        ),
      );
    }

    return Container(
      margin: margin,
      decoration: BoxDecoration(
        color: effectiveBgColor,
        gradient: gradient,
        borderRadius: effectiveRadius,
        border: showBorder
            ? Border.all(color: effectiveBorderColor, width: 1)
            : null,
        boxShadow: showShadow ? AppShadows.card : null,
      ),
      child: ClipRRect(
        borderRadius: effectiveRadius,
        child: cardContent,
      ),
    );
  }
}
