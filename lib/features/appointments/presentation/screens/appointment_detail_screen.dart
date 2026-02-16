import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_sizes.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/utils/date_helpers.dart';
import '../../../../core/utils/extensions.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/loading_widget.dart';
import '../../../../core/widgets/status_badge.dart';
import '../../data/repositories/appointment_repository.dart';
import '../providers/appointment_provider.dart';

class AppointmentDetailScreen extends ConsumerWidget {
  final String appointmentId;
  const AppointmentDetailScreen({super.key, required this.appointmentId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final appointmentAsync = ref.watch(appointmentDetailProvider(appointmentId));

    return Scaffold(
      appBar: AppBar(
        title: const Text(AppStrings.appointmentDetail),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.pop(),
        ),
      ),
      body: appointmentAsync.when(
        loading: () => const LoadingWidget(),
        error: (e, _) => Center(child: Text('Hata: $e')),
        data: (appointment) {
          return SingleChildScrollView(
            padding: const EdgeInsets.all(AppSizes.md),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Status card
                AppCard(
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Durum', style: context.textTheme.bodySmall),
                          const SizedBox(height: AppSizes.xs),
                          StatusBadge(status: appointment.status),
                        ],
                      ),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text('Ödeme', style: context.textTheme.bodySmall),
                          const SizedBox(height: AppSizes.xs),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: AppSizes.md, vertical: AppSizes.xs),
                            decoration: BoxDecoration(
                              color: appointment.isPaid ? AppColors.successLight : AppColors.warningLight,
                              borderRadius: BorderRadius.circular(AppSizes.radiusFull),
                            ),
                            child: Text(
                              appointment.isPaid ? 'Ödendi' : 'Ödenmedi',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: appointment.isPaid ? AppColors.success : AppColors.warning,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ).animate().fadeIn(duration: 300.ms),
                const SizedBox(height: AppSizes.md),

                // Customer card
                AppCard(
                  child: Row(
                    children: [
                      CircleAvatar(
                        radius: 24,
                        backgroundColor: context.colorScheme.primaryContainer,
                        child: Text(
                          appointment.customerName.initials,
                          style: TextStyle(
                            fontWeight: FontWeight.w700,
                            color: context.colorScheme.primary,
                          ),
                        ),
                      ),
                      const SizedBox(width: AppSizes.md),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(appointment.customerName, style: context.textTheme.titleLarge),
                            if (appointment.customerPhone != null)
                              Text(appointment.customerPhone!, style: context.textTheme.bodySmall),
                          ],
                        ),
                      ),
                      if (appointment.customerPhone != null)
                        IconButton(
                          icon: const Icon(Icons.phone_outlined),
                          onPressed: () {},
                        ),
                    ],
                  ),
                ).animate().fadeIn(delay: 100.ms, duration: 300.ms),
                const SizedBox(height: AppSizes.md),

                // Details
                AppCard(
                  child: Column(
                    children: [
                      _DetailRow(icon: Icons.design_services, label: 'Hizmet', value: appointment.serviceName),
                      const Divider(height: AppSizes.lg),
                      _DetailRow(icon: Icons.person_outline, label: 'Personel', value: appointment.staffName),
                      const Divider(height: AppSizes.lg),
                      _DetailRow(
                        icon: Icons.calendar_today,
                        label: 'Tarih',
                        value: DateHelpers.formatFullDate(appointment.appointmentDate),
                      ),
                      const Divider(height: AppSizes.lg),
                      _DetailRow(
                        icon: Icons.access_time,
                        label: 'Saat',
                        value: '${DateHelpers.formatTimeFromString(appointment.startTime)} - ${DateHelpers.formatTimeFromString(appointment.endTime)}',
                      ),
                      const Divider(height: AppSizes.lg),
                      _DetailRow(
                        icon: Icons.payments_outlined,
                        label: 'Ücret',
                        value: appointment.price.toCurrency,
                      ),
                    ],
                  ),
                ).animate().fadeIn(delay: 200.ms, duration: 300.ms),
                const SizedBox(height: AppSizes.md),

                // Notes
                if (appointment.notes != null && appointment.notes!.isNotEmpty)
                  AppCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Notlar', style: context.textTheme.titleMedium),
                        const SizedBox(height: AppSizes.sm),
                        Text(appointment.notes!, style: context.textTheme.bodyMedium),
                      ],
                    ),
                  ).animate().fadeIn(delay: 300.ms, duration: 300.ms),

                const SizedBox(height: AppSizes.lg),

                // Action buttons
                if (appointment.status == 'pending') ...[
                  AppButton(
                    text: 'Onayla',
                    icon: Icons.check_circle_outline,
                    onPressed: () => _updateStatus(context, ref, 'confirmed'),
                  ),
                  const SizedBox(height: AppSizes.sm),
                  AppButton(
                    text: AppStrings.cancelAppointment,
                    variant: AppButtonVariant.outlined,
                    icon: Icons.cancel_outlined,
                    onPressed: () => _updateStatus(context, ref, 'cancelled'),
                  ),
                ],
                if (appointment.status == 'confirmed') ...[
                  AppButton(
                    text: AppStrings.completeAppointment,
                    icon: Icons.check_circle,
                    color: AppColors.success,
                    onPressed: () => _updateStatus(context, ref, 'completed'),
                  ),
                  const SizedBox(height: AppSizes.sm),
                  Row(
                    children: [
                      Expanded(
                        child: AppButton(
                          text: 'Gelmedi',
                          variant: AppButtonVariant.outlined,
                          isFullWidth: true,
                          onPressed: () => _updateStatus(context, ref, 'no-show'),
                        ),
                      ),
                      const SizedBox(width: AppSizes.sm),
                      Expanded(
                        child: AppButton(
                          text: AppStrings.cancel,
                          variant: AppButtonVariant.outlined,
                          isFullWidth: true,
                          onPressed: () => _updateStatus(context, ref, 'cancelled'),
                        ),
                      ),
                    ],
                  ),
                ],
                const SizedBox(height: AppSizes.xxl),
              ],
            ),
          );
        },
      ),
    );
  }

  Future<void> _updateStatus(BuildContext context, WidgetRef ref, String status) async {
    try {
      await ref.read(appointmentRepositoryProvider).updateAppointmentStatus(appointmentId, status);
      ref.invalidate(appointmentDetailProvider(appointmentId));
      if (context.mounted) {
        context.showSuccessSnackBar('Randevu durumu güncellendi');
      }
    } catch (e) {
      if (context.mounted) {
        context.showSnackBar('Hata: $e', isError: true);
      }
    }
  }
}

class _DetailRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _DetailRow({required this.icon, required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 20, color: Theme.of(context).colorScheme.primary),
        const SizedBox(width: AppSizes.md),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label, style: Theme.of(context).textTheme.bodySmall),
              Text(value, style: Theme.of(context).textTheme.titleMedium),
            ],
          ),
        ),
      ],
    );
  }
}
