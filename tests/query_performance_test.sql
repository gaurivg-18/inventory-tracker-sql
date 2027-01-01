
-- ============================================
-- INVENTORY TRACKER - QUERY PERFORMANCE ANALYSIS
-- PostgreSQL EXPLAIN ANALYZE
-- ============================================

-- 1. Products with categories
EXPLAIN (ANALYZE, BUFFERS)
SELECT p.product_id, p.product_name, p.sku, p.brand,
       c.category_name, p.selling_price
FROM products p
JOIN categories c ON p.category_id = c.category_id
ORDER BY c.category_name, p.product_name;

-- 2. Current stock by product and warehouse
EXPLAIN (ANALYZE, BUFFERS)
SELECT p.product_name, w.warehouse_name, i.quantity_on_hand
FROM inventory i
JOIN products p ON i.product_id = p.product_id
JOIN warehouses w ON i.warehouse_id = w.warehouse_id
ORDER BY p.product_name, w.warehouse_name;

-- 3. Low-stock products
EXPLAIN (ANALYZE, BUFFERS)
SELECT p.product_name, p.sku, p.reorder_level,
       COALESCE(SUM(i.quantity_on_hand), 0) AS total_stock
FROM products p
LEFT JOIN inventory i ON p.product_id = i.product_id
GROUP BY p.product_id
HAVING COALESCE(SUM(i.quantity_on_hand), 0) <= p.reorder_level
ORDER BY total_stock;

-- 4. Total inventory value
EXPLAIN (ANALYZE, BUFFERS)
SELECT SUM(i.quantity_on_hand * p.default_cost) AS total_inventory_value
FROM inventory i
JOIN products p ON i.product_id = p.product_id;

-- 5. Warehouse-wise stock value
EXPLAIN (ANALYZE, BUFFERS)
SELECT w.warehouse_name,
       SUM(i.quantity_on_hand) AS total_units,
       SUM(i.quantity_on_hand * p.default_cost) AS stock_value
FROM inventory i
JOIN products p ON i.product_id = p.product_id
JOIN warehouses w ON i.warehouse_id = w.warehouse_id
GROUP BY w.warehouse_id, w.warehouse_name
ORDER BY stock_value DESC;

-- 6. Supplier purchase order history
EXPLAIN (ANALYZE, BUFFERS)
SELECT s.supplier_name, po.purchase_order_id,
       po.order_date, po.status
FROM suppliers s
JOIN purchase_orders po ON s.supplier_id = po.supplier_id
ORDER BY po.order_date DESC;

-- 7. Purchase order totals
EXPLAIN (ANALYZE, BUFFERS)
SELECT po.purchase_order_id, s.supplier_name,
       SUM(poi.quantity_ordered * poi.unit_cost) AS order_total
FROM purchase_orders po
JOIN suppliers s ON po.supplier_id = s.supplier_id
JOIN purchase_order_items poi
    ON po.purchase_order_id = poi.purchase_order_id
GROUP BY po.purchase_order_id, s.supplier_name
ORDER BY po.purchase_order_id;

-- 8. Five most valuable products
EXPLAIN (ANALYZE, BUFFERS)
SELECT p.product_name,
       SUM(i.quantity_on_hand) AS total_stock,
       SUM(i.quantity_on_hand * p.default_cost) AS inventory_value
FROM products p
JOIN inventory i ON p.product_id = i.product_id
GROUP BY p.product_id, p.product_name
ORDER BY inventory_value DESC
LIMIT 5;

-- 9. Stock movement analysis
EXPLAIN (ANALYZE, BUFFERS)
SELECT movement_type, COUNT(*) AS movement_count,
       SUM(quantity) AS total_quantity
FROM stock_movements
GROUP BY movement_type
ORDER BY movement_type;

-- 10. Out-of-stock products
EXPLAIN (ANALYZE, BUFFERS)
SELECT p.product_name, p.sku
FROM products p
LEFT JOIN inventory i ON p.product_id = i.product_id
GROUP BY p.product_id
HAVING COALESCE(SUM(i.quantity_on_hand), 0) = 0;

-- ============================================
-- END OF PERFORMANCE ANALYSIS
-- ============================================
