CREATE TABLE tenants (
    id VARCHAR(64) PRIMARY KEY,
    name VARCHAR(120) NOT NULL,
    status VARCHAR(24) NOT NULL DEFAULT 'ACTIVE',
    tax_exempt BOOLEAN NOT NULL DEFAULT FALSE,
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE products (
    id BIGINT AUTO_INCREMENT PRIMARY KEY,
    tenant_id VARCHAR(64) NOT NULL,
    sku VARCHAR(64) NOT NULL,
    name VARCHAR(160) NOT NULL,
    category VARCHAR(64) NOT NULL,
    unit_price DECIMAL(12, 2) NOT NULL,
    serialized BOOLEAN NOT NULL DEFAULT TRUE,
    active BOOLEAN NOT NULL DEFAULT TRUE,
    version BIGINT NOT NULL DEFAULT 0,
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_products_tenant FOREIGN KEY (tenant_id) REFERENCES tenants(id),
    CONSTRAINT uq_products_tenant_sku UNIQUE (tenant_id, sku),
    INDEX idx_products_tenant_category (tenant_id, category)
);

CREATE TABLE serialized_units (
    id BIGINT AUTO_INCREMENT PRIMARY KEY,
    tenant_id VARCHAR(64) NOT NULL,
    product_id BIGINT NOT NULL,
    serial_number VARCHAR(128) NOT NULL,
    status VARCHAR(24) NOT NULL DEFAULT 'AVAILABLE', -- AVAILABLE, RESERVED, SOLD, RETURNED, DAMAGED
    condition_notes VARCHAR(255),
    version BIGINT NOT NULL DEFAULT 0,
    updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    CONSTRAINT fk_units_tenant FOREIGN KEY (tenant_id) REFERENCES tenants(id),
    CONSTRAINT fk_units_product FOREIGN KEY (product_id) REFERENCES products(id),
    CONSTRAINT uq_units_tenant_serial UNIQUE (tenant_id, serial_number),
    INDEX idx_units_tenant_product_status (tenant_id, product_id, status)
);

CREATE TABLE orders (
    id BIGINT AUTO_INCREMENT PRIMARY KEY,
    tenant_id VARCHAR(64) NOT NULL,
    order_number VARCHAR(64) NOT NULL,
    customer_ref VARCHAR(128) NOT NULL,
    status VARCHAR(24) NOT NULL DEFAULT 'CREATED', -- CREATED, PAID, PARTIALLY_REFUNDED, REFUNDED, CANCELLED
    subtotal_amount DECIMAL(12, 2) NOT NULL,
    tax_amount DECIMAL(12, 2) NOT NULL,
    total_amount DECIMAL(12, 2) NOT NULL,
    currency VARCHAR(3) NOT NULL DEFAULT 'USD',
    version BIGINT NOT NULL DEFAULT 0,
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_orders_tenant FOREIGN KEY (tenant_id) REFERENCES tenants(id),
    CONSTRAINT uq_orders_tenant_number UNIQUE (tenant_id, order_number),
    INDEX idx_orders_tenant_customer (tenant_id, customer_ref)
);

CREATE TABLE order_items (
    id BIGINT AUTO_INCREMENT PRIMARY KEY,
    tenant_id VARCHAR(64) NOT NULL,
    order_id BIGINT NOT NULL,
    product_id BIGINT NOT NULL,
    serialized_unit_id BIGINT NULL,
    quantity INT NOT NULL,
    unit_price DECIMAL(12, 2) NOT NULL,
    tax_rate DECIMAL(6, 4) NOT NULL,
    tax_amount DECIMAL(12, 2) NOT NULL,
    line_total DECIMAL(12, 2) NOT NULL,
    CONSTRAINT fk_items_tenant FOREIGN KEY (tenant_id) REFERENCES tenants(id),
    CONSTRAINT fk_items_order FOREIGN KEY (order_id) REFERENCES orders(id),
    CONSTRAINT fk_items_product FOREIGN KEY (product_id) REFERENCES products(id),
    CONSTRAINT fk_items_unit FOREIGN KEY (serialized_unit_id) REFERENCES serialized_units(id),
    INDEX idx_items_tenant_order (tenant_id, order_id)
);

CREATE TABLE tax_rules (
    id BIGINT AUTO_INCREMENT PRIMARY KEY,
    tenant_id VARCHAR(64) NOT NULL,
    region_code VARCHAR(32) NOT NULL,
    category VARCHAR(64) NOT NULL,
    tax_rate DECIMAL(6, 4) NOT NULL,
    active BOOLEAN NOT NULL DEFAULT TRUE,
    CONSTRAINT fk_tax_tenant FOREIGN KEY (tenant_id) REFERENCES tenants(id),
    INDEX idx_tax_tenant_region_cat (tenant_id, region_code, category)
);

CREATE TABLE refund_drafts (
    id BIGINT AUTO_INCREMENT PRIMARY KEY,
    tenant_id VARCHAR(64) NOT NULL,
    order_id BIGINT NOT NULL,
    draft_reference VARCHAR(64) NOT NULL,
    reason VARCHAR(255) NOT NULL,
    restocking_fee DECIMAL(12, 2) NOT NULL DEFAULT 0.00,
    refund_amount DECIMAL(12, 2) NOT NULL,
    status VARCHAR(24) NOT NULL DEFAULT 'PENDING_APPROVAL', -- PENDING_APPROVAL, APPROVED, REJECTED, EXECUTED
    requested_by VARCHAR(128) NOT NULL,
    approved_by VARCHAR(128) NULL,
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    CONSTRAINT fk_refunds_tenant FOREIGN KEY (tenant_id) REFERENCES tenants(id),
    CONSTRAINT fk_refunds_order FOREIGN KEY (order_id) REFERENCES orders(id),
    CONSTRAINT uq_refunds_tenant_ref UNIQUE (tenant_id, draft_reference),
    INDEX idx_refunds_tenant_status (tenant_id, status)
);

CREATE TABLE ledger_entries (
    id BIGINT AUTO_INCREMENT PRIMARY KEY,
    tenant_id VARCHAR(64) NOT NULL,
    reference_id VARCHAR(64) NOT NULL,
    account_code VARCHAR(64) NOT NULL, -- e.g., CASH_CLEARING, CUSTOMER_LIABILITY, REFUND_PAYABLE, TAX_PAYABLE
    entry_type VARCHAR(8) NOT NULL,    -- DEBIT or CREDIT
    amount DECIMAL(12, 2) NOT NULL,
    idempotency_key VARCHAR(128) NOT NULL,
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_ledger_tenant FOREIGN KEY (tenant_id) REFERENCES tenants(id),
    CONSTRAINT uq_ledger_idempotency UNIQUE (tenant_id, idempotency_key),
    INDEX idx_ledger_tenant_ref (tenant_id, reference_id)
);