require('dotenv').config({ path: require('path').join(__dirname, '../../.env') });
const bcrypt = require('bcryptjs');
const { v4: uuidv4 } = require('uuid');
const pool = require('../config/database');

const SUPER_ADMIN = {
  email: 'admin@randevum.com',
  password: 'Admin123!',
  full_name: 'Super Admin',
};

async function createSuperAdmin() {
  try {
    const [existing] = await pool.execute('SELECT id FROM users WHERE email = ?', [SUPER_ADMIN.email]);
    if (existing.length > 0) {
      console.log('Super admin zaten mevcut:', SUPER_ADMIN.email);
      process.exit(0);
    }

    const id = uuidv4();
    const passwordHash = await bcrypt.hash(SUPER_ADMIN.password, 10);

    await pool.execute(
      `INSERT INTO users (id, tenant_id, email, password_hash, full_name, role)
       VALUES (?, NULL, ?, ?, ?, 'super_admin')`,
      [id, SUPER_ADMIN.email, passwordHash, SUPER_ADMIN.full_name]
    );

    console.log('Super admin olusturuldu!');
    console.log('  E-posta:', SUPER_ADMIN.email);
    console.log('  Sifre:  ', SUPER_ADMIN.password);
    console.log('  Rol:     super_admin');
    process.exit(0);
  } catch (err) {
    console.error('Hata:', err.message);
    process.exit(1);
  }
}

createSuperAdmin();
