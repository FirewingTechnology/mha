import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../config/theme_config.dart';

/// Custom Text Input Field matching Figma Design
class CustomTextInput extends StatefulWidget {
  final String label;
  final String? hint;
  final TextEditingController? controller;
  final TextInputType keyboardType;
  final TextInputAction textInputAction;
  final int maxLines;
  final int? maxLength;
  final IconData? prefixIcon;
  final IconData? suffixIcon;
  final VoidCallback? onSuffixIconPressed;
  final String? Function(String?)? validator;
  final void Function(String)? onChanged;
  final bool isPassword;
  final bool isRequired;
  final double borderRadius;
  final Color? fillColor;
  final TextCapitalization textCapitalization;

  const CustomTextInput({
    super.key,
    required this.label,
    this.hint,
    this.controller,
    this.keyboardType = TextInputType.text,
    this.textInputAction = TextInputAction.next,
    this.maxLines = 1,
    this.maxLength,
    this.prefixIcon,
    this.suffixIcon,
    this.onSuffixIconPressed,
    this.validator,
    this.onChanged,
    this.isPassword = false,
    this.isRequired = false,
    this.borderRadius = 12,
    this.fillColor,
    this.textCapitalization = TextCapitalization.none,
  });

  @override
  State<CustomTextInput> createState() => _CustomTextInputState();
}

class _CustomTextInputState extends State<CustomTextInput> {
  late bool _obscureText;
  late FocusNode _focusNode;

  @override
  void initState() {
    super.initState();
    _obscureText = widget.isPassword;
    _focusNode = FocusNode();
  }

  @override
  void dispose() {
    _focusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Label
        RichText(
          text: TextSpan(
            children: [
              TextSpan(
                text: widget.label,
                style: Theme.of(context).textTheme.labelLarge?.copyWith(
                  color: ThemeConfig.textPrimary,
                  fontWeight: FontWeight.w500,
                ),
              ),
              if (widget.isRequired)
                const TextSpan(
                  text: ' *',
                  style: TextStyle(
                    color: ThemeConfig.errorColor,
                    fontWeight: FontWeight.bold,
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: 8),
        // Input Field
        TextFormField(
          controller: widget.controller,
          focusNode: _focusNode,
          keyboardType: widget.keyboardType,
          textInputAction: widget.textInputAction,
          maxLines: widget.isPassword ? 1 : widget.maxLines,
          maxLength: widget.maxLength,
          obscureText: _obscureText,
          textCapitalization: widget.textCapitalization,
          validator: widget.validator,
          onChanged: widget.onChanged,
          decoration: InputDecoration(
            hintText: widget.hint,
            filled: true,
            fillColor: widget.fillColor ?? Colors.white,
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 18,
              vertical: 14,
            ),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(widget.borderRadius),
              borderSide: const BorderSide(
                color: ThemeConfig.borderColor,
                width: 1.5,
              ),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(widget.borderRadius),
              borderSide: const BorderSide(
                color: ThemeConfig.borderColor,
                width: 1.5,
              ),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(widget.borderRadius),
              borderSide: const BorderSide(
                color: ThemeConfig.primaryColor,
                width: 2.5,
              ),
            ),
            errorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(widget.borderRadius),
              borderSide: const BorderSide(
                color: ThemeConfig.errorColor,
                width: 1.5,
              ),
            ),
            focusedErrorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(widget.borderRadius),
              borderSide: const BorderSide(
                color: ThemeConfig.errorColor,
                width: 2.5,
              ),
            ),
            prefixIcon: widget.prefixIcon != null
                ? Icon(
                    widget.prefixIcon,
                    color: _focusNode.hasFocus
                        ? ThemeConfig.primaryColor
                        : ThemeConfig.textSecondary,
                  )
                : null,
            suffixIcon: widget.suffixIcon != null || widget.isPassword
                ? IconButton(
                    icon: Icon(
                      widget.isPassword
                          ? (_obscureText ? Icons.visibility_off : Icons.visibility)
                          : widget.suffixIcon,
                      color: ThemeConfig.textSecondary,
                    ),
                    onPressed: () {
                      if (widget.isPassword) {
                        setState(() => _obscureText = !_obscureText);
                      } else {
                        widget.onSuffixIconPressed?.call();
                      }
                    },
                  )
                : null,
            hintStyle: TextStyle(
              color: ThemeConfig.textDisabled,
              fontSize: 14,
            ),
            errorStyle: const TextStyle(
              color: ThemeConfig.errorColor,
              fontSize: 12,
            ),
            counterText: '',
          ),
        ),
      ],
    );
  }
}

/// Custom Number Input
class CustomNumberInput extends StatefulWidget {
  final String label;
  final String? hint;
  final TextEditingController? controller;
  final String? Function(String?)? validator;
  final void Function(String)? onChanged;
  final IconData? prefixIcon;
  final int? maxLength;
  final bool isRequired;

  const CustomNumberInput({
    super.key,
    required this.label,
    this.hint,
    this.controller,
    this.validator,
    this.onChanged,
    this.prefixIcon,
    this.maxLength,
    this.isRequired = false,
  });

  @override
  State<CustomNumberInput> createState() => _CustomNumberInputState();
}

class _CustomNumberInputState extends State<CustomNumberInput> {
  late FocusNode _focusNode;

  @override
  void initState() {
    super.initState();
    _focusNode = FocusNode();
  }

