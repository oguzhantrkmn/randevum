-- Photos and Location migration

CREATE TABLE IF NOT EXISTS tenant_photos (
  id CHAR(36) PRIMARY KEY,
  tenant_id CHAR(36) NOT NULL,
  photo_url VARCHAR(500) NOT NULL,
  sort_order INT DEFAULT 0,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  FOREIGN KEY (tenant_id) REFERENCES tenants(id) ON DELETE CASCADE
);

CREATE INDEX idx_tenant_photos_tenant ON tenant_photos(tenant_id);

ALTER TABLE tenants ADD COLUMN IF NOT EXISTS latitude DECIMAL(10,8) NULL;
ALTER TABLE tenants ADD COLUMN IF NOT EXISTS longitude DECIMAL(11,8) NULL;
