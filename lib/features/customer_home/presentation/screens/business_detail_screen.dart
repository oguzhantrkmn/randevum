import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../../core/constants/api_constants.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_sizes.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/utils/extensions.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../common/data/models/business_model.dart';
import '../../../common/data/repositories/business_repository.dart';

final _businessDetailProvider = FutureProvider.family<BusinessDetailModel, String>((ref, id) async {
  return ref.read(businessRepositoryProvider).getBusinessDetail(id);
});

class BusinessDetailScreen extends ConsumerWidget {
  final String businessId;
  const BusinessDetailScreen({super.key, required this.businessId});

  static const _dayNames = ['', 'Pazartesi', 'Salı', 'Çarşamba', 'Perşembe', 'Cuma', 'Cumartesi', 'Pazar'];

  String _fullUrl(String url) {
    if (url.startsWith('http')) return url;
    return '${ApiConstants.uploadsBaseUrl}$url';
  }

  Future<void> _openMaps(double lat, double lng) async {
    final url = Uri.parse('https://www.google.com/maps/search/?api=1&query=$lat,$lng');
    if (await canLaunchUrl(url)) {
      await launchUrl(url, mode: LaunchMode.externalApplication);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final detailAsync = ref.watch(_businessDetailProvider(businessId));

    return Scaffold(
      appBar: AppBar(title: const Text(AppStrings.businessDetail)),
      body: detailAsync.when(
        data: (detail) => _buildContent(context, ref, detail),
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(
          child: Padding(
            padding: const EdgeInsets.all(AppSizes.lg),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.error_outline, size: 48, color: AppColors.error),
                const SizedBox(height: AppSizes.md),
                Text('İşletme bilgileri yüklenemedi', style: context.textTheme.bodyLarge),
                const SizedBox(height: AppSizes.md),
                AppButton(
                  text: AppStrings.retry,
                  onPressed: () => ref.invalidate(_businessDetailProvider(businessId)),
                  isFullWidth: false,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildContent(BuildContext context, WidgetRef ref, BusinessDetailModel detail) {
    return Column(
      children: [
        Expanded(
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Photos Carousel or Header
                if (detail.photos.isNotEmpty)
                  _PhotoCarousel(photos: detail.photos, fullUrlBuilder: _fullUrl)
                else
                  _DefaultHeader(detail: detail),

                // Business Info
                Padding(
                  padding: const EdgeInsets.fromLTRB(AppSizes.lg, AppSizes.md, AppSizes.lg, 0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        detail.businessName,
                        style: context.textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w700),
                      ),
                      if (detail.categoryName != null) ...[
                        const SizedBox(height: AppSizes.xs),
                        Chip(
                          label: Text(detail.categoryName!, style: const TextStyle(color: AppColors.primary, fontSize: 12)),
                          backgroundColor: AppColors.primary.withValues(alpha: 0.1),
                          side: BorderSide.none,
                          padding: EdgeInsets.zero,
                          visualDensity: VisualDensity.compact,
                        ),
                      ],
                      if (detail.description != null && detail.description!.isNotEmpty) ...[
                        const SizedBox(height: AppSizes.sm),
                        Text(
                          detail.description!,
                          style: context.textTheme.bodyMedium?.copyWith(color: AppColors.neutral500),
                        ),
                      ],
                      const SizedBox(height: AppSizes.sm),

                      // Info Row: Location, Phone, Maps
                      Wrap(
                        spacing: AppSizes.sm,
                        runSpacing: AppSizes.sm,
                        children: [
                          if (detail.cityName != null)
                            _InfoChip(
                              icon: Icons.location_on_outlined,
                              label: '${detail.districtName ?? ''} / ${detail.cityName}',
                            ),
                          if (detail.phone != null)
                            _InfoChip(
                              icon: Icons.phone_outlined,
                              label: detail.phone!,
                            ),
                        ],
                      ),

                      // Location button
                      if (detail.hasLocation) ...[
                        const SizedBox(height: AppSizes.sm),
                        OutlinedButton.icon(
                          onPressed: () => _openMaps(detail.latitude!, detail.longitude!),
                          icon: const Icon(Icons.map_rounded, size: 18),
                          label: const Text('Google Maps\'te Aç'),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: AppColors.primary,
                            side: const BorderSide(color: AppColors.primary),
                            padding: const EdgeInsets.symmetric(horizontal: AppSizes.md, vertical: AppSizes.sm),
                          ),
                        ),
                      ],
                    ],
                  ),
                ).animate().fadeIn(duration: 400.ms),

                // Services
                Padding(
                  padding: const EdgeInsets.fromLTRB(AppSizes.lg, AppSizes.lg, AppSizes.lg, AppSizes.sm),
                  child: Row(
                    children: [
                      Text('Hizmetler', style: context.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700)),
                      const Spacer(),
                      if (detail.services.isNotEmpty)
                        Text(
                          '${detail.services.length} hizmet',
                          style: context.textTheme.bodySmall?.copyWith(color: AppColors.neutral500),
                        ),
                    ],
                  ),
                ),
                if (detail.services.isEmpty)
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: AppSizes.lg),
                    child: AppCard(
                      child: Padding(
                        padding: const EdgeInsets.all(AppSizes.lg),
                        child: Column(
                          children: [
                            Icon(Icons.design_services_outlined, size: 40,
                                color: context.colorScheme.onSurface.withValues(alpha: 0.3)),
                            const SizedBox(height: AppSizes.sm),
                            Text(
                              'Henüz hizmet eklenmemiş',
                              style: context.textTheme.bodyMedium?.copyWith(
                                color: context.colorScheme.onSurface.withValues(alpha: 0.5),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  )
                else
                  ...detail.services.asMap().entries.map((entry) {
                    final service = entry.value;
                    return Padding(
                      padding: const EdgeInsets.symmetric(horizontal: AppSizes.lg, vertical: 4),
                      child: AppCard(
                        padding: const EdgeInsets.symmetric(horizontal: AppSizes.md, vertical: AppSizes.sm),
                        child: Row(
                          children: [
                            Container(
                              width: 40,
                              height: 40,
                              decoration: BoxDecoration(
                                color: AppColors.primary.withValues(alpha: 0.1),
                                borderRadius: BorderRadius.circular(AppSizes.radiusSM),
                              ),
                              child: const Icon(Icons.design_services_outlined, size: 20, color: AppColors.primary),
                            ),
                            const SizedBox(width: AppSizes.md),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(service.name, style: const TextStyle(fontWeight: FontWeight.w600)),
                                  Text('${service.duration} dk',
                                    style: context.textTheme.bodySmall?.copyWith(
                                      color: context.colorScheme.onSurface.withValues(alpha: 0.5),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Text(
                              '${service.price.toStringAsFixed(0)} ${AppStrings.currency}',
                              style: const TextStyle(fontWeight: FontWeight.w700, color: AppColors.primary, fontSize: 16),
                            ),
                          ],
                        ),
                      ),
                    ).animate().fadeIn(delay: Duration(milliseconds: 50 * entry.key), duration: 300.ms);
                  }),

                // Working Hours
                if (detail.workingHours.isNotEmpty) ...[
                  Padding(
                    padding: const EdgeInsets.fromLTRB(AppSizes.lg, AppSizes.lg, AppSizes.lg, AppSizes.sm),
                    child: Text('Çalışma Saatleri', style: context.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700)),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: AppSizes.lg),
                    child: AppCard(
                      child: Column(
                        children: detail.workingHours.asMap().entries.map((entry) {
                          final wh = entry.value;
                          return Column(
                            children: [
                              if (entry.key > 0) const Divider(height: 1),
                              Padding(
                                padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 4),
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text(
                                      _dayNames[wh.dayOfWeek],
                                      style: context.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w500),
                                    ),
                                    Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                                      decoration: BoxDecoration(
                                        color: wh.isOpen
                                            ? AppColors.success.withValues(alpha: 0.1)
                                            : AppColors.error.withValues(alpha: 0.1),
                                        borderRadius: BorderRadius.circular(AppSizes.radiusSM),
                                      ),
                                      child: Text(
                                        wh.isOpen ? '${wh.openTime} - ${wh.closeTime}' : 'Kapalı',
                                        style: context.textTheme.bodyMedium?.copyWith(
                                          color: wh.isOpen ? AppColors.success : AppColors.error,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          );
                        }).toList(),
                      ),
                    ),
                  ),
                ],

                // Staff
                if (detail.staff.isNotEmpty) ...[
                  Padding(
                    padding: const EdgeInsets.fromLTRB(AppSizes.lg, AppSizes.lg, AppSizes.lg, AppSizes.sm),
                    child: Text('Ekip', style: context.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700)),
                  ),
                  SizedBox(
                    height: 90,
                    child: ListView.builder(
                      scrollDirection: Axis.horizontal,
                      padding: const EdgeInsets.symmetric(horizontal: AppSizes.lg),
                      itemCount: detail.staff.length,
                      itemBuilder: (context, index) {
                        final member = detail.staff[index];
                        return Padding(
                          padding: const EdgeInsets.only(right: AppSizes.md),
                          child: Column(
                            children: [
                              CircleAvatar(
                                radius: 28,
                                backgroundColor: AppColors.primary.withValues(alpha: 0.1),
                                child: Text(
                                  member.fullName.isNotEmpty ? member.fullName[0].toUpperCase() : '?',
                                  style: const TextStyle(fontWeight: FontWeight.w700, color: AppColors.primary, fontSize: 20),
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                member.fullName.split(' ').first,
                                style: context.textTheme.bodySmall?.copyWith(fontWeight: FontWeight.w500),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ],
                          ),
                        );
                      },
                    ),
                  ),
                ],

                const SizedBox(height: AppSizes.lg),
              ],
            ),
          ),
        ),

        // Bottom booking button
        Container(
          padding: const EdgeInsets.all(AppSizes.lg),
          decoration: BoxDecoration(
            color: Theme.of(context).scaffoldBackgroundColor,
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.05),
                blurRadius: 10,
                offset: const Offset(0, -4),
              ),
            ],
          ),
          child: SafeArea(
            top: false,
            child: detail.services.isNotEmpty
                ? AppButton(
                    text: AppStrings.bookAppointment,
                    onPressed: () => context.go('/explore/business/$businessId/book'),
                    icon: Icons.calendar_today_rounded,
                  )
                : Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      AppButton(
                        text: AppStrings.bookAppointment,
                        onPressed: null,
                      ),
                      const SizedBox(height: AppSizes.xs),
                      Text(
                        'Bu işletme henüz hizmet eklememiş',
                        style: context.textTheme.bodySmall?.copyWith(
                          color: AppColors.warning,
                        ),
                      ),
                    ],
                  ),
          ),
        ),
      ],
    );
  }
}

