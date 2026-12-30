import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../theme/design_tokens.dart';

/// Brand header displaying the official transparent NIVARA logo at a clean aspect ratio.
class NivaraBrandLogo extends StatelessWidget {
  final double height;
  const NivaraBrandLogo({super.key, this.height = 48});

  @override
  Widget build(BuildContext context) {
    return Image.asset(
      'assets/images/nivara_logo.png',
      height: height,
      fit: BoxFit.contain,
    );
  }
}

/// Primary CTA button (accessible 52px height, loading & disabled states).
class NivaraPrimaryButton extends StatelessWidget {
  final String label;
  final VoidCallback? onPressed;
  final bool isLoading;
  final IconData? icon;
  final Color? backgroundColor;

  const NivaraPrimaryButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.isLoading = false,
    this.icon,
    this.backgroundColor,
  });

  @override
  Widget build(BuildContext context) {
    final enabled = onPressed != null && !isLoading;
    return SizedBox(
      width: double.infinity,
      height: 52,
      child: ElevatedButton(
        onPressed: enabled ? onPressed : null,
        style: ElevatedButton.styleFrom(
          backgroundColor: backgroundColor ?? NivaraColors.primary,
          disabledBackgroundColor: NivaraColors.border,
          foregroundColor: NivaraColors.textOnPrimary,
          disabledForegroundColor: NivaraColors.textMuted,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(NivaraRadii.md),
          ),
        ),
        child: isLoading
            ? const SizedBox(
                width: 22,
                height: 22,
                child: CircularProgressIndicator(
                  strokeWidth: 2.4,
                  color: Colors.white,
                ),
              )
            : Row(
                mainAxisAlignment: MainAxisAlignment.center,
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (icon != null) ...[
                    Icon(icon, size: 20),
                    const SizedBox(width: 8),
                  ],
                  Flexible(
                    child: Text(
                      label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.manrope(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ),
      ),
    );
  }
}

/// Secondary outlined button.
class NivaraSecondaryButton extends StatelessWidget {
  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final Color? foregroundColor;

  const NivaraSecondaryButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.foregroundColor,
  });

  @override
  Widget build(BuildContext context) {
    final fg = foregroundColor ?? NivaraColors.primary;
    return SizedBox(
      width: double.infinity,
      height: 52,
      child: OutlinedButton(
        onPressed: onPressed,
        style: OutlinedButton.styleFrom(
          foregroundColor: fg,
          backgroundColor: NivaraColors.surface,
          side: const BorderSide(color: NivaraColors.border, width: 1.5),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(NivaraRadii.md),
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          mainAxisSize: MainAxisSize.min,
          children: [
            if (icon != null) ...[
              Icon(icon, size: 20),
              const SizedBox(width: 8),
            ],
            Flexible(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: GoogleFonts.manrope(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Consistent text input field with clear label, icon, and inline validation.
class NivaraTextField extends StatelessWidget {
  final TextEditingController controller;
  final String label;
  final String? hint;
  final IconData prefixIcon;
  final Widget? suffixIcon;
  final bool obscureText;
  final TextInputType? keyboardType;
  final TextCapitalization textCapitalization;
  final TextInputAction? textInputAction;
  final String? Function(String?)? validator;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onFieldSubmitted;
  final bool readOnly;
  final VoidCallback? onTap;

  const NivaraTextField({
    super.key,
    required this.controller,
    required this.label,
    required this.prefixIcon,
    this.hint,
    this.suffixIcon,
    this.obscureText = false,
    this.keyboardType,
    this.textCapitalization = TextCapitalization.none,
    this.textInputAction,
    this.validator,
    this.onChanged,
    this.onFieldSubmitted,
    this.readOnly = false,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: NivaraTypography.label()),
        const SizedBox(height: 6),
        TextFormField(
          controller: controller,
          obscureText: obscureText,
          keyboardType: keyboardType,
          textCapitalization: textCapitalization,
          textInputAction: textInputAction,
          validator: validator,
          onChanged: onChanged,
          onFieldSubmitted: onFieldSubmitted,
          readOnly: readOnly,
          onTap: onTap,
          style: NivaraTypography.body(weight: FontWeight.w500),
          decoration: InputDecoration(
            hintText: hint ?? label,
            hintStyle: NivaraTypography.body(color: NivaraColors.textMuted),
            filled: true,
            fillColor: NivaraColors.surface,
            prefixIcon: Icon(prefixIcon, size: 20, color: NivaraColors.primary),
            suffixIcon: suffixIcon,
            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 15),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(NivaraRadii.md),
              borderSide: const BorderSide(color: NivaraColors.border),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(NivaraRadii.md),
              borderSide: const BorderSide(color: NivaraColors.border),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(NivaraRadii.md),
              borderSide: const BorderSide(color: NivaraColors.primary, width: 1.8),
            ),
            errorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(NivaraRadii.md),
              borderSide: const BorderSide(color: NivaraColors.error),
            ),
            focusedErrorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(NivaraRadii.md),
              borderSide: const BorderSide(color: NivaraColors.error, width: 1.8),
            ),
            errorMaxLines: 2,
          ),
        ),
      ],
    );
  }
}

/// Password input field with built-in visibility toggle.
class NivaraPasswordField extends StatefulWidget {
  final TextEditingController controller;
  final String label;
  final String? hint;
  final TextInputAction? textInputAction;
  final String? Function(String?)? validator;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onFieldSubmitted;

  const NivaraPasswordField({
    super.key,
    required this.controller,
    this.label = 'Password',
    this.hint,
    this.textInputAction,
    this.validator,
    this.onChanged,
    this.onFieldSubmitted,
  });

  @override
  State<NivaraPasswordField> createState() => _NivaraPasswordFieldState();
}

class _NivaraPasswordFieldState extends State<NivaraPasswordField> {
  bool _obscure = true;

  @override
  Widget build(BuildContext context) {
    return NivaraTextField(
      controller: widget.controller,
      label: widget.label,
      hint: widget.hint ?? 'Enter your password',
      prefixIcon: Icons.lock_outline_rounded,
      obscureText: _obscure,
      textInputAction: widget.textInputAction,
      validator: widget.validator,
      onChanged: widget.onChanged,
      onFieldSubmitted: widget.onFieldSubmitted,
      suffixIcon: IconButton(
        icon: Icon(
          _obscure ? Icons.visibility_outlined : Icons.visibility_off_outlined,
          size: 20,
          color: NivaraColors.textSecondary,
        ),
        onPressed: () => setState(() => _obscure = !_obscure),
      ),
    );
  }
}

/// Clean surface card with consistent border and subtle shadow.
class NivaraCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry? padding;
  final Color? color;
  final VoidCallback? onTap;
  final double radius;

  const NivaraCard({
    super.key,
    required this.child,
    this.padding,
    this.color,
    this.onTap,
    this.radius = NivaraRadii.lg,
  });

  @override
  Widget build(BuildContext context) {
    final box = Container(
      padding: padding ?? const EdgeInsets.all(NivaraSpacing.lg),
      decoration: BoxDecoration(
        color: color ?? NivaraColors.surface,
        borderRadius: BorderRadius.circular(radius),
        border: Border.all(color: NivaraColors.border),
        boxShadow: NivaraShadows.card,
      ),
      child: child,
    );
    if (onTap == null) return box;
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(radius),
        child: box,
      ),
    );
  }
}

