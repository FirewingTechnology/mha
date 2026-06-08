import 'package:flutter/material.dart';
import '../config/theme_config.dart';

/// Primary Button (Filled) - For main actions
class PrimaryButton extends StatefulWidget {
  final String label;
  final VoidCallback onPressed;
  final bool isLoading;
  final bool isDisabled;
  final IconData? icon;
  final double? width;
  final double height;
  final double borderRadius;

  const PrimaryButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.isLoading = false,
    this.isDisabled = false,
    this.icon,
    this.width,
    this.height = 48,
    this.borderRadius = 12,
  });

  @override
  State<PrimaryButton> createState() => _PrimaryButtonState();
}

class _PrimaryButtonState extends State<PrimaryButton> {
  final bool _isPressed = false;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: widget.width,
      height: widget.height,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(widget.borderRadius),
        boxShadow: !widget.isDisabled
            ? [
                BoxShadow(
                  color: ThemeConfig.primaryColor.withValues(
                    alpha: _isPressed ? 0.3 : 0.15,
                  ),
                  blurRadius: _isPressed ? 8 : 12,
                  offset: const Offset(0, 4),
                ),
              ]
            : [],
      ),
      child: ElevatedButton(
        onPressed: widget.isDisabled || widget.isLoading ? null : widget.onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: ThemeConfig.primaryColor,
          disabledBackgroundColor: ThemeConfig.textDisabled,
          foregroundColor: Colors.white,
          disabledForegroundColor: Colors.white.withValues(alpha: 0.5),
          elevation: 0,
          padding: EdgeInsets.zero,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(widget.borderRadius),
          ),
        ),
        child: AnimatedScale(
          scale: _isPressed && !widget.isDisabled ? 0.98 : 1,
          duration: const Duration(milliseconds: 100),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (widget.isLoading)
                SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    valueColor:
                        AlwaysStoppedAnimation<Color>(Colors.white.withValues(alpha: 0.7)),
                  ),
                )
              else if (widget.icon != null)
                Icon(widget.icon, size: 20)
              else
                const SizedBox.shrink(),
              if (!widget.isLoading && widget.icon != null) const SizedBox(width: 8),
              Text(
                widget.label,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  letterSpacing: 0.5,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Secondary Button (Outline) - For secondary actions
class SecondaryButton extends StatelessWidget {
  final String label;
  final VoidCallback onPressed;
  final bool isDisabled;
  final IconData? icon;
  final double? width;
  final double height;
  final double borderRadius;
  final Color? borderColor;

  const SecondaryButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.isDisabled = false,
    this.icon,
    this.width,
    this.height = 48,
    this.borderRadius = 12,
    this.borderColor,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: width,
      height: height,
      child: OutlinedButton(
        onPressed: isDisabled ? null : onPressed,
        style: OutlinedButton.styleFrom(
          side: BorderSide(
            color: isDisabled ? ThemeConfig.textDisabled : (borderColor ?? ThemeConfig.primaryColor),
            width: 2,
          ),
          foregroundColor: isDisabled ? ThemeConfig.textDisabled : ThemeConfig.primaryColor,
          disabledForegroundColor: ThemeConfig.textDisabled,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(borderRadius),
          ),
          padding: EdgeInsets.zero,
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (icon != null) Icon(icon, size: 20),
            if (icon != null) const SizedBox(width: 8),
            Text(
              label,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Tertiary Button (Text Only) - For minimal actions
class TertiaryButton extends StatelessWidget {
  final String label;
  final VoidCallback onPressed;
  final bool isDisabled;
  final IconData? icon;
  final Color? textColor;

  const TertiaryButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.isDisabled = false,
    this.icon,
    this.textColor,
  });

  @override
  Widget build(BuildContext context) {
    return TextButton(
      onPressed: isDisabled ? null : onPressed,
      style: TextButton.styleFrom(
        foregroundColor: isDisabled ? ThemeConfig.textDisabled : (textColor ?? ThemeConfig.primaryColor),
        disabledForegroundColor: ThemeConfig.textDisabled,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) Icon(icon, size: 18),
          if (icon != null) const SizedBox(width: 6),
          Text(
            label,
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

/// Icon Button (Floating Action) - For quick actions
class IconActionButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onPressed;
  final bool isDisabled;
  final double size;
  final Color? backgroundColor;
  final Color? iconColor;

  const IconActionButton({
    super.key,
    required this.icon,
    required this.onPressed,
    this.isDisabled = false,
    this.size = 56,
    this.backgroundColor,
    this.iconColor,
  });

  @override
  Widget build(BuildContext context) {
    return FloatingActionButton(
      onPressed: isDisabled ? null : onPressed,
      backgroundColor: isDisabled ? ThemeConfig.textDisabled : (backgroundColor ?? ThemeConfig.primaryColor),
      elevation: 4,
      child: Icon(
        icon,
        color: isDisabled ? Colors.white.withValues(alpha: 0.5) : (iconColor ?? Colors.white),
        size: 24,
      ),
    );
  }
}

/// Loading Button - Shows loading state with spinner
class LoadingButton extends StatelessWidget {
  final String label;
  final VoidCallback onPressed;
  final bool isLoading;
  final double? width;
  final double height;

  const LoadingButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.isLoading = false,
    this.width,
    this.height = 48,
  });

  @override
  Widget build(BuildContext context) {
    return PrimaryButton(
      label: label,
      onPressed: onPressed,
      isLoading: isLoading,
      isDisabled: isLoading,
      width: width,
      height: height,
    );
  }
}

/// Button Group - Multiple buttons in a row
class ButtonGroup extends StatelessWidget {
  final List<({String label, VoidCallback onPressed, bool isPrimary})> buttons;
  final MainAxisAlignment alignment;
  final double spacing;

  const ButtonGroup({
    super.key,
    required this.buttons,
    this.alignment = MainAxisAlignment.spaceEvenly,
    this.spacing = 12,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: alignment,
      children: [
        for (int i = 0; i < buttons.length; i++) ...[
          Expanded(
            child: buttons[i].isPrimary
                ? PrimaryButton(
                    label: buttons[i].label,
                    onPressed: buttons[i].onPressed,
                  )
                : SecondaryButton(
                    label: buttons[i].label,
                    onPressed: buttons[i].onPressed,
                  ),
          ),
          if (i < buttons.length - 1) SizedBox(width: spacing),
        ],
      ],
    );
  }
}
