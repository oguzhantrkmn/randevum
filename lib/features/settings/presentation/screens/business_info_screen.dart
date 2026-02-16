import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geolocator/geolocator.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/api_constants.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_sizes.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/network/api_client.dart';
import '../../../../core/utils/extensions.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../../../../core/widgets/avatar_picker.dart';

class BusinessInfoScreen extends ConsumerStatefulWidget {
  const BusinessInfoScreen({super.key});

  @override
  ConsumerState<BusinessInfoScreen> createState() => _BusinessInfoScreenState();
}

class _BusinessInfoScreenState extends ConsumerState<BusinessInfoScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _addressController = TextEditingController();
  final _descriptionController = TextEditingController();
  bool _isLoading = false;
  bool _isUploadingPhoto = false;
  bool _isGettingLocation = false;
  List<Map<String, dynamic>> _photos = [];
  double? _latitude;
  double? _longitude;

  @override
  void initState() {
    super.initState();
    _loadBusinessInfo();
    _loadPhotos();
  }

  Future<void> _loadBusinessInfo() async {
    try {
      final response = await ref.read(apiClientProvider).get(ApiConstants.tenantProfile);
      final data = response.data['data'];
      if (data != null) {
        _nameController.text = data['business_name'] ?? '';
        _phoneController.text = data['phone'] ?? '';
        _addressController.text = data['address'] ?? '';
        _descriptionController.text = data['description'] ?? '';
        if (data['latitude'] != null && data['longitude'] != null) {
          _latitude = double.tryParse(data['latitude'].toString());
          _longitude = double.tryParse(data['longitude'].toString());
          if (mounted) setState(() {});
        }
      }
    } catch (_) {}
  }

  Future<void> _loadPhotos() async {
    try {
      final response = await ref.read(apiClientProvider).get(ApiConstants.businessPhotos);
      final list = response.data['data'] as List;
      setState(() {
        _photos = list.map((e) => Map<String, dynamic>.from(e)).toList();
      });
    } catch (_) {}
  }

  Future<void> _addPhoto() async {
    if (_photos.length >= 10) {
      context.showSnackBar('En fazla 10 fotoğraf ekleyebilirsiniz', isError: true);
      return;
    }

    final file = await AvatarPicker.showImageSourceDialog(context);
    if (file == null) return;

    setState(() => _isUploadingPhoto = true);
    try {
      final apiClient = ref.read(apiClientProvider);
      final response = await apiClient.uploadFile(
        ApiConstants.uploadBusinessPhoto,
        filePath: file.path,
        fieldName: 'photo',
      );
      final data = response.data['data'];
      setState(() {
        _photos.add({'id': data['id'], 'photo_url': data['photo_url']});
      });
      if (mounted) context.showSuccessSnackBar('Fotoğraf eklendi');
    } catch (e) {
      if (mounted) context.showSnackBar('Fotoğraf yüklenemedi', isError: true);
    } finally {
      if (mounted) setState(() => _isUploadingPhoto = false);
    }
  }

  Future<void> _deletePhoto(String id, int index) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Fotoğrafı Sil'),
        content: const Text('Bu fotoğrafı silmek istediğinize emin misiniz?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text(AppStrings.cancel)),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Sil', style: TextStyle(color: AppColors.error)),
          ),
        ],
      ),
    );
    if (confirmed != true) return;

    try {
      await ref.read(apiClientProvider).delete('${ApiConstants.uploadBusinessPhoto}/$id');
      setState(() => _photos.removeAt(index));
      if (mounted) context.showSuccessSnackBar('Fotoğraf silindi');
    } catch (e) {
      if (mounted) context.showSnackBar('Fotoğraf silinemedi', isError: true);
    }
  }

  Future<void> _getCurrentLocation() async {
    setState(() => _isGettingLocation = true);
    try {
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        if (mounted) context.showSnackBar('Konum servisleri kapalı. Lütfen açın.', isError: true);
        return;
      }

      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
          if (mounted) context.showSnackBar('Konum izni verilmedi', isError: true);
          return;
        }
      }
      if (permission == LocationPermission.deniedForever) {
        if (mounted) context.showSnackBar('Konum izni kalıcı olarak reddedildi. Ayarlardan açın.', isError: true);
        return;
      }

      final position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(accuracy: LocationAccuracy.high),
      );
      setState(() {
        _latitude = position.latitude;
        _longitude = position.longitude;
      });
      if (mounted) context.showSuccessSnackBar('Konum alındı');
    } catch (e) {
      if (mounted) context.showSnackBar('Konum alınamadı: $e', isError: true);
    } finally {
      if (mounted) setState(() => _isGettingLocation = false);
    }
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isLoading = true);
    try {
      final data = <String, dynamic>{
        'business_name': _nameController.text.trim(),
        'phone': _phoneController.text.trim(),
        'address': _addressController.text.trim(),
        'description': _descriptionController.text.trim(),
      };
      if (_latitude != null) data['latitude'] = _latitude;
      if (_longitude != null) data['longitude'] = _longitude;
      await ref.read(apiClientProvider).put(ApiConstants.tenantProfile, data: data);
      if (mounted) context.showSuccessSnackBar('Bilgiler güncellendi');
    } catch (e) {
      if (mounted) context.showSnackBar('Hata: $e', isError: true);
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _addressController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  String _fullUrl(String url) {
    if (url.startsWith('http')) return url;
    return '${ApiConstants.uploadsBaseUrl}$url';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(AppStrings.businessInfo),
        leading: IconButton(icon: const Icon(Icons.arrow_back), onPressed: () => context.pop()),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(AppSizes.lg),
          children: [
            // Business Photos Section
            Text(
              'İşletme Fotoğrafları',
              style: context.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: AppSizes.xs),
            Text(
              '${_photos.length}/10 fotoğraf',
              style: context.textTheme.bodySmall?.copyWith(color: AppColors.neutral500),
            ),
            const SizedBox(height: AppSizes.sm),
            SizedBox(
              height: 120,
              child: ListView(
                scrollDirection: Axis.horizontal,
                children: [
                  // Add photo button
                  GestureDetector(
                    onTap: _isUploadingPhoto ? null : _addPhoto,
                    child: Container(
                      width: 120,
                      height: 120,
                      margin: const EdgeInsets.only(right: AppSizes.sm),
                      decoration: BoxDecoration(
                        color: AppColors.primary.withValues(alpha: 0.08),
                        borderRadius: BorderRadius.circular(AppSizes.radiusMD),
                        border: Border.all(
                          color: AppColors.primary.withValues(alpha: 0.3),
                          width: 1.5,
                          strokeAlign: BorderSide.strokeAlignCenter,
                        ),
                      ),
                      child: _isUploadingPhoto
                          ? const Center(child: CircularProgressIndicator(strokeWidth: 2))
                          : const Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(Icons.add_photo_alternate_rounded, size: 32, color: AppColors.primary),
                                SizedBox(height: 4),
                                Text(
                                  'Ekle',
                                  style: TextStyle(color: AppColors.primary, fontWeight: FontWeight.w600, fontSize: 12),
                                ),
                              ],
                            ),
                    ),
                  ),
                  // Photo list
                  ..._photos.asMap().entries.map((entry) {
                    final photo = entry.value;
                    return Container(
                      width: 120,
                      height: 120,
                      margin: const EdgeInsets.only(right: AppSizes.sm),
                      child: Stack(
                        children: [
                          ClipRRect(
                            borderRadius: BorderRadius.circular(AppSizes.radiusMD),
                            child: CachedNetworkImage(
                              imageUrl: _fullUrl(photo['photo_url']),
                              width: 120,
                              height: 120,
                              fit: BoxFit.cover,
                              placeholder: (_, __) => Container(
                                color: AppColors.neutral200,
                                child: const Center(child: CircularProgressIndicator(strokeWidth: 2)),
                              ),
                              errorWidget: (_, __, ___) => Container(
                                color: AppColors.neutral200,
                                child: const Icon(Icons.broken_image_outlined, color: AppColors.neutral400),
                              ),
                            ),
                          ),
                          Positioned(
                            top: 4,
                            right: 4,
                            child: GestureDetector(
                              onTap: () => _deletePhoto(photo['id'], entry.key),
                              child: Container(
                                padding: const EdgeInsets.all(4),
                                decoration: const BoxDecoration(
                                  color: Colors.black54,
                                  shape: BoxShape.circle,
                                ),
                                child: const Icon(Icons.close, size: 16, color: Colors.white),
                              ),
                            ),
                          ),
                        ],
                      ),
                    );
                  }),
                ],
              ),
            ),
            const SizedBox(height: AppSizes.lg),
            const Divider(),
            const SizedBox(height: AppSizes.md),

            // Form Fields
            AppTextField(
              controller: _nameController,
              label: AppStrings.businessName,
              hint: 'İşletme adı',
              prefixIcon: Icons.store_outlined,
            ),
            const SizedBox(height: AppSizes.md),
            AppTextField(
              controller: _phoneController,
              label: AppStrings.phone,
              hint: '05XX XXX XX XX',
              prefixIcon: Icons.phone_outlined,
              keyboardType: TextInputType.phone,
            ),
            const SizedBox(height: AppSizes.md),
            AppTextField(
              controller: _addressController,
              label: 'Adres',
              hint: 'İşletme adresi',
              prefixIcon: Icons.location_on_outlined,
              maxLines: 2,
            ),
            const SizedBox(height: AppSizes.md),
            AppTextField(
              controller: _descriptionController,
              label: 'Açıklama',
              hint: 'İşletme açıklaması',
              prefixIcon: Icons.description_outlined,
              maxLines: 3,
            ),
            const SizedBox(height: AppSizes.lg),
            const Divider(),
            const SizedBox(height: AppSizes.md),

            // Location Section
            Text(
              'İşletme Konumu',
              style: context.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: AppSizes.sm),
            if (_latitude != null && _longitude != null)
              Container(
                padding: const EdgeInsets.all(AppSizes.md),
                decoration: BoxDecoration(
                  color: AppColors.success.withValues(alpha: 0.08),
                  borderRadius: BorderRadius.circular(AppSizes.radiusMD),
                  border: Border.all(color: AppColors.success.withValues(alpha: 0.3)),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.location_on, color: AppColors.success, size: 20),
                    const SizedBox(width: AppSizes.sm),
                    Expanded(
                      child: Text(
                        'Konum: ${_latitude!.toStringAsFixed(6)}, ${_longitude!.toStringAsFixed(6)}',
                        style: context.textTheme.bodySmall?.copyWith(color: AppColors.success),
                      ),
                    ),
                  ],
                ),
              )
            else
              Text(
                'Konum henüz belirlenmedi',
                style: context.textTheme.bodySmall?.copyWith(color: AppColors.neutral500),
              ),
            const SizedBox(height: AppSizes.sm),
            OutlinedButton.icon(
              onPressed: _isGettingLocation ? null : _getCurrentLocation,
              icon: _isGettingLocation
                  ? const SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.my_location_rounded),
              label: Text(_latitude != null ? 'Konumu Güncelle' : 'Mevcut Konumu Al'),
              style: OutlinedButton.styleFrom(
                minimumSize: const Size(double.infinity, 48),
              ),
            ),
            const SizedBox(height: AppSizes.xl),
            AppButton(
              text: AppStrings.save,
              onPressed: _save,
              isLoading: _isLoading,
            ),
          ],
        ),
      ),
    );
  }
}