/// Section header with optional subtitle and trailing action.
class NivaraSectionHeader extends StatelessWidget {
  final String title;
  final String? subtitle;
  final String? actionLabel;
  final VoidCallback? onAction;

  const NivaraSectionHeader({
    super.key,
    required this.title,
    this.subtitle,
    this.actionLabel,
    this.onAction,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: NivaraTypography.h2(),
              ),
              if (subtitle != null) ...[
                const SizedBox(height: 2),
                Text(
                  subtitle!,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: NivaraTypography.bodySmall(),
                ),
              ],
            ],
          ),
        ),
        if (actionLabel != null && onAction != null)
          TextButton(
            onPressed: onAction,
            child: Text(
              actionLabel!,
              style: NivaraTypography.label(color: NivaraColors.primary),
            ),
          ),
      ],
    );
  }
}

/// Status badge pill.
class NivaraStatusBadge extends StatelessWidget {
  final String label;
  final Color color;
  final Color backgroundColor;

  const NivaraStatusBadge({
    super.key,
    required this.label,
    required this.color,
    required this.backgroundColor,
  });

  factory NivaraStatusBadge.success(String label) => NivaraStatusBadge(
        label: label,
        color: NivaraColors.success,
        backgroundColor: NivaraColors.successSoft,
      );

  factory NivaraStatusBadge.warning(String label) => NivaraStatusBadge(
        label: label,
        color: NivaraColors.warning,
        backgroundColor: NivaraColors.warningSoft,
      );

