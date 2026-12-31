-- ============================================
-- INVENTORY TRACKER
-- Database Schema
-- PostgreSQL 19
-- ============================================

-- 1. CATEGORIES
CREATE TABLE categories (
    category_id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    category_name VARCHAR(100) NOT NULL UNIQUE,
    description TEXT
);

-- 2. PRODUCTS
CREATE TABLE products (
    product_id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    category_id BIGINT NOT NULL REFERENCES categories(category_id),
    sku VARCHAR(50) NOT NULL UNIQUE,
    product_name VARCHAR(150) NOT NULL,
    brand VARCHAR(100),
    selling_price NUMERIC(12,2) NOT NULL CHECK (selling_price >= 0),
    default_cost NUMERIC(12,2) NOT NULL CHECK (default_cost >= 0),
    reorder_level INTEGER NOT NULL DEFAULT 10 CHECK (reorder_level >= 0),
    is_active BOOLEAN NOT NULL DEFAULT TRUE,
    created_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP
);

-- 3. SUPPLIERS
CREATE TABLE suppliers (
    supplier_id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    supplier_name VARCHAR(150) NOT NULL,
    contact_person VARCHAR(100),
    email VARCHAR(150) UNIQUE,
    phone VARCHAR(20),
    address TEXT
);

-- 4. WAREHOUSES
CREATE TABLE warehouses (
    warehouse_id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    warehouse_name VARCHAR(100) NOT NULL UNIQUE,
    location VARCHAR(200) NOT NULL,
    capacity INTEGER CHECK (capacity IS NULL OR capacity >= 0),
    created_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP
);

-- 5. INVENTORY
CREATE TABLE inventory (
    product_id BIGINT NOT NULL REFERENCES products(product_id),
    warehouse_id BIGINT NOT NULL REFERENCES warehouses(warehouse_id),
    quantity_on_hand INTEGER NOT NULL DEFAULT 0 CHECK (quantity_on_hand >= 0),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,

    PRIMARY KEY (product_id, warehouse_id)
);

-- 6. PURCHASE ORDERS
CREATE TABLE purchase_orders (
    purchase_order_id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    supplier_id BIGINT NOT NULL REFERENCES suppliers(supplier_id),
    order_date DATE NOT NULL DEFAULT CURRENT_DATE,
    expected_delivery_date DATE,
    status VARCHAR(30) NOT NULL DEFAULT 'DRAFT'
        CHECK (status IN (
            'DRAFT',
            'PLACED',
            'PARTIALLY_RECEIVED',
            'RECEIVED',
            'CANCELLED'
        )),
    created_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CHECK (
        expected_delivery_date IS NULL
        OR expected_delivery_date >= order_date
    )
);

-- 7. PURCHASE ORDER ITEMS
CREATE TABLE purchase_order_items (
    order_item_id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    purchase_order_id BIGINT NOT NULL
        REFERENCES purchase_orders(purchase_order_id),
    product_id BIGINT NOT NULL REFERENCES products(product_id),
    quantity_ordered INTEGER NOT NULL CHECK (quantity_ordered > 0),
    quantity_received INTEGER NOT NULL DEFAULT 0,
    unit_cost NUMERIC(12,2) NOT NULL CHECK (unit_cost >= 0),

    UNIQUE (purchase_order_id, product_id),

    CHECK (
        quantity_received >= 0
        AND quantity_received <= quantity_ordered
    )
);

-- 8. STOCK MOVEMENTS
CREATE TABLE stock_movements (
    movement_id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    product_id BIGINT NOT NULL REFERENCES products(product_id),
    warehouse_id BIGINT NOT NULL REFERENCES warehouses(warehouse_id),
    order_item_id BIGINT REFERENCES purchase_order_items(order_item_id),
    movement_type VARCHAR(20) NOT NULL
        CHECK (movement_type IN ('IN', 'OUT', 'ADJUSTMENT')),
    adjustment_direction VARCHAR(10),
    quantity INTEGER NOT NULL CHECK (quantity > 0),
    movement_date TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    notes TEXT,

    CHECK (
        (movement_type = 'ADJUSTMENT'
            AND adjustment_direction IN ('INCREASE', 'DECREASE'))
        OR
        (movement_type IN ('IN', 'OUT')
            AND adjustment_direction IS NULL)
    )
);

-- ============================================
-- INDEXES
-- ============================================

CREATE INDEX idx_products_category
ON products(category_id);

CREATE INDEX idx_inventory_warehouse
ON inventory(warehouse_id);

CREATE INDEX idx_purchase_orders_supplier
ON purchase_orders(supplier_id);

CREATE INDEX idx_purchase_orders_status
ON purchase_orders(status);

CREATE INDEX idx_purchase_order_items_product
ON purchase_order_items(product_id);

CREATE INDEX idx_stock_movements_product
ON stock_movements(product_id);

CREATE INDEX idx_stock_movements_warehouse
ON stock_movements(warehouse_id);

CREATE INDEX idx_stock_movements_date
ON stock_movements(movement_date);

-- ============================================
-- END OF SCHEMA
-- ============================================