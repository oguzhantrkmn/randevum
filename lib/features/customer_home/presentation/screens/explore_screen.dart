import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_sizes.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/utils/extensions.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../common/data/models/business_model.dart';
import '../../../common/data/models/category_model.dart';
import '../../../common/data/models/city_model.dart';
import '../../../common/data/models/district_model.dart';
import '../../../common/data/repositories/business_repository.dart';
import '../../../common/presentation/providers/category_provider.dart';
import '../../../common/presentation/providers/location_provider.dart';

final _businessListProvider = StateNotifierProvider<_BusinessListNotifier, _BusinessListState>((ref) {
  return _BusinessListNotifier(ref.read(businessRepositoryProvider));
});

class _BusinessListState {
  final List<BusinessModel> businesses;
  final bool isLoading;
  final String? error;
  final int? selectedCategoryId;
  final int? selectedCityId;
  final int? selectedDistrictId;
  final String searchQuery;

  _BusinessListState({
    this.businesses = const [],
    this.isLoading = false,
    this.error,
    this.selectedCategoryId,
    this.selectedCityId,
    this.selectedDistrictId,
    this.searchQuery = '',
  });

  _BusinessListState copyWith({
    List<BusinessModel>? businesses,
    bool? isLoading,
    String? error,
    int? selectedCategoryId,
    int? selectedCityId,
    int? selectedDistrictId,
    String? searchQuery,
    bool clearCategory = false,
    bool clearCity = false,
    bool clearDistrict = false,
  }) {
    return _BusinessListState(
      businesses: businesses ?? this.businesses,
      isLoading: isLoading ?? this.isLoading,
      error: error,
      selectedCategoryId: clearCategory ? null : (selectedCategoryId ?? this.selectedCategoryId),
      selectedCityId: clearCity ? null : (selectedCityId ?? this.selectedCityId),
      selectedDistrictId: clearDistrict ? null : (selectedDistrictId ?? this.selectedDistrictId),
      searchQuery: searchQuery ?? this.searchQuery,
    );
  }
}

class _BusinessListNotifier extends StateNotifier<_BusinessListState> {
  final BusinessRepository _repository;
  Timer? _debounce;

  _BusinessListNotifier(this._repository) : super(_BusinessListState()) {
    loadBusinesses();
  }

  @override
  void dispose() {
    _debounce?.cancel();
    super.dispose();
  }

  Future<void> loadBusinesses() async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final businesses = await _repository.getBusinesses(
        categoryId: state.selectedCategoryId,
        cityId: state.selectedCityId,
        districtId: state.selectedDistrictId,
        search: state.searchQuery.isNotEmpty ? state.searchQuery : null,
      );
      state = state.copyWith(businesses: businesses, isLoading: false);
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  void setCategory(int? categoryId) {
    if (categoryId == state.selectedCategoryId) {
      state = state.copyWith(clearCategory: true);
    } else {
      state = state.copyWith(selectedCategoryId: categoryId);
    }
    loadBusinesses();
  }

  void setCity(int? cityId) {
    state = state.copyWith(selectedCityId: cityId, clearDistrict: true);
    loadBusinesses();
  }

  void setDistrict(int? districtId) {
    state = state.copyWith(selectedDistrictId: districtId);
    loadBusinesses();
  }

  void setSearch(String query) {
    state = state.copyWith(searchQuery: query);
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 400), () {
      loadBusinesses();
    });
  }

  void clearFilters() {
    state = _BusinessListState();
    loadBusinesses();
  }
}

class ExploreScreen extends ConsumerStatefulWidget {
  const ExploreScreen({super.key});

  @override
  ConsumerState<ExploreScreen> createState() => _ExploreScreenState();
}

class _ExploreScreenState extends ConsumerState<ExploreScreen> {
  final _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final businessState = ref.watch(_businessListProvider);
    final categoriesAsync = ref.watch(categoriesProvider);
    final citiesAsync = ref.watch(citiesProvider);