  factory NivaraStatusBadge.error(String label) => NivaraStatusBadge(
        label: label,
        color: NivaraColors.error,
        backgroundColor: NivaraColors.errorSoft,
      );

  factory NivaraStatusBadge.teal(String label) => NivaraStatusBadge(
        label: label,
        color: NivaraColors.primary,
        backgroundColor: NivaraColors.primaryLight,
      );

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(NivaraRadii.pill),
      ),
      child: Text(
        label,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: GoogleFonts.dmSans(
          fontSize: 11,
          fontWeight: FontWeight.w700,
          color: color,
        ),
      ),
    );
  }
}

/// Circular avatar with image fallback to initials.
class NivaraAvatar extends StatelessWidget {
  final String? imageUrl;
  final String name;
  final double size;
  final bool showOnline;
  final bool isOnline;

  const NivaraAvatar({
    super.key,
    this.imageUrl,
    required this.name,
    this.size = 48,
    this.showOnline = false,
    this.isOnline = false,
  });

  @override
  Widget build(BuildContext context) {
    final initial = name.trim().isNotEmpty ? name.trim()[0].toUpperCase() : 'N';
    final hasImage = imageUrl != null && imageUrl!.trim().isNotEmpty && imageUrl!.startsWith('http');

    return Stack(
      children: [
        Container(
          width: size,
          height: size,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: NivaraColors.primaryLight,
            border: Border.all(color: NivaraColors.border, width: 1.5),
            image: hasImage
                ? DecorationImage(
                    image: NetworkImage(imageUrl!),
                    fit: BoxFit.cover,
                  )
                : null,
          ),
          alignment: Alignment.center,
          child: hasImage
              ? null
              : Text(
                  initial,
                  style: GoogleFonts.manrope(
                    fontSize: size * 0.4,
                    fontWeight: FontWeight.w700,
                    color: NivaraColors.primary,
                  ),
                ),
        ),
        if (showOnline)
          Positioned(
            right: 0,
            bottom: 0,
            child: Container(
              width: size * 0.28,
              height: size * 0.28,
              decoration: BoxDecoration(
                color: isOnline ? NivaraColors.success : NivaraColors.textMuted,
                shape: BoxShape.circle,
                border: Border.all(color: NivaraColors.surface, width: 2),
              ),
            ),
          ),
      ],
    );
  }
}

/// Consistent empty state card.
class NivaraEmptyState extends StatelessWidget {
  final IconData icon;
  final String title;
  final String message;
  final String? actionLabel;
  final VoidCallback? onAction;

  const NivaraEmptyState({
    super.key,
    required this.icon,
    required this.title,
    required this.message,
    this.actionLabel,
    this.onAction,
  });

  @override
  Widget build(BuildContext context) {
    return NivaraCard(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 56,
            height: 56,
            decoration: const BoxDecoration(
              color: NivaraColors.primaryLight,
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: NivaraColors.primary, size: 28),
          ),
          const SizedBox(height: 14),
          Text(title, textAlign: TextAlign.center, style: NivaraTypography.h3()),
          const SizedBox(height: 6),
          Text(message, textAlign: TextAlign.center, style: NivaraTypography.bodySmall()),
          if (actionLabel != null && onAction != null) ...[
            const SizedBox(height: 16),
            SizedBox(
              width: 180,
              child: NivaraPrimaryButton(label: actionLabel!, onPressed: onAction),
            ),
          ],
        ],
      ),
    );
  }
}

/// Consistent loading state.
class NivaraLoadingState extends StatelessWidget {
  final String? message;
  const NivaraLoadingState({super.key, this.message});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const CircularProgressIndicator(color: NivaraColors.primary, strokeWidth: 2.8),
          if (message != null) ...[
            const SizedBox(height: 12),
            Text(message!, style: NivaraTypography.bodySmall()),
          ],
        ],
      ),
    );
  }
}

/// Consistent error state with retry action.
class NivaraErrorState extends StatelessWidget {
  final String message;
  final VoidCallback? onRetry;

  const NivaraErrorState({super.key, required this.message, this.onRetry});

  @override
  Widget build(BuildContext context) {
    return NivaraEmptyState(
      icon: Icons.error_outline_rounded,
      title: 'Something went wrong',
      message: message,
      actionLabel: onRetry != null ? 'Try Again' : null,
      onAction: onRetry,
    );
  }
}
