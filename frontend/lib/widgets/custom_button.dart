import 'package:flutter/material.dart';
import '../utils/app_colors.dart';
import '../utils/app_constants.dart';

enum CustomButtonType {
  primary,
  secondary,
  accent,
  outlined,
  ghost,
}

/// Refined Core Button Component adhering to the Orbirag Design System.
///
/// Features:
/// - 8-point grid compatible dimensions (50px standard touch target)
/// - Modern 12px rounded corners
/// - Built-in accessible color variants (Primary Deep Plum, Secondary Light Plum, Sage Accent, Outlined)
/// - Integrated loading spinner and icon support
class CustomButton extends StatelessWidget {
  final String label;
  final VoidCallback? onPressed;
  final bool isLoading;
  final Color? backgroundColor;
  final Color? textColor;
  final Color? borderColor;
  final CustomButtonType type;
  final IconData? icon;
  final double? width;
  final double height;
  final double borderRadius;

  const CustomButton({
    super.key,
    required this.label,
    this.onPressed,
    this.isLoading = false,
    this.backgroundColor,
    this.textColor,
    this.borderColor,
    this.type = CustomButtonType.primary,
    this.icon,
    this.width = double.infinity,
    this.height = 50.0,
    this.borderRadius = AppRadius.md,
  });

  /// Factory constructor for Secondary (Light Plum) Button
  factory CustomButton.secondary({
    Key? key,
    required String label,
    VoidCallback? onPressed,
    bool isLoading = false,
    IconData? icon,
    double? width = double.infinity,
  }) {
    return CustomButton(
      key: key,
      label: label,
      onPressed: onPressed,
      isLoading: isLoading,
      type: CustomButtonType.secondary,
      icon: icon,
      width: width,
    );
  }

  /// Factory constructor for Sage Green Accent Button
  factory CustomButton.accent({
    Key? key,
    required String label,
    VoidCallback? onPressed,
    bool isLoading = false,
    IconData? icon,
    double? width = double.infinity,
  }) {
    return CustomButton(
      key: key,
      label: label,
      onPressed: onPressed,
      isLoading: isLoading,
      type: CustomButtonType.accent,
      icon: icon,
      width: width,
    );
  }

  /// Factory constructor for Outlined Button
  factory CustomButton.outlined({
    Key? key,
    required String label,
    VoidCallback? onPressed,
    bool isLoading = false,
    IconData? icon,
    Color? borderColor,
    Color? textColor,
    double? width = double.infinity,
  }) {
    return CustomButton(
      key: key,
      label: label,
      onPressed: onPressed,
      isLoading: isLoading,
      type: CustomButtonType.outlined,
      borderColor: borderColor,
      textColor: textColor,
      icon: icon,
      width: width,
    );
  }

  @override
  Widget build(BuildContext context) {
    Color effectiveBg;
    Color effectiveFg;
    BorderSide? effectiveBorder;

    switch (type) {
      case CustomButtonType.secondary:
        effectiveBg = backgroundColor ?? AppColors.secondary;
        effectiveFg = textColor ?? Colors.white;
        break;
      case CustomButtonType.accent:
        effectiveBg = backgroundColor ?? AppColors.accent;
        effectiveFg = textColor ?? Colors.white;
        break;
      case CustomButtonType.outlined:
        effectiveBg = backgroundColor ?? Colors.transparent;
        effectiveFg = textColor ?? AppColors.primary;
        effectiveBorder = BorderSide(
          color: borderColor ?? AppColors.primary,
          width: 1.4,
        );
        break;
      case CustomButtonType.ghost:
        effectiveBg = Colors.transparent;
        effectiveFg = textColor ?? AppColors.primary;
        break;
      case CustomButtonType.primary:
        effectiveBg = backgroundColor ?? AppColors.primary;
        effectiveFg = textColor ?? Colors.white;
        break;
    }

    final buttonStyle = ElevatedButton.styleFrom(
      backgroundColor: effectiveBg,
      foregroundColor: effectiveFg,
      elevation: 0,
      shadowColor: Colors.transparent,
      disabledBackgroundColor: effectiveBg.withValues(alpha: 0.5),
      disabledForegroundColor: effectiveFg.withValues(alpha: 0.5),
      side: effectiveBorder,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(borderRadius),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 20),
    );

    Widget childContent;
    if (isLoading) {
      childContent = SizedBox(
        width: 20,
        height: 20,
        child: CircularProgressIndicator(
          strokeWidth: 2.2,
          valueColor: AlwaysStoppedAnimation<Color>(effectiveFg),
        ),
      );
    } else if (icon != null) {
      childContent = Row(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, size: 18, color: effectiveFg),
          const SizedBox(width: AppSpacing.sm),
          Text(
            label,
            style: AppTextStyles.button.copyWith(color: effectiveFg),
          ),
        ],
      );
    } else {
      childContent = Text(
        label,
        textAlign: TextAlign.center,
        style: AppTextStyles.button.copyWith(color: effectiveFg),
      );
    }

    return SizedBox(
      width: width,
      height: height,
      child: ElevatedButton(
        onPressed: isLoading ? null : onPressed,
        style: buttonStyle,
        child: childContent,
      ),
    );
  }
}
