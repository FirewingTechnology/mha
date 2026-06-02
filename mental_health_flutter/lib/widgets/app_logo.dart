import 'package:flutter/material.dart';
import '../config/theme_config.dart';

class AppLogo extends StatelessWidget {
  final double size;
  final bool showText;
  final TextStyle? textStyle;

  const AppLogo({
    super.key,
    this.size = 80,
    this.showText = true,
    this.textStyle,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(
            width: size,
            height: size,
            child: Image.asset(
              'assets/images/Inouraa_logo_black.png',
              fit: BoxFit.contain,
              errorBuilder: (context, error, stackTrace) {
                return SizedBox(
                  width: size,
                  height: size,
                  child: const Icon(
                    Icons.favorite,
                    color: Color(0xFF1F4E3E),
                  ),
                );
              },
            ),
          ),
          if (showText) ...[
            const SizedBox(height: 12),
            Text(
              'Mental Health Care',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: Colors.grey[600],
                fontSize: 12,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// Compact version of app logo (for headers, sidebars, etc.)
class AppLogoCompact extends StatelessWidget {
  final double size;
  final VoidCallback? onTap;

  const AppLogoCompact({
    super.key,
    this.size = 40,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: SizedBox(
        width: size,
        height: size,
        child: Image.asset(
          'assets/images/Inouraa_logo_black.png',
          fit: BoxFit.contain,
          errorBuilder: (context, error, stackTrace) {
            return const Icon(
              Icons.favorite,
              color: Color(0xFF1F4E3E),
            );
          },
        ),
      ),
    );
  }
}
