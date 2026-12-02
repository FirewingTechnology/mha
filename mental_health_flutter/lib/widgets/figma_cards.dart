import 'package:flutter/material.dart';
import '../config/theme_config.dart';

/// Figma-styled Card Component
class FigmaCard extends StatelessWidget {
  final Widget child;
  final Color? backgroundColor;
  final Color? borderColor;
  final double borderRadius;
  final double elevation;
  final EdgeInsets padding;
  final EdgeInsets margin;
  final GestureTapCallback? onTap;
  final bool enableShadow;

  const FigmaCard({
    super.key,
    required this.child,
    this.backgroundColor,
    this.borderColor,
    this.borderRadius = 16,
    this.elevation = 3,
    this.padding = const EdgeInsets.all(16),
    this.margin = EdgeInsets.zero,
    this.onTap,
    this.enableShadow = true,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: margin,
      decoration: BoxDecoration(
        color: backgroundColor ?? ThemeConfig.cardColor,
        borderRadius: BorderRadius.circular(borderRadius),
        border: borderColor != null
            ? Border.all(color: borderColor!, width: 1)
            : null,
        boxShadow: enableShadow
            ? [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.08),
                  blurRadius: elevation,
                  offset: Offset(0, elevation / 2),
                ),
              ]
            : [],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(borderRadius),
          child: Padding(
            padding: padding,
            child: child,
          ),
        ),
      ),
    );
  }
}

/// Doctor Card matching Figma design
class DoctorCardFigma extends StatelessWidget {
  final String name;
  final String specialization;
  final String department;
  final String photoUrl;
  final double rating;
  final int reviewCount;
  final double consultationFee;
  final String availabilityStatus;
  final VoidCallback? onTap;
  final VoidCallback? onBookTap;
  final VoidCallback? onCallTap;

  const DoctorCardFigma({
    super.key,
    required this.name,
    required this.specialization,
    required this.department,
    required this.photoUrl,
    required this.rating,
    required this.reviewCount,
    required this.consultationFee,
    required this.availabilityStatus,
    this.onTap,
    this.onBookTap,
    this.onCallTap,
  });

