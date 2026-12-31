-- ============================================
-- INVENTORY TRACKER - BUSINESS REPORTS
-- ============================================

-- 1. Display all products with their categories
SELECT
    p.product_id,
    p.product_name,
    p.sku,
    p.brand,
    c.category_name,
    p.selling_price
FROM products p
JOIN categories c
    ON p.category_id = c.category_id
ORDER BY c.category_name, p.product_name;


-- 2. Display current stock of every product
SELECT
    p.product_name,
    w.warehouse_name,
    i.quantity_on_hand
FROM inventory i
JOIN products p ON i.product_id = p.product_id
JOIN warehouses w ON i.warehouse_id = w.warehouse_id
ORDER BY p.product_name, w.warehouse_name;


-- 3. Identify products with low stock
SELECT
    p.product_name,
    p.sku,
    p.reorder_level,
    COALESCE(SUM(i.quantity_on_hand), 0) AS total_stock
FROM products p
LEFT JOIN inventory i ON p.product_id = i.product_id
GROUP BY p.product_id
HAVING COALESCE(SUM(i.quantity_on_hand), 0) <= p.reorder_level
ORDER BY total_stock;


-- 4. Calculate total inventory value
SELECT
    SUM(i.quantity_on_hand * p.default_cost) AS total_inventory_value
FROM inventory i
JOIN products p ON i.product_id = p.product_id;


-- 5. Calculate stock value warehouse-wise
SELECT
    w.warehouse_name,
    SUM(i.quantity_on_hand) AS total_units,
    SUM(i.quantity_on_hand * p.default_cost) AS stock_value
FROM inventory i
JOIN products p ON i.product_id = p.product_id
JOIN warehouses w ON i.warehouse_id = w.warehouse_id
GROUP BY w.warehouse_id, w.warehouse_name
ORDER BY stock_value DESC;


-- 6. Display supplier purchase order history
SELECT
    s.supplier_name,
    po.purchase_order_id,
    po.order_date,
    po.status
FROM suppliers s
JOIN purchase_orders po
    ON s.supplier_id = po.supplier_id
ORDER BY po.order_date DESC;


-- 7. Calculate purchase order totals
SELECT
    po.purchase_order_id,
    s.supplier_name,
    SUM(poi.quantity_ordered * poi.unit_cost) AS order_total
FROM purchase_orders po
JOIN suppliers s ON po.supplier_id = s.supplier_id
JOIN purchase_order_items poi
    ON po.purchase_order_id = poi.purchase_order_id
GROUP BY po.purchase_order_id, s.supplier_name
ORDER BY po.purchase_order_id;


-- 8. Find the five most valuable products
SELECT
    p.product_name,
    SUM(i.quantity_on_hand) AS total_stock,
    SUM(i.quantity_on_hand * p.default_cost) AS inventory_value
FROM products p
JOIN inventory i ON p.product_id = i.product_id
GROUP BY p.product_id, p.product_name
ORDER BY inventory_value DESC
LIMIT 5;


-- 9. Analyse stock movements
SELECT
    movement_type,
    COUNT(*) AS movement_count,
    SUM(quantity) AS total_quantity
FROM stock_movements
GROUP BY movement_type
ORDER BY movement_type;


-- 10. Display products that are out of stock
SELECT
    p.product_name,
    p.sku
FROM products p
LEFT JOIN inventory i ON p.product_id = i.product_id
GROUP BY p.product_id
HAVING COALESCE(SUM(i.quantity_on_hand), 0) = 0;


-- ============================================
-- END OF BUSINESS REPORTS
-- ============================================