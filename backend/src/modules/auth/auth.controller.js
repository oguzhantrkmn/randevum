const bcrypt = require('bcryptjs');
const jwt = require('jsonwebtoken');
const { v4: uuidv4 } = require('uuid');
const pool = require('../../config/database');
const authConfig = require('../../config/auth');
const { asyncHandler } = require('../../utils/helpers');

const generateTokens = (user) => {
  const accessToken = jwt.sign(
    { id: user.id, tenantId: user.tenant_id || null, role: user.role, email: user.email },
    authConfig.jwtSecret,
    { expiresIn: authConfig.jwtExpiresIn }
  );
  const refreshToken = jwt.sign(
    { id: user.id, tenantId: user.tenant_id || null },
    authConfig.refreshSecret,
    { expiresIn: authConfig.refreshExpiresIn }
  );
  return { accessToken, refreshToken };
};

const registerCustomer = asyncHandler(async (req, res) => {
  const { full_name, email, password, phone, city_id, district_id } = req.body;

  const [existing] = await pool.execute('SELECT id FROM users WHERE email = ?', [email]);
  if (existing.length > 0) {
    return res.status(409).json({ success: false, message: 'Bu e-posta adresi zaten kullanılıyor' });
  }

  const userId = uuidv4();
  const passwordHash = await bcrypt.hash(password, authConfig.saltRounds);

  await pool.execute(
    `INSERT INTO users (id, tenant_id, email, password_hash, full_name, role, phone, city_id, district_id)
     VALUES (?, NULL, ?, ?, ?, 'customer', ?, ?, ?)`,
    [userId, email, passwordHash, full_name, phone || null, city_id || null, district_id || null]
  );

  const user = {
    id: userId,
    tenant_id: null,
    email,
    full_name,
    role: 'customer',
    phone: phone || null,
    city_id: city_id || null,
    district_id: district_id || null,
  };
  const tokens = generateTokens(user);

  res.status(201).json({
    success: true,
    message: 'Müşteri kaydı başarılı',
    data: { ...tokens, user },
  });
});

const registerBusiness = asyncHandler(async (req, res) => {
  const { business_name, full_name, email, password, phone, category_id, city_id, district_id } = req.body;

  const [existing] = await pool.execute('SELECT id FROM users WHERE email = ?', [email]);
  if (existing.length > 0) {
    return res.status(409).json({ success: false, message: 'Bu e-posta adresi zaten kullanılıyor' });
  }

  const connection = await pool.getConnection();
  try {
    await connection.beginTransaction();

    const tenantId = uuidv4();
    await connection.execute(
      `INSERT INTO tenants (id, business_name, email, phone, category_id, city_id, district_id)
       VALUES (?, ?, ?, ?, ?, ?, ?)`,
      [tenantId, business_name, email, phone || null, category_id || null, city_id || null, district_id || null]
    );

    const userId = uuidv4();
    const passwordHash = await bcrypt.hash(password, authConfig.saltRounds);
    await connection.execute(
      `INSERT INTO users (id, tenant_id, email, password_hash, full_name, role, phone, city_id, district_id)
       VALUES (?, ?, ?, ?, ?, 'business_owner', ?, ?, ?)`,
      [userId, tenantId, email, passwordHash, full_name, phone || null, city_id || null, district_id || null]
    );

    for (let day = 1; day <= 7; day++) {
      await connection.execute(
        'INSERT INTO working_hours (id, tenant_id, day_of_week, is_open, open_time, close_time) VALUES (?, ?, ?, ?, ?, ?)',
        [uuidv4(), tenantId, day, day <= 6 ? 1 : 0, '09:00', '18:00']
      );
    }

    await connection.commit();

    const user = {
      id: userId,
      tenant_id: tenantId,
      email,
      full_name,
      role: 'business_owner',
      phone: phone || null,
      business_name,
    };
    const tokens = generateTokens(user);

    res.status(201).json({
      success: true,
      message: 'İşletme kaydı başarılı',
      data: { ...tokens, user },
    });
  } catch (error) {
    await connection.rollback();
    throw error;
  } finally {
    connection.release();
  }
});

const login = asyncHandler(async (req, res) => {
  const { email, password } = req.body;

  const [users] = await pool.execute(
    `SELECT u.*, t.business_name
     FROM users u
     LEFT JOIN tenants t ON u.tenant_id = t.id
     WHERE u.email = ?`,
    [email]
  );

  if (users.length === 0) {
    return res.status(401).json({ success: false, message: 'Geçersiz e-posta veya şifre' });
  }

  const user = users[0];
  const isValid = await bcrypt.compare(password, user.password_hash);

  if (!isValid) {
    return res.status(401).json({ success: false, message: 'Geçersiz e-posta veya şifre' });
  }

  const tokens = generateTokens(user);
  const { password_hash, ...userData } = user;

  res.json({
    success: true,
    data: { ...tokens, user: userData },
  });
});

const me = asyncHandler(async (req, res) => {
  const [users] = await pool.execute(
    `SELECT u.id, u.tenant_id, u.email, u.full_name, u.role, u.phone, u.avatar_url,
            u.city_id, u.district_id, u.created_at,
            t.business_name, t.category_id,
            c.name as city_name, d.name as district_name
     FROM users u
     LEFT JOIN tenants t ON u.tenant_id = t.id
     LEFT JOIN cities c ON u.city_id = c.id
     LEFT JOIN districts d ON u.district_id = d.id
     WHERE u.id = ?`,
    [req.user.id]
  );

  if (users.length === 0) {
    return res.status(404).json({ success: false, message: 'Kullanıcı bulunamadı' });
  }

  res.json({ success: true, data: users[0] });
});

const refreshToken = asyncHandler(async (req, res) => {
  const { refreshToken: token } = req.body;
  if (!token) {
    return res.status(400).json({ success: false, message: 'Refresh token gerekli' });
  }

  try {
    const decoded = jwt.verify(token, authConfig.refreshSecret);
    const [users] = await pool.execute('SELECT * FROM users WHERE id = ?', [decoded.id]);
    if (users.length === 0) {
      return res.status(401).json({ success: false, message: 'Geçersiz token' });
    }
    const tokens = generateTokens(users[0]);
    res.json({ success: true, data: tokens });
  } catch (error) {
    return res.status(401).json({ success: false, message: 'Geçersiz veya süresi dolmuş token' });
  }
});

const logout = asyncHandler(async (req, res) => {
  res.json({ success: true, message: 'Çıkış başarılı' });
});

module.exports = { registerCustomer, registerBusiness, login, me, refreshToken, logout };