    return Scaffold(
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: () => ref.read(_businessListProvider.notifier).loadBusinesses(),
          child: CustomScrollView(
            slivers: [
              // Header
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(AppSizes.lg, AppSizes.lg, AppSizes.lg, AppSizes.sm),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        AppStrings.explore,
                        style: context.textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.w800),
                      ).animate().fadeIn(duration: 400.ms),
                      const SizedBox(height: AppSizes.xs),
                      Text(
                        'Size en uygun işletmeyi bulun',
                        style: context.textTheme.bodyLarge?.copyWith(
                          color: context.colorScheme.onSurface.withValues(alpha: 0.6),
                        ),
                      ).animate().fadeIn(delay: 100.ms, duration: 300.ms),
                    ],
                  ),
                ),
              ),

              // Search Bar
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: AppSizes.lg, vertical: AppSizes.sm),
                  child: TextField(
                    controller: _searchController,
                    decoration: InputDecoration(
                      hintText: AppStrings.searchBusiness,
                      prefixIcon: const Icon(Icons.search_rounded),
                      suffixIcon: _searchController.text.isNotEmpty
                          ? IconButton(
                              icon: const Icon(Icons.clear_rounded, size: 20),
                              onPressed: () {
                                _searchController.clear();
                                setState(() {});
                                ref.read(_businessListProvider.notifier).setSearch('');
                              },
                            )
                          : null,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(AppSizes.radiusMD),
                        borderSide: BorderSide.none,
                      ),
                      filled: true,
                      fillColor: context.colorScheme.surfaceContainerHighest.withValues(alpha: 0.5),
                    ),
                    onChanged: (value) {
                      setState(() {});
                      ref.read(_businessListProvider.notifier).setSearch(value);
                    },
                  ),
                ).animate().fadeIn(delay: 200.ms, duration: 300.ms),
              ),

              // Category chips
              SliverToBoxAdapter(
                child: SizedBox(
                  height: 48,
                  child: categoriesAsync.when(
                    data: (categories) => _buildCategoryChips(categories, businessState.selectedCategoryId),
                    loading: () => const Center(child: CircularProgressIndicator(strokeWidth: 2)),
                    error: (_, __) => const SizedBox(),
                  ),
                ),
              ),

              // Location filter
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: AppSizes.lg, vertical: AppSizes.sm),
                  child: Row(
                    children: [
                      Expanded(
                        child: citiesAsync.when(
                          data: (cities) => _buildCityFilter(cities, businessState.selectedCityId),
                          loading: () => const SizedBox(),
                          error: (_, __) => const SizedBox(),
                        ),
                      ),
                      if (businessState.selectedCityId != null) ...[
                        const SizedBox(width: AppSizes.sm),
                        Expanded(
                          child: Consumer(
                            builder: (context, ref, _) {
                              final districtsAsync = ref.watch(districtsProvider(businessState.selectedCityId!));
                              return districtsAsync.when(
                                data: (districts) => _buildDistrictFilter(districts, businessState.selectedDistrictId),
                                loading: () => const SizedBox(),
                                error: (_, __) => const SizedBox(),
                              );
                            },
                          ),
                        ),
                      ],
                      if (businessState.selectedCategoryId != null || businessState.selectedCityId != null)
                        IconButton(
                          icon: const Icon(Icons.clear_all_rounded),
                          onPressed: () {
                            _searchController.clear();
                            setState(() {});
                            ref.read(_businessListProvider.notifier).clearFilters();
                          },
                          tooltip: 'Filtreleri Temizle',
                        ),
                    ],
                  ),
                ),
              ),

              // Results count
              if (!businessState.isLoading && businessState.businesses.isNotEmpty)
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: AppSizes.lg),
                    child: Text(
                      '${businessState.businesses.length} işletme bulundu',
                      style: context.textTheme.bodySmall?.copyWith(
                        color: context.colorScheme.onSurface.withValues(alpha: 0.5),
                      ),
                    ),
                  ),
                ),

              // Business List
              if (businessState.isLoading)
                const SliverFillRemaining(child: Center(child: CircularProgressIndicator()))
              else if (businessState.error != null)
                SliverFillRemaining(
                  child: Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.cloud_off_rounded, size: 64, color: AppColors.error),
                        const SizedBox(height: AppSizes.md),
                        Text('Bağlantı hatası', style: context.textTheme.bodyLarge),
                        const SizedBox(height: AppSizes.sm),
                        TextButton.icon(
                          onPressed: () => ref.read(_businessListProvider.notifier).loadBusinesses(),
                          icon: const Icon(Icons.refresh_rounded),
                          label: const Text(AppStrings.retry),
                        ),
                      ],
                    ),
                  ),
                )
              else if (businessState.businesses.isEmpty)
                SliverFillRemaining(
                  child: Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.store_outlined, size: 64,
                            color: context.colorScheme.onSurface.withValues(alpha: 0.3)),
                        const SizedBox(height: AppSizes.md),
                        Text(
                          AppStrings.noBusinessFound,
                          style: context.textTheme.bodyLarge?.copyWith(
                            color: context.colorScheme.onSurface.withValues(alpha: 0.5),
                          ),
                        ),
                        const SizedBox(height: AppSizes.xs),
                        Text(
                          'Farklı filtreler deneyebilirsiniz',
                          style: context.textTheme.bodySmall?.copyWith(
                            color: context.colorScheme.onSurface.withValues(alpha: 0.4),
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
                        final business = businessState.businesses[index];
                        return _BusinessCard(
                          business: business,
                          onTap: () => context.go('/explore/business/${business.id}'),
                        ).animate().fadeIn(
                              delay: Duration(milliseconds: 50 * index),
                              duration: 300.ms,
                            );
                      },
                      childCount: businessState.businesses.length,
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCategoryChips(List<CategoryModel> categories, int? selectedId) {
    return ListView.builder(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: AppSizes.lg),
      itemCount: categories.length,
      itemBuilder: (context, index) {
        final cat = categories[index];
        final isSelected = selectedId == cat.id;
        return Padding(
          padding: const EdgeInsets.only(right: AppSizes.sm),
          child: FilterChip(
            label: Text(cat.name),
            selected: isSelected,
            onSelected: (_) => ref.read(_businessListProvider.notifier).setCategory(cat.id),
            selectedColor: AppColors.primary.withValues(alpha: 0.15),
            checkmarkColor: AppColors.primary,
            labelStyle: TextStyle(
              color: isSelected
                  ? AppColors.primary
                  : Theme.of(context).brightness == Brightness.dark
                      ? AppColors.neutral200
                      : AppColors.neutral800,
              fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
            ),
          ),
        );
      },
    );
  }

  Widget _buildCityFilter(List<CityModel> cities, int? selectedId) {
    return DropdownButtonFormField<int>(
      value: selectedId,
      decoration: InputDecoration(
        labelText: 'İl',
        isDense: true,
        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(AppSizes.radiusSM)),
      ),
      items: [
        const DropdownMenuItem(value: null, child: Text('Tüm İller')),
        ...cities.map((c) => DropdownMenuItem(value: c.id, child: Text(c.name))),
      ],
      onChanged: (v) => ref.read(_businessListProvider.notifier).setCity(v),
      isExpanded: true,
    );
  }

  Widget _buildDistrictFilter(List<DistrictModel> districts, int? selectedId) {
    return DropdownButtonFormField<int>(
      value: selectedId,
      decoration: InputDecoration(
        labelText: 'İlçe',
        isDense: true,
        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(AppSizes.radiusSM)),
      ),
      items: [
        const DropdownMenuItem(value: null, child: Text('Tüm İlçeler')),
        ...districts.map((d) => DropdownMenuItem(value: d.id, child: Text(d.name))),
      ],
      onChanged: (v) => ref.read(_businessListProvider.notifier).setDistrict(v),
      isExpanded: true,
    );
  }
}

