import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/app_sizes.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/utils/date_helpers.dart';
import '../../../../core/utils/extensions.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/constants/api_constants.dart';
import '../../../../core/network/api_client.dart';

class WorkingHoursScreen extends ConsumerStatefulWidget {
  const WorkingHoursScreen({super.key});

  @override
  ConsumerState<WorkingHoursScreen> createState() => _WorkingHoursScreenState();
}

class _WorkingHoursScreenState extends ConsumerState<WorkingHoursScreen> {
  final List<_DaySchedule> _schedule = List.generate(
    7,
    (i) => _DaySchedule(
      dayOfWeek: i + 1,
      isOpen: i < 6, // Mon-Sat open by default
      openTime: const TimeOfDay(hour: 9, minute: 0),
      closeTime: const TimeOfDay(hour: 18, minute: 0),
    ),
  );
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _loadHours();
  }

  Future<void> _loadHours() async {
    try {
      final response = await ref.read(apiClientProvider).get(ApiConstants.workingHours);
      final list = response.data['data'] as List?;
      if (list != null) {
        for (final item in list) {
          final dayIndex = (item['day_of_week'] as int) - 1;
          if (dayIndex >= 0 && dayIndex < 7) {
            _schedule[dayIndex] = _DaySchedule(
              dayOfWeek: item['day_of_week'],
              isOpen: item['is_open'] == true || item['is_open'] == 1,
              openTime: _parseTime(item['open_time'] ?? '09:00'),
              closeTime: _parseTime(item['close_time'] ?? '18:00'),
            );
          }
        }
        setState(() {});
      }
    } catch (_) {}
  }

  TimeOfDay _parseTime(String time) {
    final parts = time.split(':');
    return TimeOfDay(hour: int.parse(parts[0]), minute: int.parse(parts[1]));
  }

  String _formatTime(TimeOfDay time) {
    return '${time.hour.toString().padLeft(2, '0')}:${time.minute.toString().padLeft(2, '0')}';
  }

  Future<void> _save() async {
    setState(() => _isLoading = true);
    try {
      final data = _schedule.map((s) => {
        'day_of_week': s.dayOfWeek,
        'is_open': s.isOpen,
        'open_time': _formatTime(s.openTime),
        'close_time': _formatTime(s.closeTime),
      }).toList();
      await ref.read(apiClientProvider).put(ApiConstants.workingHours, data: {'hours': data});
      if (mounted) context.showSuccessSnackBar('Çalışma saatleri güncellendi');
    } catch (e) {
      if (mounted) context.showSnackBar('Hata: $e', isError: true);
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _pickTime(int index, bool isOpen) async {
    final current = isOpen ? _schedule[index].openTime : _schedule[index].closeTime;
    final picked = await showTimePicker(context: context, initialTime: current);
    if (picked != null) {
      setState(() {
        if (isOpen) {
          _schedule[index] = _schedule[index].copyWith(openTime: picked);
        } else {
          _schedule[index] = _schedule[index].copyWith(closeTime: picked);
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(AppStrings.workingHours),
        leading: IconButton(icon: const Icon(Icons.arrow_back), onPressed: () => context.pop()),
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.all(AppSizes.md),
              itemCount: 7,
              itemBuilder: (context, index) {
                final day = _schedule[index];
                return Padding(
                  padding: const EdgeInsets.only(bottom: AppSizes.sm),
                  child: AppCard(
                    child: Row(
                      children: [
                        Expanded(
                          flex: 2,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                DateHelpers.getDayName(day.dayOfWeek),
                                style: context.textTheme.titleMedium,
                              ),
                              if (day.isOpen)
                                Text(
                                  '${_formatTime(day.openTime)} - ${_formatTime(day.closeTime)}',
                                  style: context.textTheme.bodySmall,
                                )
                              else
                                Text('Kapalı', style: context.textTheme.bodySmall?.copyWith(color: Colors.red)),
                            ],
                          ),
                        ),
                        if (day.isOpen) ...[
                          InkWell(
                            onTap: () => _pickTime(index, true),
                            child: Container(
                              padding: const EdgeInsets.symmetric(horizontal: AppSizes.sm, vertical: AppSizes.xs),
                              decoration: BoxDecoration(
                                color: context.colorScheme.surfaceContainerHighest,
                                borderRadius: BorderRadius.circular(AppSizes.radiusSM),
                              ),
                              child: Text(_formatTime(day.openTime), style: context.textTheme.titleSmall),
                            ),
                          ),
                          const Padding(
                            padding: EdgeInsets.symmetric(horizontal: 4),
                            child: Text('-'),
                          ),
                          InkWell(
                            onTap: () => _pickTime(index, false),
                            child: Container(
                              padding: const EdgeInsets.symmetric(horizontal: AppSizes.sm, vertical: AppSizes.xs),
                              decoration: BoxDecoration(
                                color: context.colorScheme.surfaceContainerHighest,
                                borderRadius: BorderRadius.circular(AppSizes.radiusSM),
                              ),
                              child: Text(_formatTime(day.closeTime), style: context.textTheme.titleSmall),
                            ),
                          ),
                        ],
                        const SizedBox(width: AppSizes.sm),
                        Switch.adaptive(
                          value: day.isOpen,
                          activeTrackColor: context.colorScheme.primary,
                          onChanged: (value) {
                            setState(() {
                              _schedule[index] = day.copyWith(isOpen: value);
                            });
                          },
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(AppSizes.lg),
            child: AppButton(
              text: AppStrings.save,
              onPressed: _save,
              isLoading: _isLoading,
            ),
          ),
        ],
      ),
    );
  }
}

class _DaySchedule {
  final int dayOfWeek;
  final bool isOpen;
  final TimeOfDay openTime;
  final TimeOfDay closeTime;

  _DaySchedule({
    required this.dayOfWeek,
    required this.isOpen,
    required this.openTime,
    required this.closeTime,
  });

  _DaySchedule copyWith({
    bool? isOpen,
    TimeOfDay? openTime,
    TimeOfDay? closeTime,
  }) {
    return _DaySchedule(
      dayOfWeek: dayOfWeek,
      isOpen: isOpen ?? this.isOpen,
      openTime: openTime ?? this.openTime,
      closeTime: closeTime ?? this.closeTime,
    );
  }
}
