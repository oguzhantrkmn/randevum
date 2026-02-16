const pool = require('../../config/database');
const { asyncHandler, paginate, paginationMeta } = require('../../utils/helpers');

const getStats = asyncHandler(async (req, res) => {
  const [tenantCount] = await pool.execute('SELECT COUNT(*) as count FROM tenants');
  const [userCount] = await pool.execute('SELECT COUNT(*) as count FROM users');
  const [customerCount] = await pool.execute("SELECT COUNT(*) as count FROM users WHERE role = 'customer'");
  const [businessCount] = await pool.execute("SELECT COUNT(*) as count FROM users WHERE role = 'business_owner'");
  const [appointmentCount] = await pool.execute('SELECT COUNT(*) as count FROM appointments');
  const [categoryCount] = await pool.execute('SELECT COUNT(*) as count FROM categories WHERE is_active = 1');

  const today = new Date().toISOString().split('T')[0];
  const [todayAppointments] = await pool.execute(
    'SELECT COUNT(*) as count FROM appointments WHERE DATE(appointment_date) = ?',
    [today]
  );

  res.json({
    success: true,
    data: {
      total_tenants: tenantCount[0].count,
      total_users: userCount[0].count,
      total_customers: customerCount[0].count,
      total_businesses: businessCount[0].count,
      total_appointments: appointmentCount[0].count,
      total_categories: categoryCount[0].count,
      today_appointments: todayAppointments[0].count,
    },
  });
});

const getTenants = asyncHandler(async (req, res) => {
  const { search, is_active, page = 1, limit = 20 } = req.query;
  const { offset, limit: limitNum } = paginate(page, limit);

  let where = '1=1';
  const params = [];

  if (search) {
    where += ' AND t.business_name LIKE ?';
    params.push(`%${search}%`);
  }
  if (is_active !== undefined) {
    where += ' AND t.is_active = ?';
    params.push(is_active === 'true' ? 1 : 0);
  }

  const [countResult] = await pool.execute(
    `SELECT COUNT(*) as total FROM tenants t WHERE ${where}`,
    params
  );

  const [tenants] = await pool.execute(
    `SELECT t.*, c.name as category_name, ci.name as city_name, d.name as district_name,
            (SELECT COUNT(*) FROM users u WHERE u.tenant_id = t.id) as user_count,
            (SELECT COUNT(*) FROM appointments a WHERE a.tenant_id = t.id) as appointment_count
     FROM tenants t
     LEFT JOIN categories c ON t.category_id = c.id
     LEFT JOIN cities ci ON t.city_id = ci.id
     LEFT JOIN districts d ON t.district_id = d.id
     WHERE ${where}
     ORDER BY t.created_at DESC
     LIMIT ? OFFSET ?`,
    [...params, limitNum, offset]
  );

  res.json({
    success: true,
    data: tenants,
    meta: paginationMeta(countResult[0].total, page, limitNum),
  });
});

const updateTenantStatus = asyncHandler(async (req, res) => {
  const { id } = req.params;
  const { is_active } = req.body;

  await pool.execute('UPDATE tenants SET is_active = ? WHERE id = ?', [is_active ? 1 : 0, id]);

  res.json({ success: true, message: is_active ? 'İşletme aktif edildi' : 'İşletme pasif edildi' });
});

const getUsers = asyncHandler(async (req, res) => {
  const { search, role, page = 1, limit = 20 } = req.query;
  const { offset, limit: limitNum } = paginate(page, limit);

  let where = '1=1';
  const params = [];

  if (search) {
    where += ' AND (u.full_name LIKE ? OR u.email LIKE ?)';
    params.push(`%${search}%`, `%${search}%`);
  }
  if (role) {
    where += ' AND u.role = ?';
    params.push(role);
  }

  const [countResult] = await pool.execute(
    `SELECT COUNT(*) as total FROM users u WHERE ${where}`,
    params
  );

  const [users] = await pool.execute(
    `SELECT u.id, u.tenant_id, u.email, u.full_name, u.role, u.phone, u.created_at,
            t.business_name, ci.name as city_name, d.name as district_name
     FROM users u
     LEFT JOIN tenants t ON u.tenant_id = t.id
     LEFT JOIN cities ci ON u.city_id = ci.id
     LEFT JOIN districts d ON u.district_id = d.id
     WHERE ${where}
     ORDER BY u.created_at DESC
     LIMIT ? OFFSET ?`,
    [...params, limitNum, offset]
  );

  res.json({
    success: true,
    data: users,
    meta: paginationMeta(countResult[0].total, page, limitNum),
  });
});

const getAdminCategories = asyncHandler(async (req, res) => {
  const [categories] = await pool.execute(
    `SELECT c.*, (SELECT COUNT(*) FROM tenants t WHERE t.category_id = c.id) as tenant_count
     FROM categories c ORDER BY c.name`
  );
  res.json({ success: true, data: categories });
});

const createCategory = asyncHandler(async (req, res) => {
  const { name, icon } = req.body;

  const [existing] = await pool.execute('SELECT id FROM categories WHERE name = ?', [name]);
  if (existing.length > 0) {
    return res.status(409).json({ success: false, message: 'Bu kategori zaten mevcut' });
  }

  await pool.execute(
    'INSERT INTO categories (name, icon) VALUES (?, ?)',
    [name, icon || 'category']
  );

  res.status(201).json({ success: true, message: 'Kategori oluşturuldu' });
});

const updateCategory = asyncHandler(async (req, res) => {
  const { id } = req.params;
  const { name, icon, is_active } = req.body;

  const updates = [];
  const params = [];

  if (name !== undefined) { updates.push('name = ?'); params.push(name); }
  if (icon !== undefined) { updates.push('icon = ?'); params.push(icon); }
  if (is_active !== undefined) { updates.push('is_active = ?'); params.push(is_active ? 1 : 0); }

  if (updates.length === 0) {
    return res.status(400).json({ success: false, message: 'Güncellenecek alan bulunamadı' });
  }

  params.push(id);
  await pool.execute(`UPDATE categories SET ${updates.join(', ')} WHERE id = ?`, params);

  res.json({ success: true, message: 'Kategori güncellendi' });
});

module.exports = {
  getStats,
  getTenants,
  updateTenantStatus,
  getUsers,
  getAdminCategories,
  createCategory,
  updateCategory,
};