  @override
  void dispose() {
    _focusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        RichText(
          text: TextSpan(
            children: [
              TextSpan(
                text: widget.label,
                style: Theme.of(context).textTheme.labelLarge?.copyWith(
                  color: ThemeConfig.textPrimary,
                  fontWeight: FontWeight.w500,
                ),
              ),
              if (widget.isRequired)
                const TextSpan(
                  text: ' *',
                  style: TextStyle(
                    color: ThemeConfig.errorColor,
                    fontWeight: FontWeight.bold,
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: 8),
        TextFormField(
          controller: widget.controller,
          focusNode: _focusNode,
          keyboardType: TextInputType.number,
          maxLength: widget.maxLength,
          inputFormatters: [FilteringTextInputFormatter.digitsOnly],
          validator: widget.validator,
          onChanged: widget.onChanged,
          decoration: InputDecoration(
            hintText: widget.hint,
            filled: true,
            fillColor: Colors.white,
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 18,
              vertical: 14,
            ),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(
                color: ThemeConfig.borderColor,
                width: 1.5,
              ),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(
                color: ThemeConfig.borderColor,
                width: 1.5,
              ),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(
                color: ThemeConfig.primaryColor,
                width: 2.5,
              ),
            ),
            prefixIcon: widget.prefixIcon != null
                ? Icon(
                    widget.prefixIcon,
                    color: _focusNode.hasFocus
                        ? ThemeConfig.primaryColor
                        : ThemeConfig.textSecondary,
                  )
                : null,
            counterText: '',
          ),
        ),
      ],
    );
  }
}

/// Custom Email Input
class CustomEmailInput extends StatelessWidget {
  final String label;
  final String? hint;
  final TextEditingController? controller;
  final void Function(String)? onChanged;
  final bool isRequired;

  const CustomEmailInput({
    super.key,
    required this.label,
    this.hint,
    this.controller,
    this.onChanged,
    this.isRequired = false,
  });

  @override
  Widget build(BuildContext context) {
    return CustomTextInput(
      label: label,
      hint: hint ?? 'name@example.com',
      controller: controller,
      keyboardType: TextInputType.emailAddress,
      textInputAction: TextInputAction.next,
      prefixIcon: Icons.email_outlined,
      onChanged: onChanged,
      isRequired: isRequired,
      validator: (value) {
        if (value == null || value.isEmpty) {
          return isRequired ? 'Email is required' : null;
        }
        if (!RegExp(r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$').hasMatch(value)) {
          return 'Enter a valid email address';
        }
        return null;
      },
    );
  }
}

/// Custom Phone Input
class CustomPhoneInput extends StatelessWidget {
  final String label;
  final String? hint;
  final TextEditingController? controller;
  final void Function(String)? onChanged;
  final bool isRequired;

  const CustomPhoneInput({
    super.key,
    required this.label,
    this.hint,
    this.controller,
    this.onChanged,
    this.isRequired = false,
  });

  @override
  Widget build(BuildContext context) {
    return CustomTextInput(
      label: label,
      hint: hint ?? '10-digit phone number',
      controller: controller,
      keyboardType: TextInputType.phone,
      textInputAction: TextInputAction.next,
      prefixIcon: Icons.phone_outlined,
      maxLength: 10,
      onChanged: onChanged,
      isRequired: isRequired,
      validator: (value) {
        if (value == null || value.isEmpty) {
          return isRequired ? 'Phone number is required' : null;
        }
        if (value.length != 10) {
          return 'Phone number must be 10 digits';
        }
        if (!RegExp(r'^[0-9]{10}$').hasMatch(value)) {
          return 'Enter only digits';
        }
        return null;
      },
    );
  }
}

/// Custom Password Input
class CustomPasswordInput extends StatelessWidget {
  final String label;
  final String? hint;
  final TextEditingController? controller;
  final String? Function(String?)? validator;
  final void Function(String)? onChanged;
  final bool isRequired;

  const CustomPasswordInput({
    super.key,
    required this.label,
    this.hint,
    this.controller,
    this.validator,
    this.onChanged,
    this.isRequired = false,
  });

  @override
  Widget build(BuildContext context) {
    return CustomTextInput(
      label: label,
      hint: hint ?? 'Enter password',
      controller: controller,
      keyboardType: TextInputType.visiblePassword,
      textInputAction: TextInputAction.next,
      isPassword: true,
      onChanged: onChanged,
      isRequired: isRequired,
      validator: validator ?? (value) {
        if (value == null || value.isEmpty) {
          return isRequired ? 'Password is required' : null;
        }
        if (value.length < 8) {
          return 'Password must be at least 8 characters';
        }
        return null;
      },
    );
  }
}

/// Custom Textarea
class CustomTextarea extends StatelessWidget {
  final String label;
  final String? hint;
  final TextEditingController? controller;
  final int maxLines;
  final int? maxLength;
  final String? Function(String?)? validator;
  final void Function(String)? onChanged;
  final bool isRequired;

  const CustomTextarea({
    super.key,
    required this.label,
    this.hint,
    this.controller,
    this.maxLines = 5,
    this.maxLength,
    this.validator,
    this.onChanged,
    this.isRequired = false,
  });

  @override
  Widget build(BuildContext context) {
    return CustomTextInput(
      label: label,
      hint: hint,
      controller: controller,
      maxLines: maxLines,
      maxLength: maxLength,
      validator: validator,
      onChanged: onChanged,
      isRequired: isRequired,
      keyboardType: TextInputType.multiline,
      textInputAction: TextInputAction.newline,
    );
  }
}