class _BusinessCard extends StatelessWidget {
  final BusinessModel business;
  final VoidCallback onTap;

  const _BusinessCard({required this.business, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSizes.md),
      child: AppCard(
        onTap: onTap,
        child: Row(
          children: [
            Container(
              width: 52,
              height: 52,
              decoration: BoxDecoration(
                color: AppColors.primary.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(AppSizes.radiusMD),
              ),
              child: Center(
                child: Text(
                  business.businessName.isNotEmpty ? business.businessName[0].toUpperCase() : '?',
                  style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w700, color: AppColors.primary),
                ),
              ),
            ),
            const SizedBox(width: AppSizes.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    business.businessName,
                    style: context.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  if (business.categoryName != null) ...[
                    const SizedBox(height: 2),
                    Text(
                      business.categoryName!,
                      style: context.textTheme.bodySmall?.copyWith(
                        color: AppColors.primary,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                  if (business.cityName != null) ...[
                    const SizedBox(height: 2),
                    Row(
                      children: [
                        Icon(Icons.location_on_outlined, size: 12,
                            color: context.colorScheme.onSurface.withValues(alpha: 0.5)),
                        const SizedBox(width: 3),
                        Expanded(
                          child: Text(
                            '${business.districtName ?? ''} / ${business.cityName}',
                            style: context.textTheme.bodySmall?.copyWith(
                              color: context.colorScheme.onSurface.withValues(alpha: 0.5),
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                  ],
                  if (business.serviceCount > 0) ...[
                    const SizedBox(height: 2),
                    Text(
                      '${business.serviceCount} hizmet',
                      style: context.textTheme.bodySmall?.copyWith(
                        color: AppColors.success,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            Icon(
              Icons.arrow_forward_ios_rounded,
              size: 16,
              color: context.colorScheme.onSurface.withValues(alpha: 0.3),
            ),
          ],
        ),
      ),
    );
  }
}
