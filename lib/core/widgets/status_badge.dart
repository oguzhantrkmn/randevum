import 'package:flutter/material.dart';
import '../constants/app_colors.dart';
import '../constants/app_sizes.dart';
import '../constants/app_strings.dart';

enum AppointmentStatus { pending, confirmed, completed, cancelled, noShow }

class StatusBadge extends StatelessWidget {
  final String status;
  final bool compact;

  const StatusBadge({
    super.key,
    required this.status,
    this.compact = false,
  });

  AppointmentStatus get _status => _fromString(status);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: compact ? AppSizes.sm : AppSizes.md,
        vertical: compact ? 2 : AppSizes.xs,
      ),
      decoration: BoxDecoration(
        color: _backgroundColor,
        borderRadius: BorderRadius.circular(AppSizes.radiusFull),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 6,
            height: 6,
            decoration: BoxDecoration(
              color: _dotColor,
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 6),
          Text(
            _label,
            style: TextStyle(
              fontSize: compact ? 10 : 12,
              fontWeight: FontWeight.w600,
              color: _textColor,
            ),
          ),
        ],
      ),
    );
  }

  String get _label {
    switch (_status) {
      case AppointmentStatus.pending:
        return AppStrings.statusPending;
      case AppointmentStatus.confirmed:
        return AppStrings.statusConfirmed;
      case AppointmentStatus.completed:
        return AppStrings.statusCompleted;
      case AppointmentStatus.cancelled:
        return AppStrings.statusCancelled;
      case AppointmentStatus.noShow:
        return AppStrings.statusNoShow;
    }
  }

  Color get _backgroundColor {
    switch (_status) {
      case AppointmentStatus.pending:
        return AppColors.warningLight;
      case AppointmentStatus.confirmed:
        return AppColors.infoLight;
      case AppointmentStatus.completed:
        return AppColors.successLight;
      case AppointmentStatus.cancelled:
        return AppColors.errorLight;
      case AppointmentStatus.noShow:
        return const Color(0xFFEBEDEF);
    }
  }

  Color get _dotColor {
    switch (_status) {
      case AppointmentStatus.pending:
        return AppColors.statusPending;
      case AppointmentStatus.confirmed:
        return AppColors.statusConfirmed;
      case AppointmentStatus.completed:
        return AppColors.statusCompleted;
      case AppointmentStatus.cancelled:
        return AppColors.statusCancelled;
      case AppointmentStatus.noShow:
        return AppColors.statusNoShow;
    }
  }

  Color get _textColor {
    switch (_status) {
      case AppointmentStatus.pending:
        return AppColors.warning;
      case AppointmentStatus.confirmed:
        return AppColors.info;
      case AppointmentStatus.completed:
        return AppColors.success;
      case AppointmentStatus.cancelled:
        return AppColors.error;
      case AppointmentStatus.noShow:
        return AppColors.neutral600;
    }
  }

  static AppointmentStatus _fromString(String value) {
    switch (value.toLowerCase()) {
      case 'pending':
        return AppointmentStatus.pending;
      case 'confirmed':
        return AppointmentStatus.confirmed;
      case 'completed':
        return AppointmentStatus.completed;
      case 'cancelled':
        return AppointmentStatus.cancelled;
      case 'no-show':
      case 'no_show':
      case 'noshow':
        return AppointmentStatus.noShow;
      default:
        return AppointmentStatus.pending;
    }
  }
}
