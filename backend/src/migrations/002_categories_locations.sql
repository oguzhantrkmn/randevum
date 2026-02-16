-- =============================================
-- Migration 002: Categories, Cities, Districts
-- Role system update, tenant location support
-- =============================================

USE randevum;

-- =============================================
-- CATEGORIES (Meslek Kategorileri)
-- =============================================
CREATE TABLE IF NOT EXISTS categories (
  id INT AUTO_INCREMENT PRIMARY KEY,
  name VARCHAR(100) NOT NULL,
  icon VARCHAR(50) DEFAULT 'category',
  is_active BOOLEAN DEFAULT TRUE,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,

  UNIQUE INDEX idx_categories_name (name)
) ENGINE=InnoDB;

-- =============================================
-- CITIES (Iller)
-- =============================================
CREATE TABLE IF NOT EXISTS cities (
  id INT AUTO_INCREMENT PRIMARY KEY,
  name VARCHAR(50) NOT NULL,
  plate_code INT NOT NULL,

  UNIQUE INDEX idx_cities_plate (plate_code),
  INDEX idx_cities_name (name)
) ENGINE=InnoDB;

-- =============================================
-- DISTRICTS (Ilceler)
-- =============================================
CREATE TABLE IF NOT EXISTS districts (
  id INT AUTO_INCREMENT PRIMARY KEY,
  city_id INT NOT NULL,
  name VARCHAR(100) NOT NULL,

  FOREIGN KEY (city_id) REFERENCES cities(id) ON DELETE CASCADE,
  INDEX idx_districts_city (city_id),
  INDEX idx_districts_name (city_id, name)
) ENGINE=InnoDB;

-- =============================================
-- ALTER users: role enum, nullable tenant_id, location
-- =============================================
ALTER TABLE users
  MODIFY COLUMN role ENUM('super_admin', 'business_owner', 'admin', 'staff', 'customer') NOT NULL DEFAULT 'customer',
  MODIFY COLUMN tenant_id VARCHAR(36) NULL,
  ADD COLUMN city_id INT NULL AFTER avatar_url,
  ADD COLUMN district_id INT NULL AFTER city_id,
  ADD FOREIGN KEY fk_users_city (city_id) REFERENCES cities(id),
  ADD FOREIGN KEY fk_users_district (district_id) REFERENCES districts(id),
  ADD INDEX idx_users_city (city_id),
  ADD INDEX idx_users_role_v2 (role);

-- =============================================
-- ALTER tenants: category, location
-- =============================================
ALTER TABLE tenants
  ADD COLUMN category_id INT NULL AFTER logo_url,
  ADD COLUMN city_id INT NULL AFTER category_id,
  ADD COLUMN district_id INT NULL AFTER city_id,
  ADD FOREIGN KEY fk_tenants_category (category_id) REFERENCES categories(id),
  ADD FOREIGN KEY fk_tenants_city (city_id) REFERENCES cities(id),
  ADD FOREIGN KEY fk_tenants_district (district_id) REFERENCES districts(id),
  ADD INDEX idx_tenants_category (category_id),
  ADD INDEX idx_tenants_city (city_id),
  ADD INDEX idx_tenants_location (city_id, district_id);

-- =============================================
-- ALTER customers: link to user account
-- =============================================
ALTER TABLE customers
  ADD COLUMN user_id VARCHAR(36) NULL AFTER tenant_id,
  ADD INDEX idx_customers_user (user_id);

-- =============================================
-- Update existing admin users to business_owner role
-- =============================================
UPDATE users SET role = 'business_owner' WHERE role = 'admin';
