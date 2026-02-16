const { v4: uuidv4 } = require('uuid');
const pool = require('../../config/database');
const { asyncHandler, paginate, paginationMeta } = require('../../utils/helpers');

const getAll = asyncHandler(async (req, res) => {
  const { page, limit, offset } = paginate(req.query.page, req.query.limit);
  const { status, date } = req.query;

  let where = 'WHERE a.tenant_id = ?';
  const params = [req.user.tenantId];

  if (status) { where += ' AND a.status = ?'; params.push(status); }
  if (date) { where += ' AND a.appointment_date = ?'; params.push(date); }

  const [countResult] = await pool.execute(
    `SELECT COUNT(*) as total FROM appointments a ${where}`, params
  );
  const total = countResult[0].total;

  const [appointments] = await pool.execute(
    `SELECT a.*, c.full_name as customer_name, c.phone as customer_phone, s.name as service_name, s.price, u.full_name as staff_name
     FROM appointments a
     LEFT JOIN customers c ON a.customer_id = c.id
     LEFT JOIN services s ON a.service_id = s.id
     LEFT JOIN users u ON a.staff_id = u.id
     ${where}
     ORDER BY a.appointment_date DESC, a.start_time ASC
     LIMIT ? OFFSET ?`,
    [...params, limit, offset]
  );

  res.json({ success: true, data: appointments, meta: paginationMeta(total, page, limit) });
});

const getById = asyncHandler(async (req, res) => {
  const [appointments] = await pool.execute(
    `SELECT a.*, c.full_name as customer_name, c.phone as customer_phone, s.name as service_name, s.price, s.duration, u.full_name as staff_name
     FROM appointments a
     LEFT JOIN customers c ON a.customer_id = c.id
     LEFT JOIN services s ON a.service_id = s.id
     LEFT JOIN users u ON a.staff_id = u.id
     WHERE a.id = ? AND a.tenant_id = ?`,
    [req.params.id, req.user.tenantId]
  );
  if (appointments.length === 0) {
    return res.status(404).json({ success: false, message: 'Randevu bulunamadı' });
  }
  res.json({ success: true, data: appointments[0] });
});

const getCalendar = asyncHandler(async (req, res) => {
  const { date } = req.query;
  if (!date) {
    return res.status(400).json({ success: false, message: 'Tarih parametresi gerekli' });
  }

  const [appointments] = await pool.execute(
    `SELECT a.*, c.full_name as customer_name, c.phone as customer_phone, s.name as service_name, s.price, u.full_name as staff_name
     FROM appointments a
     LEFT JOIN customers c ON a.customer_id = c.id
     LEFT JOIN services s ON a.service_id = s.id
     LEFT JOIN users u ON a.staff_id = u.id
     WHERE a.tenant_id = ? AND a.appointment_date = ?
     ORDER BY a.start_time ASC`,
    [req.user.tenantId, date]
  );

  res.json({ success: true, data: appointments });
});

const getUpcoming = asyncHandler(async (req, res) => {
  const limit = parseInt(req.query.limit) || 10;
  const today = new Date().toISOString().split('T')[0];
  const now = new Date().toTimeString().split(' ')[0].substring(0, 5);

  const [appointments] = await pool.execute(
    `SELECT a.*, c.full_name as customer_name, c.phone as customer_phone, s.name as service_name, s.price, u.full_name as staff_name
     FROM appointments a
     LEFT JOIN customers c ON a.customer_id = c.id
     LEFT JOIN services s ON a.service_id = s.id
     LEFT JOIN users u ON a.staff_id = u.id
     WHERE a.tenant_id = ? AND a.status IN ('pending', 'confirmed')
       AND (a.appointment_date > ? OR (a.appointment_date = ? AND a.start_time >= ?))
     ORDER BY a.appointment_date ASC, a.start_time ASC
     LIMIT ?`,
    [req.user.tenantId, today, today, now, limit]
  );

  res.json({ success: true, data: appointments });
});

const create = asyncHandler(async (req, res) => {
  const { customer_id, service_id, staff_id, appointment_date, start_time, notes } = req.body;

  // Get service duration to calculate end_time
  const [services] = await pool.execute('SELECT duration, price FROM services WHERE id = ? AND tenant_id = ?', [service_id, req.user.tenantId]);
  if (services.length === 0) {
    return res.status(404).json({ success: false, message: 'Hizmet bulunamadı' });
  }
  const service = services[0];

  // Calculate end time
  const [startH, startM] = start_time.split(':').map(Number);
  const totalMinutes = startH * 60 + startM + service.duration;
  const endH = Math.floor(totalMinutes / 60);
  const endM = totalMinutes % 60;
  const end_time = `${String(endH).padStart(2, '0')}:${String(endM).padStart(2, '0')}`;

  // Check double booking
  const effectiveStaffId = staff_id || req.user.id;
  const [conflicts] = await pool.execute(
    `SELECT id FROM appointments
     WHERE tenant_id = ? AND staff_id = ? AND appointment_date = ?
       AND status NOT IN ('cancelled')
       AND ((start_time < ? AND end_time > ?) OR (start_time < ? AND end_time > ?))`,
    [req.user.tenantId, effectiveStaffId, appointment_date, end_time, start_time, end_time, start_time]
  );

  if (conflicts.length > 0) {
    return res.status(409).json({ success: false, message: 'Bu zaman diliminde zaten bir randevu var' });
  }

  const id = uuidv4();
  await pool.execute(
    `INSERT INTO appointments (id, tenant_id, customer_id, service_id, staff_id, appointment_date, start_time, end_time, status, notes)
     VALUES (?, ?, ?, ?, ?, ?, ?, ?, 'pending', ?)`,
    [id, req.user.tenantId, customer_id, service_id, effectiveStaffId, appointment_date, start_time, end_time, notes || null]
  );

  const [created] = await pool.execute(
    `SELECT a.*, c.full_name as customer_name, s.name as service_name, s.price, u.full_name as staff_name
     FROM appointments a
     LEFT JOIN customers c ON a.customer_id = c.id
     LEFT JOIN services s ON a.service_id = s.id
     LEFT JOIN users u ON a.staff_id = u.id
     WHERE a.id = ?`,
    [id]
  );

  res.status(201).json({ success: true, data: created[0], message: 'Randevu oluşturuldu' });
});

const updateStatus = asyncHandler(async (req, res) => {
  const { status } = req.body;
  const validStatuses = ['pending', 'confirmed', 'completed', 'cancelled', 'no-show'];
  if (!validStatuses.includes(status)) {
    return res.status(400).json({ success: false, message: 'Geçersiz durum' });
  }

  await pool.execute(
    'UPDATE appointments SET status = ? WHERE id = ? AND tenant_id = ?',
    [status, req.params.id, req.user.tenantId]
  );

  const [updated] = await pool.execute(
    `SELECT a.*, c.full_name as customer_name, s.name as service_name, s.price, u.full_name as staff_name
     FROM appointments a
     LEFT JOIN customers c ON a.customer_id = c.id
     LEFT JOIN services s ON a.service_id = s.id
     LEFT JOIN users u ON a.staff_id = u.id
     WHERE a.id = ?`,
    [req.params.id]
  );

  res.json({ success: true, data: updated[0], message: 'Randevu durumu güncellendi' });
});

module.exports = { getAll, getById, getCalendar, getUpcoming, create, updateStatus };
