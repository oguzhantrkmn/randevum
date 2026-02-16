import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_sizes.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/utils/validators.dart';
import '../../../../core/utils/extensions.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../../../common/data/models/city_model.dart';
import '../../../common/data/models/district_model.dart';
import '../../../common/presentation/providers/location_provider.dart';
import '../providers/auth_provider.dart';

class RegisterCustomerScreen extends ConsumerStatefulWidget {
  const RegisterCustomerScreen({super.key});

  @override
  ConsumerState<RegisterCustomerScreen> createState() => _RegisterCustomerScreenState();
}

class _RegisterCustomerScreenState extends ConsumerState<RegisterCustomerScreen> {
  final _formKey = GlobalKey<FormState>();
  final _fullNameController = TextEditingController();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  bool _obscurePassword = true;
  bool _obscureConfirm = true;
  int? _selectedCityId;
  int? _selectedDistrictId;

  @override
  void dispose() {
    _fullNameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  Future<void> _handleRegister() async {
    if (!_formKey.currentState!.validate()) return;

    final success = await ref.read(authProvider.notifier).registerCustomer(
          fullName: _fullNameController.text.trim(),
          email: _emailController.text.trim(),
          password: _passwordController.text,
          phone: _phoneController.text.trim(),
          cityId: _selectedCityId,
          districtId: _selectedDistrictId,
        );

    if (mounted) {
      if (success) {
        context.go('/explore');
      } else {
        final error = ref.read(authProvider).error;
        context.showSnackBar(error ?? 'Kayıt başarısız', isError: true);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authProvider);
    final citiesAsync = ref.watch(citiesProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text(AppStrings.registerAsCustomer),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () => context.go('/register'),
        ),
      ),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(AppSizes.lg),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 400),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Container(
                      width: 64,
                      height: 64,
                      decoration: BoxDecoration(
                        color: AppColors.info.withValues(alpha: 0.15),
                        borderRadius: BorderRadius.circular(AppSizes.radiusLG),
                      ),
                      child: const Icon(
                        Icons.person_rounded,
                        color: AppColors.info,
                        size: 32,
                      ),
                    ).animate().fadeIn(duration: 400.ms),
                    const SizedBox(height: AppSizes.md),
                    Text(
                      'Müşteri Hesabı Oluşturun',
                      style: context.textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ).animate().fadeIn(delay: 100.ms, duration: 300.ms),
                    const SizedBox(height: AppSizes.xs),
                    Text(
                      'İşletmeleri keşfedin ve kolayca randevu alın',
                      style: context.textTheme.bodyMedium?.copyWith(
                        color: context.colorScheme.onSurface.withValues(alpha: 0.6),
                      ),
                    ).animate().fadeIn(delay: 150.ms, duration: 300.ms),
                    const SizedBox(height: AppSizes.xl),

                    AppTextField(
                      controller: _fullNameController,
                      label: AppStrings.fullName,
                      hint: 'Ad Soyad',
                      prefixIcon: Icons.person_outline,
                      textInputAction: TextInputAction.next,
                      validator: (v) => Validators.required(v, 'Ad soyad'),
                    ).animate().fadeIn(delay: 200.ms, duration: 300.ms),
                    const SizedBox(height: AppSizes.md),

                    AppTextField(
                      controller: _emailController,
                      label: AppStrings.email,
                      hint: 'ornek@email.com',
                      prefixIcon: Icons.email_outlined,
                      keyboardType: TextInputType.emailAddress,
                      textInputAction: TextInputAction.next,
                      validator: Validators.email,
                    ).animate().fadeIn(delay: 250.ms, duration: 300.ms),
                    const SizedBox(height: AppSizes.md),

                    AppTextField(
                      controller: _phoneController,
                      label: AppStrings.phone,
                      hint: '05XX XXX XX XX',
                      prefixIcon: Icons.phone_outlined,
                      keyboardType: TextInputType.phone,
                      textInputAction: TextInputAction.next,
                      validator: Validators.phone,
                    ).animate().fadeIn(delay: 300.ms, duration: 300.ms),
                    const SizedBox(height: AppSizes.md),

                    // City Dropdown
                    citiesAsync.when(
                      data: (cities) => _buildCityDropdown(cities),
                      loading: () => const LinearProgressIndicator(),
                      error: (_, __) => const Text('İller yüklenemedi'),
                    ),
                    const SizedBox(height: AppSizes.md),

                    // District Dropdown
                    if (_selectedCityId != null)
                      Consumer(
                        builder: (context, ref, _) {
                          final districtsAsync = ref.watch(districtsProvider(_selectedCityId!));
                          return districtsAsync.when(
                            data: (districts) => _buildDistrictDropdown(districts),
                            loading: () => const LinearProgressIndicator(),
                            error: (_, __) => const Text('İlçeler yüklenemedi'),
                          );
                        },
                      ),
                    if (_selectedCityId != null) const SizedBox(height: AppSizes.md),

                    AppTextField(
                      controller: _passwordController,
                      label: AppStrings.password,
                      hint: 'En az 6 karakter',
                      prefixIcon: Icons.lock_outline,
                      obscureText: _obscurePassword,
                      textInputAction: TextInputAction.next,
                      validator: Validators.password,
                      suffix: IconButton(
                        icon: Icon(
                          _obscurePassword ? Icons.visibility_off_outlined : Icons.visibility_outlined,
                          size: 20,
                        ),
                        onPressed: () => setState(() => _obscurePassword = !_obscurePassword),
                      ),
                    ).animate().fadeIn(delay: 350.ms, duration: 300.ms),
                    const SizedBox(height: AppSizes.md),

                    AppTextField(
                      controller: _confirmPasswordController,
                      label: AppStrings.confirmPassword,
                      hint: 'Şifreyi tekrar girin',
                      prefixIcon: Icons.lock_outline,
                      obscureText: _obscureConfirm,
                      textInputAction: TextInputAction.done,
                      onSubmitted: (_) => _handleRegister(),
                      validator: (v) => Validators.confirmPassword(v, _passwordController.text),
                      suffix: IconButton(
                        icon: Icon(
                          _obscureConfirm ? Icons.visibility_off_outlined : Icons.visibility_outlined,
                          size: 20,
                        ),
                        onPressed: () => setState(() => _obscureConfirm = !_obscureConfirm),
                      ),
                    ).animate().fadeIn(delay: 400.ms, duration: 300.ms),
                    const SizedBox(height: AppSizes.xl),

                    AppButton(
                      text: AppStrings.register,
                      onPressed: _handleRegister,
                      isLoading: authState.isLoading,
                    ).animate().fadeIn(delay: 450.ms, duration: 400.ms),
                    const SizedBox(height: AppSizes.md),

                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(AppStrings.hasAccount, style: context.textTheme.bodyMedium),
                        TextButton(
                          onPressed: () => context.go('/login'),
                          child: Text(
                            AppStrings.login,
                            style: TextStyle(fontWeight: FontWeight.w700, color: context.colorScheme.primary),
                          ),
                        ),
                      ],
                    ).animate().fadeIn(delay: 500.ms, duration: 300.ms),
                    const SizedBox(height: AppSizes.lg),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildCityDropdown(List<CityModel> cities) {
    return DropdownButtonFormField<int>(
      value: _selectedCityId,
      decoration: InputDecoration(
        labelText: AppStrings.selectCity,
        prefixIcon: const Icon(Icons.location_city_outlined),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(AppSizes.radiusMD)),
      ),
      items: cities.map((city) {
        return DropdownMenuItem(value: city.id, child: Text(city.name));
      }).toList(),
      onChanged: (value) {
        setState(() {
          _selectedCityId = value;
          _selectedDistrictId = null;
        });
      },
      isExpanded: true,
    );
  }

  Widget _buildDistrictDropdown(List<DistrictModel> districts) {
    return DropdownButtonFormField<int>(
      value: _selectedDistrictId,
      decoration: InputDecoration(
        labelText: AppStrings.selectDistrict,
        prefixIcon: const Icon(Icons.location_on_outlined),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(AppSizes.radiusMD)),
      ),
      items: districts.map((district) {
        return DropdownMenuItem(value: district.id, child: Text(district.name));
      }).toList(),
      onChanged: (value) {
        setState(() => _selectedDistrictId = value);
      },
      isExpanded: true,
    );
  }
}
