class UpcomingAppointment {
  final String id;
  final String customerName;
  final String serviceName;
  final String staffName;
  final DateTime appointmentDate;
  final String startTime;
  final String endTime;
  final String status;
  final double price;

  UpcomingAppointment({
    required this.id,
    required this.customerName,
    required this.serviceName,
    required this.staffName,
    required this.appointmentDate,
    required this.startTime,
    required this.endTime,
    required this.status,
    required this.price,
  });

  factory UpcomingAppointment.fromJson(Map<String, dynamic> json) {
    return UpcomingAppointment(
      id: json['id'].toString(),
      customerName: json['customer_name'] ?? '',
      serviceName: json['service_name'] ?? '',
      staffName: json['staff_name'] ?? '',
      appointmentDate: DateTime.tryParse(json['appointment_date']?.toString() ?? '') ?? DateTime.now(),
      startTime: json['start_time'] ?? '',
      endTime: json['end_time'] ?? '',
      status: json['status'] ?? 'pending',
      price: _toDouble(json['price']),
    );
  }

  static double _toDouble(dynamic value) {
    if (value == null) return 0.0;
    if (value is num) return value.toDouble();
    if (value is String) return double.tryParse(value) ?? 0.0;
    return 0.0;
  }
}
