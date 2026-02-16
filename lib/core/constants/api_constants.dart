class ApiConstants {
  ApiConstants._();

  static const String baseUrl = 'http://192.168.1.14:3000/api/v1';

  // Auth
  static const String login = '/auth/login';
  static const String registerCustomer = '/auth/register/customer';
  static const String registerBusiness = '/auth/register/business';
  static const String refreshToken = '/auth/refresh';
  static const String logout = '/auth/logout';

  // Public
  static const String categories = '/categories';
  static const String cities = '/cities';
  static String districts(int cityId) => '/cities/$cityId/districts';
  static const String businesses = '/businesses';
  static String businessDetail(String id) => '/businesses/$id';

  // Tenant
  static const String tenant = '/tenant';
  static const String tenantProfile = '/tenant/profile';

  // Services
  static const String services = '/services';

  // Staff
  static const String staff = '/staff';

  // Customers
  static const String customers = '/customers';

  // Appointments
  static const String appointments = '/appointments';
  static const String appointmentCalendar = '/appointments/calendar';

  // Customer Appointments
  static const String bookAppointment = '/customer/book';
  static const String myAppointments = '/customer/my-appointments';
  static const String availableSlots = '/customer/available-slots';

  // Payments
  static const String payments = '/payments';
  static const String paymentIntent = '/payments/create-intent';

  // Dashboard
  static const String dashboard = '/dashboard';
  static const String dashboardStats = '/dashboard/stats';
  static const String dashboardRevenue = '/dashboard/revenue';

  // Working Hours
  static const String workingHours = '/working-hours';

  // Admin
  static const String adminStats = '/admin/stats';
  static const String adminTenants = '/admin/tenants';
  static const String adminUsers = '/admin/users';
  static const String adminCategories = '/admin/categories';

  // Upload
  static const String uploadAvatar = '/upload/avatar';
  static const String uploadBusinessPhoto = '/upload/business-photo';
  static const String businessPhotos = '/upload/business-photos';

  // Base URL for static files
  static String get uploadsBaseUrl => baseUrl.replaceAll('/api/v1', '');

  // Pagination defaults
  static const int defaultPage = 1;
  static const int defaultLimit = 20;
}
