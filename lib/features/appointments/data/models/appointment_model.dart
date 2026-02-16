class AppointmentModel {
  final String id;
  final String tenantId;
  final String customerId;
  final String customerName;
  final String? customerPhone;
  final String serviceId;
  final String serviceName;
  final String staffId;
  final String staffName;
  final DateTime appointmentDate;
  final String startTime;
  final String endTime;
  final String status; // pending, confirmed, completed, cancelled, no-show
  final double price;
  final String? notes;
  final bool isPaid;
  final DateTime createdAt;

  AppointmentModel({
    required this.id,
    required this.tenantId,
    required this.customerId,
    required this.customerName,
    this.customerPhone,
    required this.serviceId,
    required this.serviceName,
    required this.staffId,
    required this.staffName,
    required this.appointmentDate,
    required this.startTime,
    required this.endTime,
    required this.status,
    required this.price,
    this.notes,
    this.isPaid = false,
    required this.createdAt,
  });

  factory AppointmentModel.fromJson(Map<String, dynamic> json) {
    return AppointmentModel(
      id: json['id'].toString(),
      tenantId: json['tenant_id'].toString(),
      customerId: json['customer_id']?.toString() ?? '',
      customerName: json['customer_name'] ?? '',
      customerPhone: json['customer_phone'],
      serviceId: json['service_id']?.toString() ?? '',
      serviceName: json['service_name'] ?? '',
      staffId: json['staff_id']?.toString() ?? '',
      staffName: json['staff_name'] ?? '',
      appointmentDate: DateTime.tryParse(json['appointment_date']?.toString() ?? '') ?? DateTime.now(),
      startTime: json['start_time'] ?? '',
      endTime: json['end_time'] ?? '',
      status: json['status'] ?? 'pending',
      price: _toDouble(json['price']),
      notes: json['notes'],
      isPaid: json['is_paid'] == true || json['is_paid'] == 1,
      createdAt: DateTime.tryParse(json['created_at']?.toString() ?? '') ?? DateTime.now(),
    );
  }

  static double _toDouble(dynamic value) {
    if (value == null) return 0.0;
    if (value is num) return value.toDouble();
    if (value is String) return double.tryParse(value) ?? 0.0;
    return 0.0;
  }

  Map<String, dynamic> toCreateJson() {
    return {
      'customer_id': customerId,
      'service_id': serviceId,
      'staff_id': staffId,
      'appointment_date': appointmentDate.toIso8601String().split('T')[0],
      'start_time': startTime,
      'notes': notes,
    };
  }
}