class _PhotoCarousel extends StatefulWidget {
  final List<BusinessPhotoModel> photos;
  final String Function(String) fullUrlBuilder;

  const _PhotoCarousel({required this.photos, required this.fullUrlBuilder});

  @override
  State<_PhotoCarousel> createState() => _PhotoCarouselState();
}

class _PhotoCarouselState extends State<_PhotoCarousel> {
  int _currentPage = 0;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 220,
      child: Stack(
        children: [
          PageView.builder(
            itemCount: widget.photos.length,
            onPageChanged: (i) => setState(() => _currentPage = i),
            itemBuilder: (context, index) {
              return CachedNetworkImage(
                imageUrl: widget.fullUrlBuilder(widget.photos[index].photoUrl),
                fit: BoxFit.cover,
                width: double.infinity,
                placeholder: (_, __) => Container(
                  color: AppColors.neutral200,
                  child: const Center(child: CircularProgressIndicator(strokeWidth: 2)),
                ),
                errorWidget: (_, __, ___) => Container(
                  color: AppColors.neutral200,
                  child: const Icon(Icons.broken_image_outlined, size: 40, color: AppColors.neutral400),
                ),
              );
            },
          ),
          if (widget.photos.length > 1)
            Positioned(
              bottom: 12,
              left: 0,
              right: 0,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(widget.photos.length, (i) {
                  return Container(
                    width: _currentPage == i ? 20 : 8,
                    height: 8,
                    margin: const EdgeInsets.symmetric(horizontal: 3),
                    decoration: BoxDecoration(
                      color: _currentPage == i ? AppColors.primary : Colors.white.withValues(alpha: 0.6),
                      borderRadius: BorderRadius.circular(4),
                    ),
                  );
                }),
              ),
            ),
          Positioned(
            bottom: 12,
            right: 12,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: Colors.black54,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                '${_currentPage + 1}/${widget.photos.length}',
                style: const TextStyle(color: Colors.white, fontSize: 12),
              ),
            ),
          ),
        ],
      ),
    ).animate().fadeIn(duration: 400.ms);
  }
}

