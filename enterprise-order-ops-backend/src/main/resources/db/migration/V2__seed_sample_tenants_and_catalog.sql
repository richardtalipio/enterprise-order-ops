INSERT INTO tenants (id, name, status, tax_exempt) VALUES
    ('tenant-techhaven', 'TechHaven Retail', 'ACTIVE', FALSE),
    ('tenant-soundwave', 'SoundWave Audio', 'ACTIVE', FALSE);

INSERT INTO tax_rules (tenant_id, region_code, category, tax_rate, active) VALUES
    ('tenant-techhaven', 'DEFAULT', 'LAPTOP', 0.1200, TRUE),
    ('tenant-techhaven', 'DEFAULT', 'ACCESSORY', 0.1200, TRUE),
    ('tenant-soundwave', 'DEFAULT', 'AUDIO', 0.1200, TRUE);

INSERT INTO products (tenant_id, sku, name, category, unit_price, serialized, active) VALUES
    ('tenant-techhaven', 'TH-LAP-001', 'ProBook X1 14"', 'LAPTOP', 1200.00, TRUE, TRUE),
    ('tenant-techhaven', 'TH-HUB-002', 'USB-C Thunderbolt Dock', 'ACCESSORY', 150.00, FALSE, TRUE),
    ('tenant-soundwave', 'SW-HP-001', 'Studio ANC Wireless Headphones', 'AUDIO', 300.00, TRUE, TRUE);

INSERT INTO serialized_units (tenant_id, product_id, serial_number, status, condition_notes)
SELECT 'tenant-techhaven', id, 'SN-TH-10001', 'AVAILABLE', 'Factory sealed'
FROM products WHERE tenant_id = 'tenant-techhaven' AND sku = 'TH-LAP-001';

INSERT INTO serialized_units (tenant_id, product_id, serial_number, status, condition_notes)
SELECT 'tenant-soundwave', id, 'SN-SW-20001', 'AVAILABLE', 'Factory sealed'
FROM products WHERE tenant_id = 'tenant-soundwave' AND sku = 'SW-HP-001';