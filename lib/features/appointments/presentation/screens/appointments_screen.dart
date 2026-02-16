import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:table_calendar/table_calendar.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_sizes.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/utils/date_helpers.dart';
import '../../../../core/utils/extensions.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/empty_state_widget.dart';
import '../../../../core/widgets/skeleton_loading.dart';
import '../../../../core/widgets/status_badge.dart';
import '../providers/appointment_provider.dart';

class AppointmentsScreen extends ConsumerStatefulWidget {
  const AppointmentsScreen({super.key});

  @override
  ConsumerState<AppointmentsScreen> createState() => _AppointmentsScreenState();
}

class _AppointmentsScreenState extends ConsumerState<AppointmentsScreen> {
  Timer? _refreshTimer;

  @override
  void initState() {
    super.initState();
    _refreshTimer = Timer.periodic(const Duration(seconds: 30), (_) {
      if (mounted) {
        final selectedDate = ref.read(selectedDateProvider);
        final dateStr = DateHelpers.formatApiDate(selectedDate);
        ref.invalidate(calendarAppointmentsProvider(dateStr));
      }
    });
  }

  @override
  void dispose() {
    _refreshTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final selectedDate = ref.watch(selectedDateProvider);
    final dateStr = DateHelpers.formatApiDate(selectedDate);
    final appointmentsAsync = ref.watch(calendarAppointmentsProvider(dateStr));

    return Scaffold(
      appBar: AppBar(
        title: const Text(AppStrings.appointments),
        actions: [
          IconButton(
            icon: const Icon(Icons.add_circle_outline),
            onPressed: () => context.go('/appointments/create'),
          ),
        ],
      ),
      body: Column(
        children: [
          // Calendar
          Container(
            margin: const EdgeInsets.symmetric(horizontal: AppSizes.sm),
            decoration: BoxDecoration(
              color: Theme.of(context).cardTheme.color,
              borderRadius: BorderRadius.circular(AppSizes.radiusLG),
              border: Border.all(
                color: context.colorScheme.outline.withValues(alpha: 0.2),
              ),
            ),
            child: TableCalendar(
              firstDay: DateTime.utc(2024, 1, 1),
              lastDay: DateTime.utc(2030, 12, 31),
              focusedDay: selectedDate,
              selectedDayPredicate: (day) => isSameDay(selectedDate, day),
              onDaySelected: (selected, focused) {
                ref.read(selectedDateProvider.notifier).state = selected;
              },
              locale: 'tr_TR',
              startingDayOfWeek: StartingDayOfWeek.monday,
              calendarFormat: CalendarFormat.twoWeeks,
              headerStyle: HeaderStyle(
                formatButtonVisible: false,
                titleCentered: true,
                titleTextStyle: context.textTheme.titleLarge ?? const TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
                leftChevronIcon: Icon(Icons.chevron_left, color: context.colorScheme.primary),
                rightChevronIcon: Icon(Icons.chevron_right, color: context.colorScheme.primary),
              ),
              calendarStyle: CalendarStyle(
                selectedDecoration: BoxDecoration(
                  color: context.colorScheme.primary,
                  shape: BoxShape.circle,
                ),
                todayDecoration: BoxDecoration(
                  color: context.colorScheme.primary.withValues(alpha: 0.2),
                  shape: BoxShape.circle,
                ),
                todayTextStyle: TextStyle(color: context.colorScheme.primary, fontWeight: FontWeight.w600),
                outsideDaysVisible: false,
                weekendTextStyle: TextStyle(color: context.colorScheme.error.withValues(alpha: 0.7)),
              ),
            ),
          ).animate().fadeIn(duration: 400.ms),

          const SizedBox(height: AppSizes.sm),

          // Date label
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSizes.lg),
            child: Row(
              children: [
                Text(
                  DateHelpers.getRelativeDay(selectedDate),
                  style: context.textTheme.headlineSmall,
                ),
                const SizedBox(width: AppSizes.sm),
                Text(
                  DateHelpers.formatDate(selectedDate),
                  style: context.textTheme.bodyMedium,
                ),
              ],
            ),
          ),

          const SizedBox(height: AppSizes.sm),

          // Appointments list
          Expanded(
            child: appointmentsAsync.when(
              loading: () => const SkeletonListView(itemCount: 4),
              error: (_, __) => const EmptyStateWidget(
                icon: Icons.error_outline,
                title: 'Randevular yüklenemedi',
              ),
              data: (appointments) {
                if (appointments.isEmpty) {
                  return EmptyStateWidget(
                    icon: Icons.event_available,
                    title: 'Bu tarihte randevu yok',
                    buttonText: 'Randevu Oluştur',
                    onButtonPressed: () => context.go('/appointments/create'),
                  );
                }
                return RefreshIndicator(
                  onRefresh: () async {
                    ref.invalidate(calendarAppointmentsProvider(dateStr));
                  },
                  child: ListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: AppSizes.md),
                    itemCount: appointments.length,
                    itemBuilder: (context, index) {
                      final appt = appointments[index];
                      return Padding(
                        padding: const EdgeInsets.only(bottom: AppSizes.sm),
                        child: AppCard(
                          onTap: () => context.go('/appointments/${appt.id}'),
                          child: Row(
                            children: [
                              Container(
                                width: 4,
                                height: 48,
                                decoration: BoxDecoration(
                                  color: _getStatusColor(appt.status),
                                  borderRadius: BorderRadius.circular(2),
                                ),
                              ),
                              const SizedBox(width: AppSizes.md),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      children: [
                                        Expanded(
                                          child: Text(
                                            appt.customerName,
                                            style: context.textTheme.titleMedium,
                                          ),
                                        ),
                                        StatusBadge(
                                          status: appt.status,
                                          compact: true,
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 4),
                                    Row(
                                      children: [
                                        Icon(Icons.access_time, size: 14, color: context.colorScheme.onSurface.withValues(alpha: 0.5)),
                                        const SizedBox(width: 4),
                                        Text(
                                          '${DateHelpers.formatTimeFromString(appt.startTime)} - ${DateHelpers.formatTimeFromString(appt.endTime)}',
                                          style: context.textTheme.bodySmall,
                                        ),
                                        const SizedBox(width: AppSizes.md),
                                        Icon(Icons.design_services, size: 14, color: context.colorScheme.onSurface.withValues(alpha: 0.5)),
                                        const SizedBox(width: 4),
                                        Expanded(
                                          child: Text(
                                            appt.serviceName,
                                            style: context.textTheme.bodySmall,
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ).animate().fadeIn(
                            delay: Duration(milliseconds: 100 * index),
                            duration: 300.ms,
                          );
                    },
                  ),
                );
              },
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => context.go('/appointments/create'),
        child: const Icon(Icons.add),
      ),
    );
  }

  Color _getStatusColor(String status) {
    switch (status) {
      case 'pending':
        return AppColors.statusPending;
      case 'confirmed':
        return AppColors.statusConfirmed;
      case 'completed':
        return AppColors.statusCompleted;
      case 'cancelled':
        return AppColors.statusCancelled;
      case 'no-show':
        return AppColors.statusNoShow;
      default:
        return AppColors.statusPending;
    }
  }
}
