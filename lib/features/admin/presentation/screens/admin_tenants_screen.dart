import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_sizes.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/constants/api_constants.dart';
import '../../../../core/network/api_client.dart';
import '../../../../core/utils/extensions.dart';
import '../../../../core/widgets/app_card.dart';

final _adminTenantsProvider = StateNotifierProvider<_AdminTenantsNotifier, _AdminTenantsState>((ref) {
  return _AdminTenantsNotifier(ref.read(apiClientProvider));
});

class _AdminTenantsState {
  final List<Map<String, dynamic>> tenants;
  final bool isLoading;
  final String? error;
  _AdminTenantsState({this.tenants = const [], this.isLoading = false, this.error});
}

class _AdminTenantsNotifier extends StateNotifier<_AdminTenantsState> {
  final ApiClient _apiClient;
  _AdminTenantsNotifier(this._apiClient) : super(_AdminTenantsState()) { load(); }

  Future<void> load() async {
    state = _AdminTenantsState(tenants: state.tenants, isLoading: true);
    try {
      final response = await _apiClient.get(ApiConstants.adminTenants);
      final data = (response.data['data'] as List).map((e) => Map<String, dynamic>.from(e)).toList();
      state = _AdminTenantsState(tenants: data, isLoading: false);
    } catch (e) {
      state = _AdminTenantsState(tenants: state.tenants, isLoading: false, error: e.toString());
    }
  }

  Future<void> toggleStatus(String id, bool isActive) async {
    try {
      await _apiClient.patch('${ApiConstants.adminTenants}/$id/status', data: {'is_active': isActive});
      await load();
    } catch (_) {}
  }
}

class AdminTenantsScreen extends ConsumerWidget {
  const AdminTenantsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(_adminTenantsProvider);

    return Scaffold(
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: () => ref.read(_adminTenantsProvider.notifier).load(),
          child: CustomScrollView(
            slivers: [
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(AppSizes.lg, AppSizes.lg, AppSizes.lg, AppSizes.sm),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        AppStrings.adminTenants,
                        style: context.textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.w800),
                      ).animate().fadeIn(duration: 400.ms),
                      if (!state.isLoading && state.tenants.isNotEmpty) ...[
                        const SizedBox(height: AppSizes.xs),
                        Text(
                          '${state.tenants.length} işletme kayıtlı',
                          style: context.textTheme.bodySmall?.copyWith(
                            color: context.colorScheme.onSurface.withValues(alpha: 0.5),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
              if (state.isLoading && state.tenants.isEmpty)
                const SliverFillRemaining(child: Center(child: CircularProgressIndicator()))
              else if (state.tenants.isEmpty)
                SliverFillRemaining(
                  child: Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.store_outlined, size: 64,
                            color: context.colorScheme.onSurface.withValues(alpha: 0.3)),
                        const SizedBox(height: AppSizes.md),
                        Text('Henüz kayıtlı işletme yok',
                            style: context.textTheme.bodyLarge?.copyWith(
                              color: context.colorScheme.onSurface.withValues(alpha: 0.5),
                            )),
                      ],
                    ),
                  ),
                )
              else
                SliverPadding(
                  padding: const EdgeInsets.all(AppSizes.lg),
                  sliver: SliverList(
                    delegate: SliverChildBuilderDelegate(
                      (context, index) {
                        final tenant = state.tenants[index];
                        final isActive = tenant['is_active'] == 1 || tenant['is_active'] == true;
                        return Padding(
                          padding: const EdgeInsets.only(bottom: AppSizes.md),
                          child: AppCard(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Container(
                                      width: 44,
                                      height: 44,
                                      decoration: BoxDecoration(
                                        color: isActive
                                            ? AppColors.primary.withValues(alpha: 0.1)
                                            : AppColors.neutral200.withValues(alpha: 0.5),
                                        borderRadius: BorderRadius.circular(AppSizes.radiusSM),
                                      ),
                                      child: Center(
                                        child: Text(
                                          (tenant['business_name'] ?? '?')[0].toString().toUpperCase(),
                                          style: TextStyle(
                                            fontWeight: FontWeight.w700,
                                            color: isActive ? AppColors.primary : AppColors.neutral400,
                                            fontSize: 18,
                                          ),
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: AppSizes.md),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            tenant['business_name'] ?? '-',
                                            style: context.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600),
                                          ),
                                          if (tenant['category_name'] != null)
                                            Text(
                                              tenant['category_name'],
                                              style: context.textTheme.bodySmall?.copyWith(color: AppColors.primary),
                                            ),
                                        ],
                                      ),
                                    ),
                                    Switch(
                                      value: isActive,
                                      onChanged: (v) {
                                        ref.read(_adminTenantsProvider.notifier).toggleStatus(
                                          tenant['id'].toString(),
                                          v,
                                        );
                                      },
                                      activeColor: AppColors.success,
                                    ),
                                  ],
                                ),
                                const SizedBox(height: AppSizes.sm),
                                Wrap(
                                  spacing: AppSizes.md,
                                  runSpacing: AppSizes.xs,
                                  children: [
                                    if (tenant['city_name'] != null)
                                      _InfoChip(Icons.location_on_outlined, '${tenant['district_name'] ?? ''} / ${tenant['city_name']}'),
                                    _InfoChip(Icons.people_outlined, '${tenant['user_count'] ?? 0} kullanıcı'),
                                    _InfoChip(Icons.calendar_today_outlined, '${tenant['appointment_count'] ?? 0} randevu'),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ).animate().fadeIn(delay: Duration(milliseconds: 50 * index), duration: 300.ms);
                      },
                      childCount: state.tenants.length,
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _InfoChip extends StatelessWidget {
  final IconData icon;
  final String text;
  const _InfoChip(this.icon, this.text);

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 12, color: AppColors.neutral400),
        const SizedBox(width: 3),
        Text(text, style: context.textTheme.bodySmall?.copyWith(color: AppColors.neutral500), overflow: TextOverflow.ellipsis),
      ],
    );
  }
}
