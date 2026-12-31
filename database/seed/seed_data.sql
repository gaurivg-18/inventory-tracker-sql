-- ============================================
-- INVENTORY TRACKER - SAMPLE DATA
-- ============================================

-- 1. CATEGORIES
INSERT INTO categories (category_name, description) VALUES
('Laptops', 'Laptops and notebook computers'),
('Smartphones', 'Mobile phones and smartphones'),
('Monitors', 'Computer monitors and displays'),
('Keyboards', 'Wired and wireless keyboards'),
('Accessories', 'Computer and mobile accessories'),
('Networking', 'Routers and networking equipment');

-- 2. SUPPLIERS
INSERT INTO suppliers
(supplier_name, contact_person, email, phone, address) VALUES
('TechSource Distributors', 'Rahul Mehta', 'sales@techsource.example', '9876543210', 'Pune, Maharashtra'),
('Digital World Supplies', 'Priya Shah', 'contact@digitalworld.example', '9876543211', 'Mumbai, Maharashtra'),
('ElectroHub Wholesale', 'Amit Patil', 'orders@electrohub.example', '9876543212', 'Nashik, Maharashtra'),
('PrimeTech Solutions', 'Neha Joshi', 'info@primetech.example', '9876543213', 'Bengaluru, Karnataka');

-- 3. WAREHOUSES
INSERT INTO warehouses (warehouse_name, location, capacity) VALUES
('Pune Central Warehouse', 'Pune, Maharashtra', 5000),
('Mumbai Distribution Center', 'Mumbai, Maharashtra', 4000),
('Nashik Storage Facility', 'Nashik, Maharashtra', 2500);

-- 4. PRODUCTS
INSERT INTO products
(category_id, sku, product_name, brand, selling_price, default_cost, reorder_level)
VALUES
(1, 'LAP-001', 'Dell Inspiron 15', 'Dell', 58999.00, 51000.00, 5),
(1, 'LAP-002', 'HP Pavilion 14', 'HP', 62999.00, 55000.00, 5),
(2, 'PHN-001', 'Samsung Galaxy A55', 'Samsung', 39999.00, 34500.00, 10),
(2, 'PHN-002', 'iPhone 15', 'Apple', 69999.00, 62000.00, 5),
(3, 'MON-001', 'LG UltraWide 29', 'LG', 22999.00, 19000.00, 5),
(3, 'MON-002', 'Samsung 24-inch Monitor', 'Samsung', 12999.00, 10500.00, 8),
(4, 'KEY-001', 'Logitech K380 Keyboard', 'Logitech', 3499.00, 2700.00, 15),
(4, 'KEY-002', 'Dell KB216 Keyboard', 'Dell', 899.00, 600.00, 20),
(5, 'ACC-001', 'Logitech Wireless Mouse', 'Logitech', 1299.00, 850.00, 15),
(6, 'NET-001', 'TP-Link WiFi 6 Router', 'TP-Link', 4999.00, 3800.00, 8);

-- 5. INVENTORY
INSERT INTO inventory
(product_id, warehouse_id, quantity_on_hand)
VALUES
(1, 1, 25),
(1, 2, 10),
(2, 1, 18),
(2, 3, 8),
(3, 1, 40),
(3, 2, 20),
(4, 2, 15),
(4, 3, 5),
(5, 1, 12),
(5, 2, 7),
(6, 1, 20),
(7, 1, 50),
(7, 3, 15),
(8, 2, 60),
(9, 1, 75),
(9, 2, 30),
(10, 3, 22);

-- 6. PURCHASE ORDERS
INSERT INTO purchase_orders
(supplier_id, order_date, expected_delivery_date, status)
VALUES
(1, '2026-12-10', '2026-12-20', 'RECEIVED'),
(2, '2026-12-15', '2027-01-05', 'PLACED'),
(3, '2026-12-18', '2027-01-02', 'PARTIALLY_RECEIVED'),
(4, '2026-12-20', '2027-01-10', 'DRAFT');

-- 7. PURCHASE ORDER ITEMS
INSERT INTO purchase_order_items
(purchase_order_id, product_id, quantity_ordered, quantity_received, unit_cost)
VALUES
(1, 1, 10, 10, 50000.00),
(1, 3, 20, 20, 33000.00),
(2, 5, 15, 0, 18500.00),
(2, 6, 25, 0, 10000.00),
(3, 7, 30, 10, 2600.00),
(3, 9, 40, 20, 800.00),
(4, 10, 12, 0, 3700.00);

-- 8. STOCK MOVEMENTS
INSERT INTO stock_movements
(product_id, warehouse_id, order_item_id, movement_type, quantity, notes)
VALUES
(1, 1, 1, 'IN', 10, 'Purchase order received'),
(3, 1, 2, 'IN', 20, 'Purchase order received'),
(7, 3, 5, 'IN', 10, 'Partial purchase order received'),
(9, 1, 6, 'IN', 20, 'Partial purchase order received'),
(4, 2, NULL, 'OUT', 2, 'Customer sales'),
(8, 2, NULL, 'OUT', 5, 'Customer sales');

-- ============================================
-- END OF SAMPLE DATA
-- ============================================