const pool = require('../../config/database');
const { asyncHandler, paginate, paginationMeta } = require('../../utils/helpers');

const getCategories = asyncHandler(async (req, res) => {
  const [categories] = await pool.execute(
    'SELECT id, name, icon, is_active FROM categories WHERE is_active = 1 ORDER BY name'
  );
  res.json({ success: true, data: categories });
});

const getCities = asyncHandler(async (req, res) => {
  const [cities] = await pool.execute(
    'SELECT id, name, plate_code FROM cities ORDER BY name'
  );
  res.json({ success: true, data: cities });
});

const getDistricts = asyncHandler(async (req, res) => {
  const { cityId } = req.params;
  const [districts] = await pool.execute(
    'SELECT id, city_id, name FROM districts WHERE city_id = ? ORDER BY name',
    [cityId]
  );
  res.json({ success: true, data: districts });
});

const getBusinesses = asyncHandler(async (req, res) => {
  const { category_id, city_id, district_id, search, page = 1, limit = 20 } = req.query;
  const { offset, limit: limitNum } = paginate(page, limit);

  let where = 't.is_active = 1';
  const params = [];

  if (category_id) {
    where += ' AND t.category_id = ?';
    params.push(category_id);
  }
  if (city_id) {
    where += ' AND t.city_id = ?';
    params.push(city_id);
  }
  if (district_id) {
    where += ' AND t.district_id = ?';
    params.push(district_id);
  }
  if (search) {
    where += ' AND t.business_name LIKE ?';
    params.push(`%${search}%`);
  }

  const [countResult] = await pool.execute(
    `SELECT COUNT(*) as total FROM tenants t WHERE ${where}`,
    params
  );
  const total = countResult[0].total;

  const [businesses] = await pool.execute(
    `SELECT t.id, t.business_name, t.email, t.phone, t.logo_url,
            t.category_id, t.city_id, t.district_id,
            c.name as category_name, c.icon as category_icon,
            ci.name as city_name, d.name as district_name,
            (SELECT COUNT(*) FROM services s WHERE s.tenant_id = t.id AND s.is_active = 1) as service_count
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
    data: businesses,
    meta: paginationMeta(total, page, limitNum),
  });
});

const getBusinessDetail = asyncHandler(async (req, res) => {
  const { id } = req.params;

  const [tenants] = await pool.execute(
    `SELECT t.*, c.name as category_name, c.icon as category_icon,
            ci.name as city_name, d.name as district_name
     FROM tenants t
     LEFT JOIN categories c ON t.category_id = c.id
     LEFT JOIN cities ci ON t.city_id = ci.id
     LEFT JOIN districts d ON t.district_id = d.id
     WHERE t.id = ?`,
    [id]
  );

  if (tenants.length === 0) {
    return res.status(404).json({ success: false, message: 'İşletme bulunamadı' });
  }

  const [services] = await pool.execute(
    'SELECT id, name, duration, price, description, is_active FROM services WHERE tenant_id = ? AND is_active = 1 ORDER BY name',
    [id]
  );

  const [workingHours] = await pool.execute(
    'SELECT day_of_week, is_open, open_time, close_time FROM working_hours WHERE tenant_id = ? ORDER BY day_of_week',
    [id]
  );

  const [staff] = await pool.execute(
    `SELECT u.id, u.full_name, u.avatar_url
     FROM users u WHERE u.tenant_id = ? AND u.role IN ('business_owner', 'staff')
     ORDER BY u.full_name`,
    [id]
  );

  const [photos] = await pool.execute(
    'SELECT id, photo_url, sort_order FROM tenant_photos WHERE tenant_id = ? ORDER BY sort_order',
    [id]
  );

  res.json({
    success: true,
    data: {
      ...tenants[0],
      services,
      working_hours: workingHours,
      staff,
      photos,
    },
  });
});

module.exports = { getCategories, getCities, getDistricts, getBusinesses, getBusinessDetail };
