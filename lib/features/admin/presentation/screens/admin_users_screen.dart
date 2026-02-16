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

final _adminUsersProvider = StateNotifierProvider<_AdminUsersNotifier, _AdminUsersState>((ref) {
  return _AdminUsersNotifier(ref.read(apiClientProvider));
});

class _AdminUsersState {
  final List<Map<String, dynamic>> users;
  final bool isLoading;
  final String? roleFilter;
  final String? error;
  _AdminUsersState({this.users = const [], this.isLoading = false, this.roleFilter, this.error});
}

class _AdminUsersNotifier extends StateNotifier<_AdminUsersState> {
  final ApiClient _apiClient;
  _AdminUsersNotifier(this._apiClient) : super(_AdminUsersState()) { load(); }

  Future<void> load() async {
    state = _AdminUsersState(users: state.users, isLoading: true, roleFilter: state.roleFilter);
    try {
      final params = <String, dynamic>{'limit': 100};
      if (state.roleFilter != null) params['role'] = state.roleFilter;
      final response = await _apiClient.get(ApiConstants.adminUsers, queryParameters: params);
      final data = (response.data['data'] as List).map((e) => Map<String, dynamic>.from(e)).toList();
      state = _AdminUsersState(users: data, isLoading: false, roleFilter: state.roleFilter);
    } catch (e) {
      state = _AdminUsersState(users: state.users, isLoading: false, roleFilter: state.roleFilter, error: e.toString());
    }
  }

  void setRoleFilter(String? role) {
    state = _AdminUsersState(users: state.users, isLoading: false, roleFilter: role);
    load();
  }
}

class AdminUsersScreen extends ConsumerWidget {
  const AdminUsersScreen({super.key});

  static const _roleLabels = {
    null: 'Tümü',
    'super_admin': 'Super Admin',
    'business_owner': 'İşletmeci',
    'staff': 'Personel',
    'customer': 'Müşteri',
  };

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(_adminUsersProvider);

    return Scaffold(
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: () => ref.read(_adminUsersProvider.notifier).load(),
          child: CustomScrollView(
            slivers: [
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(AppSizes.lg, AppSizes.lg, AppSizes.lg, AppSizes.sm),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        AppStrings.adminUsers,
                        style: context.textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.w800),
                      ).animate().fadeIn(duration: 400.ms),
                      if (!state.isLoading && state.users.isNotEmpty) ...[
                        const SizedBox(height: AppSizes.xs),
                        Text(
                          '${state.users.length} kullanıcı',
                          style: context.textTheme.bodySmall?.copyWith(
                            color: context.colorScheme.onSurface.withValues(alpha: 0.5),
                          ),
                        ),
                      ],
                      const SizedBox(height: AppSizes.md),
                      SizedBox(
                        height: 36,
                        child: ListView(
                          scrollDirection: Axis.horizontal,
                          children: _roleLabels.entries.map((entry) {
                            final isSelected = state.roleFilter == entry.key;
                            return Padding(
                              padding: const EdgeInsets.only(right: AppSizes.sm),
                              child: FilterChip(
                                label: Text(entry.value),
                                selected: isSelected,
                                onSelected: (_) => ref.read(_adminUsersProvider.notifier).setRoleFilter(entry.key),
                                selectedColor: AppColors.primary.withValues(alpha: 0.15),
                                checkmarkColor: AppColors.primary,
                                visualDensity: VisualDensity.compact,
                              ),
                            );
                          }).toList(),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              if (state.isLoading && state.users.isEmpty)
                const SliverFillRemaining(child: Center(child: CircularProgressIndicator()))
              else if (state.users.isEmpty)
                SliverFillRemaining(
                  child: Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.people_outline, size: 64,
                            color: context.colorScheme.onSurface.withValues(alpha: 0.3)),
                        const SizedBox(height: AppSizes.md),
                        Text(
                          state.roleFilter != null
                              ? 'Bu rolde kullanıcı bulunamadı'
                              : 'Henüz kullanıcı yok',
                          style: context.textTheme.bodyLarge?.copyWith(
                            color: context.colorScheme.onSurface.withValues(alpha: 0.5),
                          ),
                        ),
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
                        final user = state.users[index];
                        final role = user['role'] as String?;
                        return Padding(
                          padding: const EdgeInsets.only(bottom: AppSizes.sm),
                          child: AppCard(
                            child: Row(
                              children: [
                                CircleAvatar(
                                  backgroundColor: _roleColor(role).withValues(alpha: 0.1),
                                  child: Icon(_roleIcon(role), color: _roleColor(role), size: 20),
                                ),
                                const SizedBox(width: AppSizes.md),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        user['full_name'] ?? '-',
                                        style: const TextStyle(fontWeight: FontWeight.w600),
                                      ),
                                      Text(user['email'] ?? '', style: context.textTheme.bodySmall?.copyWith(
                                        color: context.colorScheme.onSurface.withValues(alpha: 0.6),
                                      )),
                                      if (user['business_name'] != null)
                                        Text(
                                          user['business_name'],
                                          style: context.textTheme.bodySmall?.copyWith(color: AppColors.primary),
                                        ),
                                    ],
                                  ),
                                ),
                                _RoleBadge(role: role),
                              ],
                            ),
                          ),
                        ).animate().fadeIn(delay: Duration(milliseconds: 30 * index), duration: 300.ms);
                      },
                      childCount: state.users.length,
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Color _roleColor(String? role) {
    switch (role) {
      case 'super_admin': return AppColors.error;
      case 'business_owner': return AppColors.primary;
      case 'staff': return AppColors.warning;
      case 'customer': return AppColors.info;
      default: return AppColors.neutral400;
    }
  }

  IconData _roleIcon(String? role) {
    switch (role) {
      case 'super_admin': return Icons.admin_panel_settings_rounded;
      case 'business_owner': return Icons.store_rounded;
      case 'staff': return Icons.badge_rounded;
      case 'customer': return Icons.person_rounded;
      default: return Icons.person_outline;
    }
  }
}

class _RoleBadge extends StatelessWidget {
  final String? role;
  const _RoleBadge({this.role});

  @override
  Widget build(BuildContext context) {
    final label = _roleLabel(role);
    final color = _roleColor(role);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(AppSizes.radiusSM),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: color,
          fontWeight: FontWeight.w600,
          fontSize: 11,
        ),
      ),
    );
  }

  Color _roleColor(String? role) {
    switch (role) {
      case 'super_admin': return AppColors.error;
      case 'business_owner': return AppColors.primary;
      case 'staff': return AppColors.warning;
      case 'customer': return AppColors.info;
      default: return AppColors.neutral400;
    }
  }

  String _roleLabel(String? role) {
    switch (role) {
      case 'super_admin': return 'Admin';
      case 'business_owner': return 'İşletmeci';
      case 'staff': return 'Personel';
      case 'customer': return 'Müşteri';
      default: return role ?? '-';
    }
  }
}
