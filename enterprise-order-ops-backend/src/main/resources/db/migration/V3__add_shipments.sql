-- V3__add_shipments.sql
-- Adds shipment/fulfillment tracking decoupled from financial order state

CREATE TABLE shipments (
                           id BIGINT AUTO_INCREMENT PRIMARY KEY,
                           tenant_id VARCHAR(64) NOT NULL,
                           order_id BIGINT NOT NULL,
                           shipment_number VARCHAR(64) NOT NULL,
                           status VARCHAR(32) NOT NULL DEFAULT 'PENDING',
                           carrier VARCHAR(64) NULL,
                           tracking_number VARCHAR(128) NULL,
                           shipped_at TIMESTAMP NULL,
                           delivered_at TIMESTAMP NULL,
                           version BIGINT NOT NULL DEFAULT 0,
                           created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
                           updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,

                           CONSTRAINT fk_shipments_tenant
                               FOREIGN KEY (tenant_id) REFERENCES tenants (id),
                           CONSTRAINT fk_shipments_order
                               FOREIGN KEY (order_id) REFERENCES orders (id),
                           CONSTRAINT uq_shipments_tenant_shipment_number
                               UNIQUE (tenant_id, shipment_number),
                           CONSTRAINT chk_shipments_status
                               CHECK (status IN (
                                                 'PENDING',
                                                 'PACKED',
                                                 'SHIPPED',
                                                 'IN_TRANSIT',
                                                 'DELIVERED',
                                                 'RETURNED_TO_SENDER'
                                   ))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE INDEX idx_shipments_tenant_order
    ON shipments (tenant_id, order_id);

CREATE INDEX idx_shipments_tenant_status
    ON shipments (tenant_id, status);

CREATE INDEX idx_shipments_tracking
    ON shipments (tenant_id, tracking_number);

-- Link order line items to a shipment (nullable until fulfilled/assigned)
ALTER TABLE order_items
    ADD COLUMN shipment_id BIGINT NULL AFTER serialized_unit_id,
    ADD CONSTRAINT fk_order_items_shipment
        FOREIGN KEY (shipment_id) REFERENCES shipments (id);

CREATE INDEX idx_order_items_shipment
    ON order_items (shipment_id);