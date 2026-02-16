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

final _adminCategoriesProvider = StateNotifierProvider<_AdminCategoriesNotifier, _AdminCategoriesState>((ref) {
  return _AdminCategoriesNotifier(ref.read(apiClientProvider));
});

class _AdminCategoriesState {
  final List<Map<String, dynamic>> categories;
  final bool isLoading;
  _AdminCategoriesState({this.categories = const [], this.isLoading = false});
}

class _AdminCategoriesNotifier extends StateNotifier<_AdminCategoriesState> {
  final ApiClient _apiClient;
  _AdminCategoriesNotifier(this._apiClient) : super(_AdminCategoriesState()) { load(); }

  Future<void> load() async {
    state = _AdminCategoriesState(categories: state.categories, isLoading: true);
    try {
      final response = await _apiClient.get(ApiConstants.adminCategories);
      final data = (response.data['data'] as List).map((e) => Map<String, dynamic>.from(e)).toList();
      state = _AdminCategoriesState(categories: data, isLoading: false);
    } catch (_) {
      state = _AdminCategoriesState(categories: state.categories, isLoading: false);
    }
  }

  Future<void> toggleCategory(int id, bool isActive) async {
    try {
      await _apiClient.patch('${ApiConstants.adminCategories}/$id', data: {'is_active': isActive});
      await load();
    } catch (_) {}
  }

  Future<void> addCategory(String name, String icon) async {
    try {
      await _apiClient.post(ApiConstants.adminCategories, data: {'name': name, 'icon': icon});
      await load();
    } catch (_) {}
  }
}

class AdminCategoriesScreen extends ConsumerWidget {
  const AdminCategoriesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(_adminCategoriesProvider);

    return Scaffold(
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showAddDialog(context, ref),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        child: const Icon(Icons.add),
      ),
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: () => ref.read(_adminCategoriesProvider.notifier).load(),
          child: CustomScrollView(
            slivers: [
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(AppSizes.lg, AppSizes.lg, AppSizes.lg, AppSizes.sm),
                  child: Text(
                    AppStrings.adminCategories,
                    style: context.textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.w800),
                  ).animate().fadeIn(duration: 400.ms),
                ),
              ),
              if (state.isLoading && state.categories.isEmpty)
                const SliverFillRemaining(child: Center(child: CircularProgressIndicator()))
              else if (state.categories.isEmpty)
                SliverFillRemaining(
                  child: Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.category_outlined, size: 64,
                            color: context.colorScheme.onSurface.withValues(alpha: 0.3)),
                        const SizedBox(height: AppSizes.md),
                        Text('Henüz kategori eklenmemiş',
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
                        final category = state.categories[index];
                        final isActive = category['is_active'] == 1 || category['is_active'] == true;
                        final tenantCount = category['tenant_count'] ?? 0;

                        return Padding(
                          padding: const EdgeInsets.only(bottom: AppSizes.sm),
                          child: AppCard(
                            child: ListTile(
                              leading: Container(
                                width: 40,
                                height: 40,
                                decoration: BoxDecoration(
                                  color: AppColors.primary.withValues(alpha: 0.1),
                                  borderRadius: BorderRadius.circular(AppSizes.radiusSM),
                                ),
                                child: const Icon(Icons.category_rounded, color: AppColors.primary, size: 20),
                              ),
                              title: Text(
                                category['name'] ?? '-',
                                style: TextStyle(
                                  fontWeight: FontWeight.w600,
                                  color: isActive ? null : AppColors.neutral400,
                                ),
                              ),
                              subtitle: Text('$tenantCount işletme', style: context.textTheme.bodySmall),
                              trailing: Switch(
                                value: isActive,
                                onChanged: (v) {
                                  ref.read(_adminCategoriesProvider.notifier).toggleCategory(
                                    int.parse(category['id'].toString()),
                                    v,
                                  );
                                },
                                activeColor: AppColors.success,
                              ),
                            ),
                          ),
                        ).animate().fadeIn(delay: Duration(milliseconds: 30 * index), duration: 300.ms);
                      },
                      childCount: state.categories.length,
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  void _showAddDialog(BuildContext context, WidgetRef ref) {
    final nameController = TextEditingController();
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Yeni Kategori'),
        content: TextField(
          controller: nameController,
          decoration: const InputDecoration(
            labelText: 'Kategori Adı',
            hintText: 'Örn: Berber',
          ),
          autofocus: true,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text(AppStrings.cancel),
          ),
          FilledButton(
            onPressed: () {
              if (nameController.text.trim().isNotEmpty) {
                ref.read(_adminCategoriesProvider.notifier).addCategory(
                  nameController.text.trim(),
                  'category',
                );
                Navigator.pop(ctx);
              }
            },
            child: const Text(AppStrings.save),
          ),
        ],
      ),
    );
  }
}
