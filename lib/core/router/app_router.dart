import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../features/auth/presentation/screens/login_screen.dart';
import '../../features/auth/presentation/screens/register_screen.dart';
import '../../features/auth/presentation/screens/register_customer_screen.dart';
import '../../features/auth/presentation/screens/register_business_screen.dart';
import '../../features/splash/splash_screen.dart';

// Business Owner Shell
import '../../features/shell/app_shell.dart';
import '../../features/dashboard/presentation/screens/dashboard_screen.dart';
import '../../features/appointments/presentation/screens/appointments_screen.dart';
import '../../features/appointments/presentation/screens/appointment_detail_screen.dart';
import '../../features/appointments/presentation/screens/create_appointment_screen.dart';
import '../../features/customers/presentation/screens/customers_screen.dart';
import '../../features/customers/presentation/screens/customer_detail_screen.dart';
import '../../features/customers/presentation/screens/create_customer_screen.dart';
import '../../features/services/presentation/screens/services_screen.dart';
import '../../features/services/presentation/screens/create_service_screen.dart';
import '../../features/settings/presentation/screens/settings_screen.dart';
import '../../features/settings/presentation/screens/business_info_screen.dart';
import '../../features/settings/presentation/screens/working_hours_screen.dart';
import '../../features/settings/presentation/screens/staff_management_screen.dart';

// Customer Shell
import '../../features/customer_home/presentation/screens/customer_shell.dart';
import '../../features/customer_home/presentation/screens/explore_screen.dart';
import '../../features/customer_home/presentation/screens/business_detail_screen.dart';
import '../../features/customer_home/presentation/screens/customer_booking_screen.dart';
import '../../features/customer_home/presentation/screens/my_appointments_screen.dart';
import '../../features/customer_home/presentation/screens/customer_profile_screen.dart';

// Admin Shell
import '../../features/admin/presentation/screens/admin_shell.dart';
import '../../features/admin/presentation/screens/admin_dashboard_screen.dart';
import '../../features/admin/presentation/screens/admin_tenants_screen.dart';
import '../../features/admin/presentation/screens/admin_users_screen.dart';
import '../../features/admin/presentation/screens/admin_categories_screen.dart';
import '../../features/admin/presentation/screens/admin_settings_screen.dart';

final _rootNavigatorKey = GlobalKey<NavigatorState>();
final _businessShellKey = GlobalKey<NavigatorState>();
final _customerShellKey = GlobalKey<NavigatorState>();
final _adminShellKey = GlobalKey<NavigatorState>();

final routerProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    navigatorKey: _rootNavigatorKey,
    initialLocation: '/splash',
    routes: [
      // Auth routes
      GoRoute(
        path: '/splash',
        builder: (context, state) => const SplashScreen(),
      ),
      GoRoute(
        path: '/login',
        builder: (context, state) => const LoginScreen(),
      ),
      GoRoute(
        path: '/register',
        builder: (context, state) => const RegisterScreen(),
        routes: [
          GoRoute(
            path: 'customer',
            builder: (context, state) => const RegisterCustomerScreen(),
          ),
          GoRoute(
            path: 'business',
            builder: (context, state) => const RegisterBusinessScreen(),
          ),
        ],
      ),

      // ==============================
      // Business Owner / Staff Shell
      // ==============================
      ShellRoute(
        navigatorKey: _businessShellKey,
        builder: (context, state, child) => AppShell(child: child),
        routes: [
          GoRoute(
            path: '/dashboard',
            pageBuilder: (context, state) => const NoTransitionPage(child: DashboardScreen()),
          ),
          GoRoute(
            path: '/appointments',
            pageBuilder: (context, state) => const NoTransitionPage(child: AppointmentsScreen()),
            routes: [
              GoRoute(
                path: 'create',
                parentNavigatorKey: _rootNavigatorKey,
                builder: (context, state) => const CreateAppointmentScreen(),
              ),
              GoRoute(
                path: ':id',
                parentNavigatorKey: _rootNavigatorKey,
                builder: (context, state) {
                  final id = state.pathParameters['id']!;
                  return AppointmentDetailScreen(appointmentId: id);
                },
              ),
            ],
          ),
          GoRoute(
            path: '/customers',
            pageBuilder: (context, state) => const NoTransitionPage(child: CustomersScreen()),
            routes: [
              GoRoute(
                path: 'create',
                parentNavigatorKey: _rootNavigatorKey,
                builder: (context, state) => const CreateCustomerScreen(),
              ),
              GoRoute(
                path: ':id',
                parentNavigatorKey: _rootNavigatorKey,
                builder: (context, state) {
                  final id = state.pathParameters['id']!;
                  return CustomerDetailScreen(customerId: id);
                },
              ),
            ],
          ),
          GoRoute(
            path: '/services',
            pageBuilder: (context, state) => const NoTransitionPage(child: ServicesScreen()),
            routes: [
              GoRoute(
                path: 'create',
                parentNavigatorKey: _rootNavigatorKey,
                builder: (context, state) => const CreateServiceScreen(),
              ),
            ],
          ),
          GoRoute(
            path: '/settings',
            pageBuilder: (context, state) => const NoTransitionPage(child: SettingsScreen()),
            routes: [
              GoRoute(
                path: 'business-info',
                parentNavigatorKey: _rootNavigatorKey,
                builder: (context, state) => const BusinessInfoScreen(),
              ),
              GoRoute(
                path: 'working-hours',
                parentNavigatorKey: _rootNavigatorKey,
                builder: (context, state) => const WorkingHoursScreen(),
              ),
              GoRoute(
                path: 'staff',
                parentNavigatorKey: _rootNavigatorKey,
                builder: (context, state) => const StaffManagementScreen(),
              ),
            ],
          ),
        ],
      ),

      // ==============================
      // Customer Shell
      // ==============================
      ShellRoute(
        navigatorKey: _customerShellKey,
        builder: (context, state, child) => CustomerShell(child: child),
        routes: [
          GoRoute(
            path: '/explore',
            pageBuilder: (context, state) => const NoTransitionPage(child: ExploreScreen()),
            routes: [
              GoRoute(
                path: 'business/:id',
                parentNavigatorKey: _rootNavigatorKey,
                builder: (context, state) {
                  final id = state.pathParameters['id']!;
                  return BusinessDetailScreen(businessId: id);
                },
                routes: [
                  GoRoute(
                    path: 'book',
                    parentNavigatorKey: _rootNavigatorKey,
                    builder: (context, state) {
                      final id = state.pathParameters['id']!;
                      return CustomerBookingScreen(businessId: id);
                    },
                  ),
                ],
              ),
            ],
          ),
          GoRoute(
            path: '/my-appointments',
            pageBuilder: (context, state) => const NoTransitionPage(child: MyAppointmentsScreen()),
          ),
          GoRoute(
            path: '/profile',
            pageBuilder: (context, state) => const NoTransitionPage(child: CustomerProfileScreen()),
          ),
        ],
      ),

      // ==============================
      // Admin Shell
      // ==============================
      ShellRoute(
        navigatorKey: _adminShellKey,
        builder: (context, state, child) => AdminShell(child: child),
        routes: [
          GoRoute(
            path: '/admin/dashboard',
            pageBuilder: (context, state) => const NoTransitionPage(child: AdminDashboardScreen()),
          ),
          GoRoute(
            path: '/admin/tenants',
            pageBuilder: (context, state) => const NoTransitionPage(child: AdminTenantsScreen()),
          ),
          GoRoute(
            path: '/admin/users',
            pageBuilder: (context, state) => const NoTransitionPage(child: AdminUsersScreen()),
          ),
          GoRoute(
            path: '/admin/categories',
            pageBuilder: (context, state) => const NoTransitionPage(child: AdminCategoriesScreen()),
          ),
          GoRoute(
            path: '/admin/settings',
            pageBuilder: (context, state) => const NoTransitionPage(child: AdminSettingsScreen()),
          ),
        ],
      ),
    ],
  );
});

/// Returns the initial route based on user role
String getHomeRouteForRole(String? role) {
  switch (role) {
    case 'super_admin':
      return '/admin/dashboard';
    case 'business_owner':
    case 'admin':
    case 'staff':
      return '/dashboard';
    case 'customer':
      return '/explore';
    default:
      return '/login';
  }
}
