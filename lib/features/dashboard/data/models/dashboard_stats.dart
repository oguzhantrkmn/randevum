class DashboardStats {
  final int todayAppointments;
  final int completedAppointments;
  final int pendingAppointments;
  final int cancelledAppointments;
  final int noShowCount;
  final double dailyRevenue;
  final double monthlyRevenue;
  final double weeklyRevenue;

  DashboardStats({
    this.todayAppointments = 0,
    this.completedAppointments = 0,
    this.pendingAppointments = 0,
    this.cancelledAppointments = 0,
    this.noShowCount = 0,
    this.dailyRevenue = 0.0,
    this.monthlyRevenue = 0.0,
    this.weeklyRevenue = 0.0,
  });

  factory DashboardStats.fromJson(Map<String, dynamic> json) {
    return DashboardStats(
      todayAppointments: _toInt(json['today_appointments']),
      completedAppointments: _toInt(json['completed_appointments']),
      pendingAppointments: _toInt(json['pending_appointments']),
      cancelledAppointments: _toInt(json['cancelled_appointments']),
      noShowCount: _toInt(json['no_show_count']),
      dailyRevenue: _toDouble(json['daily_revenue']),
      monthlyRevenue: _toDouble(json['monthly_revenue']),
      weeklyRevenue: _toDouble(json['weekly_revenue']),
    );
  }

  static double _toDouble(dynamic value) {
    if (value == null) return 0.0;
    if (value is num) return value.toDouble();
    if (value is String) return double.tryParse(value) ?? 0.0;
    return 0.0;
  }

  static int _toInt(dynamic value) {
    if (value == null) return 0;
    if (value is int) return value;
    if (value is num) return value.toInt();
    if (value is String) return int.tryParse(value) ?? 0;
    return 0;
  }
}
