import 'package:flutter/material.dart';
import '../config/theme_config.dart';

/// Status Badge Widget matching Figma Design System
class StatusBadge extends StatelessWidget {
  final String status;
  final double fontSize;
  final EdgeInsets padding;
  final double borderRadius;

  const StatusBadge({
    super.key,
    required this.status,
    this.fontSize = 12,
    this.padding = const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
    this.borderRadius = 12,
  });

  Color _getStatusColor() {
    switch (status.toLowerCase()) {
      case 'available':
      case 'online':
        return ThemeConfig.statusAvailable;
      case 'busy':
      case 'in_session':
      case 'in-session':
      case 'in session':
        return ThemeConfig.statusInSession;
      case 'break':
      case 'on_break':
      case 'on-break':
        return ThemeConfig.statusBreak;
      case 'offline':
        return ThemeConfig.statusOffline;
      case 'completed':
      case 'success':
        return ThemeConfig.statusAvailable;
      case 'pending':
      case 'scheduled':
        return ThemeConfig.statusBreak;
      case 'cancelled':
      case 'failed':
        return Colors.red;
      default:
        return ThemeConfig.textSecondary;
    }
  }

  String _getDisplayStatus() {
    return status
        .replaceAll('_', ' ')
        .split(' ')
        .map((word) => word[0].toUpperCase() + word.substring(1))
        .join(' ');
  }

  @override
  Widget build(BuildContext context) {
    final statusColor = _getStatusColor();
    
    return Container(
      padding: padding,
      decoration: BoxDecoration(
        color: statusColor.withValues(alpha: 0.15),
        border: Border.all(
          color: statusColor.withValues(alpha: 0.3),
          width: 1,
        ),
        borderRadius: BorderRadius.circular(borderRadius),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Status Dot
          Container(
            width: 8,
            height: 8,
            decoration: BoxDecoration(
              color: statusColor,
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 6),
          // Status Text
          Text(
            _getDisplayStatus(),
            style: TextStyle(
              fontSize: fontSize,
              fontWeight: FontWeight.w500,
              color: statusColor,
            ),
          ),
        ],
      ),
    );
  }
}

/// Compact Status Indicator (Just Dot + Text)
class StatusDot extends StatelessWidget {
  final String status;
  final double dotSize;

  const StatusDot({
    super.key,
    required this.status,
    this.dotSize = 10,
  });

  Color _getStatusColor() {
    switch (status.toLowerCase()) {
      case 'available':
        return ThemeConfig.statusAvailable;
      case 'in_session':
        return ThemeConfig.statusInSession;
      case 'break':
        return ThemeConfig.statusBreak;
      case 'offline':
        return ThemeConfig.statusOffline;
      default:
        return ThemeConfig.textSecondary;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: dotSize,
      height: dotSize,
      decoration: BoxDecoration(
        color: _getStatusColor(),
        shape: BoxShape.circle,
        boxShadow: [
          BoxShadow(
            color: _getStatusColor().withValues(alpha: 0.4),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
    );
  }
}

/// Status Banner Widget (for headers)
class StatusBanner extends StatelessWidget {
  final String status;
  final String? message;
  final VoidCallback? onDismiss;

  const StatusBanner({
    super.key,
    required this.status,
    this.message,
    this.onDismiss,
  });

  Color _getStatusColor() {
    switch (status.toLowerCase()) {
      case 'available':
        return ThemeConfig.statusAvailable;
      case 'in_session':
        return ThemeConfig.statusInSession;
      case 'break':
        return ThemeConfig.statusBreak;
      case 'offline':
        return ThemeConfig.statusOffline;
      default:
        return ThemeConfig.textSecondary;
    }
  }

  @override
  Widget build(BuildContext context) {
    final statusColor = _getStatusColor();
    
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: statusColor.withValues(alpha: 0.1),
        border: Border(
          left: BorderSide(color: statusColor, width: 4),
        ),
      ),
      child: Row(
        children: [
          StatusDot(status: status, dotSize: 12),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  status
                      .replaceAll('_', ' ')
                      .split(' ')
                      .map((word) => word[0].toUpperCase() + word.substring(1))
                      .join(' '),
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: statusColor,
                  ),
                ),
                if (message != null)
                  Padding(
                    padding: const EdgeInsets.only(top: 4),
                    child: Text(
                      message!,
                      style: TextStyle(
                        fontSize: 12,
                        color: ThemeConfig.textSecondary,
                      ),
                    ),
                  ),
              ],
            ),
          ),
          if (onDismiss != null)
            IconButton(
              icon: const Icon(Icons.close),
              onPressed: onDismiss,
              iconSize: 18,
              padding: EdgeInsets.zero,
              constraints: const BoxConstraints(),
            ),
        ],
      ),
    );
  }
}
