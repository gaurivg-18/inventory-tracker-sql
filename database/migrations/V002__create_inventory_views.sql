-- ============================================
-- INVENTORY TRACKER - SQL VIEWS
-- ============================================

-- 1. Current inventory by product and warehouse
CREATE OR REPLACE VIEW v_current_inventory AS
SELECT
    p.product_id,
    p.product_name,
    p.sku,
    c.category_name,
    w.warehouse_id,
    w.warehouse_name,
    i.quantity_on_hand
FROM inventory i
JOIN products p ON i.product_id = p.product_id
JOIN categories c ON p.category_id = c.category_id
JOIN warehouses w ON i.warehouse_id = w.warehouse_id;


-- 2. Total stock and value per product
CREATE OR REPLACE VIEW v_product_stock_summary AS
SELECT
    p.product_id,
    p.product_name,
    p.sku,
    COALESCE(SUM(i.quantity_on_hand), 0) AS total_stock,
    COALESCE(SUM(i.quantity_on_hand * p.default_cost), 0) AS inventory_value
FROM products p
LEFT JOIN inventory i ON p.product_id = i.product_id
GROUP BY p.product_id, p.product_name, p.sku;


-- 3. Total stock and value per warehouse
CREATE OR REPLACE VIEW v_warehouse_stock_summary AS
SELECT
    w.warehouse_id,
    w.warehouse_name,
    COALESCE(SUM(i.quantity_on_hand), 0) AS total_units,
    COALESCE(SUM(i.quantity_on_hand * p.default_cost), 0) AS stock_value
FROM warehouses w
LEFT JOIN inventory i ON w.warehouse_id = i.warehouse_id
LEFT JOIN products p ON i.product_id = p.product_id
GROUP BY w.warehouse_id, w.warehouse_name;


-- ============================================
-- END OF VIEWS
-- ============================================