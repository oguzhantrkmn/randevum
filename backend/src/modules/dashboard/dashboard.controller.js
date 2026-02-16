const pool = require('../../config/database');
const { asyncHandler } = require('../../utils/helpers');

const getStats = asyncHandler(async (req, res) => {
  const today = new Date().toISOString().split('T')[0];
  const firstDayOfMonth = `${today.substring(0, 7)}-01`;

  // Today's appointments count
  const [todayCount] = await pool.execute(
    'SELECT COUNT(*) as count FROM appointments WHERE tenant_id = ? AND appointment_date = ?',
    [req.user.tenantId, today]
  );

  // Completed today
  const [completedCount] = await pool.execute(
    `SELECT COUNT(*) as count FROM appointments WHERE tenant_id = ? AND appointment_date = ? AND status = 'completed'`,
    [req.user.tenantId, today]
  );

  // Pending
  const [pendingCount] = await pool.execute(
    `SELECT COUNT(*) as count FROM appointments WHERE tenant_id = ? AND appointment_date = ? AND status = 'pending'`,
    [req.user.tenantId, today]
  );

  // Cancelled
  const [cancelledCount] = await pool.execute(
    `SELECT COUNT(*) as count FROM appointments WHERE tenant_id = ? AND appointment_date = ? AND status = 'cancelled'`,
    [req.user.tenantId, today]
  );

  // No-show today
  const [noShowCount] = await pool.execute(
    `SELECT COUNT(*) as count FROM appointments WHERE tenant_id = ? AND appointment_date = ? AND status = 'no-show'`,
    [req.user.tenantId, today]
  );

  // Daily revenue
  const [dailyRev] = await pool.execute(
    `SELECT COALESCE(SUM(s.price), 0) as total FROM appointments a
     JOIN services s ON a.service_id = s.id
     WHERE a.tenant_id = ? AND a.appointment_date = ? AND a.status = 'completed'`,
    [req.user.tenantId, today]
  );

  // Monthly revenue
  const [monthlyRev] = await pool.execute(
    `SELECT COALESCE(SUM(s.price), 0) as total FROM appointments a
     JOIN services s ON a.service_id = s.id
     WHERE a.tenant_id = ? AND a.appointment_date >= ? AND a.status = 'completed'`,
    [req.user.tenantId, firstDayOfMonth]
  );

  res.json({
    success: true,
    data: {
      today_appointments: todayCount[0].count,
      completed_appointments: completedCount[0].count,
      pending_appointments: pendingCount[0].count,
      cancelled_appointments: cancelledCount[0].count,
      no_show_count: noShowCount[0].count,
      daily_revenue: dailyRev[0].total,
      monthly_revenue: monthlyRev[0].total,
      weekly_revenue: 0,
    },
  });
});

module.exports = { getStats };
