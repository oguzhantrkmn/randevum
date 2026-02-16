const { v4: uuidv4 } = require('uuid');
const pool = require('../../config/database');
const { asyncHandler, paginate, paginationMeta } = require('../../utils/helpers');

const bookAppointment = asyncHandler(async (req, res) => {
  const { tenant_id, service_id, staff_id, appointment_date, start_time, notes } = req.body;

  const [services] = await pool.execute(
    'SELECT duration, price FROM services WHERE id = ? AND tenant_id = ? AND is_active = 1',
    [service_id, tenant_id]
  );
  if (services.length === 0) {
    return res.status(404).json({ success: false, message: 'Hizmet bulunamadı' });
  }
  const service = services[0];

  const [startH, startM] = start_time.split(':').map(Number);
  const totalMinutes = startH * 60 + startM + service.duration;
  const endH = Math.floor(totalMinutes / 60);
  const endM = totalMinutes % 60;
  const end_time = `${String(endH).padStart(2, '0')}:${String(endM).padStart(2, '0')}`;

  const effectiveStaffId = staff_id || null;
  let conflictQuery = `SELECT id FROM appointments
    WHERE tenant_id = ? AND appointment_date = ?
      AND status NOT IN ('cancelled')
      AND ((start_time < ? AND end_time > ?) OR (start_time < ? AND end_time > ?))`;
  let conflictParams = [tenant_id, appointment_date, end_time, start_time, end_time, start_time];

  if (effectiveStaffId) {
    conflictQuery += ' AND staff_id = ?';
    conflictParams.push(effectiveStaffId);
  }

  const [conflicts] = await pool.execute(conflictQuery, conflictParams);
  if (conflicts.length > 0) {
    return res.status(409).json({ success: false, message: 'Bu zaman diliminde zaten bir randevu var' });
  }

  let customerId = null;
  const [existingCustomer] = await pool.execute(
    'SELECT id FROM customers WHERE user_id = ? AND tenant_id = ?',
    [req.user.id, tenant_id]
  );

  if (existingCustomer.length > 0) {
    customerId = existingCustomer[0].id;
  } else {
    const [userData] = await pool.execute('SELECT full_name, email, phone FROM users WHERE id = ?', [req.user.id]);
    if (userData.length > 0) {
      customerId = uuidv4();
      await pool.execute(
        'INSERT INTO customers (id, tenant_id, user_id, full_name, email, phone) VALUES (?, ?, ?, ?, ?, ?)',
        [customerId, tenant_id, req.user.id, userData[0].full_name, userData[0].email, userData[0].phone]
      );
    }
  }

  const id = uuidv4();
  await pool.execute(
    `INSERT INTO appointments (id, tenant_id, customer_id, service_id, staff_id, appointment_date, start_time, end_time, status, notes)
     VALUES (?, ?, ?, ?, ?, ?, ?, ?, 'pending', ?)`,
    [id, tenant_id, customerId, service_id, effectiveStaffId, appointment_date, start_time, end_time, notes || null]
  );

  const [created] = await pool.execute(
    `SELECT a.*, c.full_name as customer_name, s.name as service_name, s.price,
            u.full_name as staff_name, t.business_name
     FROM appointments a
     LEFT JOIN customers c ON a.customer_id = c.id
     LEFT JOIN services s ON a.service_id = s.id
     LEFT JOIN users u ON a.staff_id = u.id
     LEFT JOIN tenants t ON a.tenant_id = t.id
     WHERE a.id = ?`,
    [id]
  );

  res.status(201).json({ success: true, data: created[0], message: 'Randevu oluşturuldu' });
});

const getMyAppointments = asyncHandler(async (req, res) => {
  const { page = 1, limit = 20, status } = req.query;
  const { offset, limit: limitNum } = paginate(page, limit);

  const [customerIds] = await pool.execute(
    'SELECT id FROM customers WHERE user_id = ?',
    [req.user.id]
  );

  if (customerIds.length === 0) {
    return res.json({ success: true, data: [], meta: paginationMeta(0, page, limitNum) });
  }

  const ids = customerIds.map(c => c.id);
  const placeholders = ids.map(() => '?').join(',');

  let where = `a.customer_id IN (${placeholders})`;
  const params = [...ids];

  if (status) {
    where += ' AND a.status = ?';
    params.push(status);
  }

  const [countResult] = await pool.execute(
    `SELECT COUNT(*) as total FROM appointments a WHERE ${where}`,
    params
  );

  const [appointments] = await pool.execute(
    `SELECT a.*, c.full_name as customer_name, s.name as service_name, s.price, s.duration,
            u.full_name as staff_name, t.business_name
     FROM appointments a
     LEFT JOIN customers c ON a.customer_id = c.id
     LEFT JOIN services s ON a.service_id = s.id
     LEFT JOIN users u ON a.staff_id = u.id
     LEFT JOIN tenants t ON a.tenant_id = t.id
     WHERE ${where}
     ORDER BY a.appointment_date DESC, a.start_time DESC
     LIMIT ? OFFSET ?`,
    [...params, limitNum, offset]
  );

  res.json({
    success: true,
    data: appointments,
    meta: paginationMeta(countResult[0].total, page, limitNum),
  });
});

const getAvailableSlots = asyncHandler(async (req, res) => {
  const { tenant_id, service_id, staff_id, date } = req.query;

  if (!tenant_id || !service_id || !date) {
    return res.status(400).json({ success: false, message: 'tenant_id, service_id ve date parametreleri gerekli' });
  }

  const dayOfWeek = new Date(date).getDay() || 7;

  const [workingHours] = await pool.execute(
    'SELECT * FROM working_hours WHERE tenant_id = ? AND day_of_week = ? AND is_open = 1',
    [tenant_id, dayOfWeek]
  );

  if (workingHours.length === 0) {
    return res.json({ success: true, data: [], message: 'Bu gün kapalı' });
  }

  const wh = workingHours[0];

  const [services] = await pool.execute('SELECT duration FROM services WHERE id = ?', [service_id]);
  if (services.length === 0) {
    return res.status(404).json({ success: false, message: 'Hizmet bulunamadı' });
  }
  const duration = services[0].duration;

  let appointmentQuery = `SELECT start_time, end_time FROM appointments
    WHERE tenant_id = ? AND appointment_date = ? AND status NOT IN ('cancelled')`;
  const appointmentParams = [tenant_id, date];

  if (staff_id) {
    appointmentQuery += ' AND staff_id = ?';
    appointmentParams.push(staff_id);
  }

  const [existingAppointments] = await pool.execute(appointmentQuery, appointmentParams);

  const [openH, openM] = wh.open_time.split(':').map(Number);
  const [closeH, closeM] = wh.close_time.split(':').map(Number);
  const openMinutes = openH * 60 + openM;
  const closeMinutes = closeH * 60 + closeM;

  const slots = [];
  for (let time = openMinutes; time + duration <= closeMinutes; time += 30) {
    const slotStart = `${String(Math.floor(time / 60)).padStart(2, '0')}:${String(time % 60).padStart(2, '0')}`;
    const slotEndMinutes = time + duration;
    const slotEnd = `${String(Math.floor(slotEndMinutes / 60)).padStart(2, '0')}:${String(slotEndMinutes % 60).padStart(2, '0')}`;

    const hasConflict = existingAppointments.some(apt => {
      return apt.start_time < slotEnd && apt.end_time > slotStart;
    });

    slots.push({
      start_time: slotStart,
      end_time: slotEnd,
      available: !hasConflict,
    });
  }

  res.json({ success: true, data: slots });
});

module.exports = { bookAppointment, getMyAppointments, getAvailableSlots };