  @override
  Widget build(BuildContext context) {
    return FigmaCard(
      onTap: onTap,
      padding: const EdgeInsets.all(12),
      margin: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Doctor Header
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Doctor Photo
              Container(
                width: 70,
                height: 70,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(12),
                  color: ThemeConfig.backgroundColor,
                  border: Border.all(
                    color: ThemeConfig.borderColor,
                    width: 1,
                  ),
                ),
                child: photoUrl.isNotEmpty
                    ? ClipRRect(
                        borderRadius: BorderRadius.circular(12),
                        child: Image.network(
                          photoUrl,
                          fit: BoxFit.cover,
                          errorBuilder: (context, error, stackTrace) {
                            return Icon(
                              Icons.person,
                              color: ThemeConfig.textSecondary,
                              size: 40,
                            );
                          },
                        ),
                      )
                    : Icon(
                        Icons.person,
                        color: ThemeConfig.textSecondary,
                        size: 40,
                      ),
              ),
              const SizedBox(width: 12),
              // Doctor Info
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Name
                    Text(
                      name,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: ThemeConfig.textPrimary,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 4),
                    // Specialization
                    Text(
                      specialization,
                      style: const TextStyle(
                        fontSize: 13,
                        color: ThemeConfig.textSecondary,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 4),
                    // Department
                    Text(
                      department,
                      style: const TextStyle(
                        fontSize: 12,
                        color: ThemeConfig.textDisabled,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          // Divider
          Divider(
            color: ThemeConfig.borderColor,
            height: 1,
            thickness: 1,
          ),
          const SizedBox(height: 12),
          // Rating and Fee Row
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              // Rating
              Row(
                children: [
                  Icon(
                    Icons.star,
                    size: 16,
                    color: Colors.amber,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    '$rating',
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: ThemeConfig.textPrimary,
                    ),
                  ),
                  const SizedBox(width: 4),
                  Text(
                    '($reviewCount)',
                    style: const TextStyle(
                      fontSize: 12,
                      color: ThemeConfig.textSecondary,
                    ),
                  ),
                ],
              ),
              // Fee
              Text(
                '₹$consultationFee',
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: ThemeConfig.primaryColor,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          // Status and Actions
          Row(
            children: [
              // Status Badge
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(
                  color: (availabilityStatus.toLowerCase() == 'available' || availabilityStatus.toLowerCase() == 'online')
                      ? ThemeConfig.statusAvailable.withValues(alpha: 0.15)
                      : ThemeConfig.statusOffline.withValues(alpha: 0.15),
                  border: Border.all(
                    color: (availabilityStatus.toLowerCase() == 'available' || availabilityStatus.toLowerCase() == 'online')
                        ? ThemeConfig.statusAvailable.withValues(alpha: 0.3)
                        : ThemeConfig.statusOffline.withValues(alpha: 0.3),
                    width: 1,
                  ),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  availabilityStatus,
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w500,
                    color: (availabilityStatus.toLowerCase() == 'available' || availabilityStatus.toLowerCase() == 'online')
                        ? ThemeConfig.statusAvailable
                        : ThemeConfig.statusOffline,
                  ),
                ),
              ),
              const Spacer(),
              // Call Button
              if (onCallTap != null)
                IconButton(
                  icon: const Icon(Icons.call),
                  iconSize: 20,
                  onPressed: onCallTap,
                  color: ThemeConfig.primaryColor,
                  constraints: const BoxConstraints(
                    minWidth: 32,
                    minHeight: 32,
                  ),
                  padding: EdgeInsets.zero,
                ),
              const SizedBox(width: 4),
              // Book Button
              if (onBookTap != null)
                ElevatedButton(
                  onPressed: onBookTap,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: ThemeConfig.primaryColor,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 8,
                    ),
                    minimumSize: Size.zero,
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  child: const Text(
                    'Book',
                    style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Appointment Card matching Figma design
class AppointmentCardFigma extends StatelessWidget {
  final String doctorName;
  final String? doctorPhoto;
  final String specialization;
  final String date;
  final String time;
  final String status;
  final double fee;
  final VoidCallback? onTap;
  final VoidCallback? onJoinTap;
  final VoidCallback? onReschedule;
  final VoidCallback? onCancel;

  const AppointmentCardFigma({
    super.key,
    required this.doctorName,
    this.doctorPhoto,
    required this.specialization,
    required this.date,
    required this.time,
    required this.status,
    required this.fee,
    this.onTap,
    this.onJoinTap,
    this.onReschedule,
    this.onCancel,
  });

  Color _getStatusColor() {
    switch (status.toLowerCase()) {
      case 'scheduled':
        return ThemeConfig.statusBreak;
      case 'completed':
        return ThemeConfig.statusAvailable;
      case 'cancelled':
        return ThemeConfig.errorColor;
      default:
        return ThemeConfig.textSecondary;
    }
  }

  @override
  Widget build(BuildContext context) {
    return FigmaCard(
      onTap: onTap,
      margin: const EdgeInsets.only(bottom: 12),
      child: Column(
        children: [
          // Header
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Avatar
              CircleAvatar(
                radius: 28,
                backgroundColor: ThemeConfig.backgroundColor,
                backgroundImage: doctorPhoto != null && doctorPhoto!.isNotEmpty
                    ? NetworkImage(doctorPhoto!)
                    : null,
                child: doctorPhoto == null || doctorPhoto!.isEmpty
                    ? Icon(
                        Icons.person,
                        color: ThemeConfig.textSecondary,
                        size: 32,
                      )
                    : null,
              ),
              const SizedBox(width: 12),
              // Info
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      doctorName,
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                        color: ThemeConfig.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      specialization,
                      style: const TextStyle(
                        fontSize: 12,
                        color: ThemeConfig.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '$date • $time',
                      style: const TextStyle(
                        fontSize: 11,
                        color: ThemeConfig.textDisabled,
                      ),
                    ),
                  ],
                ),
              ),
              // Status Badge
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 8,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: _getStatusColor().withValues(alpha: 0.15),
                  border: Border.all(
                    color: _getStatusColor().withValues(alpha: 0.3),
                  ),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  status,
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w600,
                    color: _getStatusColor(),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          // Actions
          if (onJoinTap != null || onReschedule != null || onCancel != null)
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                if (onJoinTap != null)
                  ElevatedButton.icon(
                    onPressed: onJoinTap,
                    icon: const Icon(Icons.videocam, size: 16),
                    label: const Text('Join'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: ThemeConfig.statusInSession,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 6,
                      ),
                      minimumSize: Size.zero,
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                  ),
                if (onReschedule != null)
                  OutlinedButton(
                    onPressed: onReschedule,
                    style: OutlinedButton.styleFrom(
                      side: const BorderSide(
                        color: ThemeConfig.primaryColor,
                      ),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 6,
                      ),
                      minimumSize: Size.zero,
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    child: const Text(
                      'Reschedule',
                      style: TextStyle(fontSize: 12),
                    ),
                  ),
                if (onCancel != null)
                  OutlinedButton(
                    onPressed: onCancel,
                    style: OutlinedButton.styleFrom(
                      side: const BorderSide(
                        color: ThemeConfig.errorColor,
                      ),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 6,
                      ),
                      minimumSize: Size.zero,
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    child: const Text(
                      'Cancel',
                      style: TextStyle(
                        fontSize: 12,
                        color: ThemeConfig.errorColor,
                      ),
                    ),
                  ),
              ],
            ),
        ],
      ),
    );
  }
}

/// Message Card matching Figma design
class MessageCardFigma extends StatelessWidget {
  final String senderName;
  final String senderPhoto;
  final String message;
  final String timestamp;
  final bool isOwn;

  const MessageCardFigma({
    super.key,
    required this.senderName,
    required this.senderPhoto,
    required this.message,
    required this.timestamp,
    required this.isOwn,
  });

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: isOwn ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 4),
        constraints: BoxConstraints(
          maxWidth: MediaQuery.of(context).size.width * 0.75,
        ),
        child: Column(
          crossAxisAlignment:
              isOwn ? CrossAxisAlignment.end : CrossAxisAlignment.start,
          children: [
            if (!isOwn) ...[
              Text(
                senderName,
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: ThemeConfig.textSecondary,
                ),
              ),
              const SizedBox(height: 4),
            ],
            Container(
              padding: const EdgeInsets.symmetric(
                horizontal: 12,
                vertical: 8,
              ),
              decoration: BoxDecoration(
                color: isOwn
                    ? ThemeConfig.primaryColor
                    : ThemeConfig.backgroundColor,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                message,
                style: TextStyle(
                  fontSize: 14,
                  color: isOwn ? Colors.white : ThemeConfig.textPrimary,
                ),
              ),
            ),
            const SizedBox(height: 4),
            Text(
              timestamp,
              style: const TextStyle(
                fontSize: 11,
                color: ThemeConfig.textDisabled,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