class _DefaultHeader extends StatelessWidget {
  final BusinessDetailModel detail;
  const _DefaultHeader({required this.detail});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 160,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            AppColors.primary.withValues(alpha: 0.15),
            AppColors.primary.withValues(alpha: 0.03),
          ],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        ),
      ),
      child: Center(
        child: Container(
          width: 80,
          height: 80,
          decoration: BoxDecoration(
            color: AppColors.primary.withValues(alpha: 0.15),
            borderRadius: BorderRadius.circular(AppSizes.radiusLG),
          ),
          child: Center(
            child: Text(
              detail.businessName.isNotEmpty ? detail.businessName[0].toUpperCase() : '?',
              style: const TextStyle(fontSize: 36, fontWeight: FontWeight.w700, color: AppColors.primary),
            ),
          ),
        ).animate().fadeIn(duration: 400.ms).scale(begin: const Offset(0.8, 0.8), end: const Offset(1, 1)),
      ),
    );
  }
}

class _InfoChip extends StatelessWidget {
  final IconData icon;
  final String label;
  const _InfoChip({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceContainerHighest.withValues(alpha: 0.5),
        borderRadius: BorderRadius.circular(AppSizes.radiusSM),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: AppColors.neutral500),
          const SizedBox(width: 4),
          Text(label, style: context.textTheme.bodySmall?.copyWith(color: AppColors.neutral600)),
        ],
      ),
    );
  }
}
