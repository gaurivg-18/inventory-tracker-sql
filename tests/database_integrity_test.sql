
BEGIN;

-- Helper: verifies that a SQL statement raises the expected SQLSTATE.
CREATE OR REPLACE FUNCTION pg_temp.expect_violation(
    test_name TEXT,
    test_sql TEXT,
    expected_state TEXT
)
RETURNS VOID
LANGUAGE plpgsql
AS $$
DECLARE
    actual_state TEXT;
BEGIN
    BEGIN
        EXECUTE test_sql;
    EXCEPTION WHEN OTHERS THEN
        GET STACKED DIAGNOSTICS actual_state = RETURNED_SQLSTATE;

        IF actual_state = expected_state THEN
            RAISE NOTICE 'PASS: %', test_name;
            RETURN;
        ELSE
            RAISE EXCEPTION
                'TEST FAILED: %. Expected SQLSTATE %, received %',
                test_name, expected_state, actual_state;
        END IF;
    END;

    RAISE EXCEPTION
        'TEST FAILED: %. Statement did not raise an error.',
        test_name;
END;
$$;

DO $$
DECLARE
    v_cat1 BIGINT;
    v_cat2 BIGINT;
    v_product BIGINT;
    v_product2 BIGINT;
    v_supplier BIGINT;
    v_supplier2 BIGINT;
    v_warehouse BIGINT;
    v_warehouse2 BIGINT;
    v_inventory_product BIGINT;
    v_inventory_warehouse BIGINT;
    v_purchase_order BIGINT;
    v_purchase_order_item BIGINT;
    v_purchase_order_item2 BIGINT;
    v_stock_movement BIGINT;
BEGIN
    -- Obtain existing records for safe, temporary test updates.
    SELECT category_id INTO v_cat1
    FROM categories ORDER BY category_id LIMIT 1;

    SELECT category_id INTO v_cat2
    FROM categories ORDER BY category_id LIMIT 1 OFFSET 1;

    SELECT product_id INTO v_product
    FROM products ORDER BY product_id LIMIT 1;

    SELECT product_id INTO v_product2
    FROM products ORDER BY product_id LIMIT 1 OFFSET 1;

    SELECT supplier_id INTO v_supplier
    FROM suppliers ORDER BY supplier_id LIMIT 1;

    SELECT supplier_id INTO v_supplier2
    FROM suppliers
    WHERE email IS NOT NULL
    ORDER BY supplier_id LIMIT 1;

    SELECT supplier_id INTO v_supplier
    FROM suppliers
    WHERE email IS NOT NULL
    ORDER BY supplier_id LIMIT 1 OFFSET 1;

    SELECT warehouse_id INTO v_warehouse
    FROM warehouses ORDER BY warehouse_id LIMIT 1;

    SELECT warehouse_id INTO v_warehouse2
    FROM warehouses ORDER BY warehouse_id LIMIT 1 OFFSET 1;

    SELECT product_id, warehouse_id
    INTO v_inventory_product, v_inventory_warehouse
    FROM inventory LIMIT 1;

    SELECT purchase_order_id INTO v_purchase_order
    FROM purchase_orders ORDER BY purchase_order_id LIMIT 1;

    SELECT order_item_id INTO v_purchase_order_item
    FROM purchase_order_items ORDER BY order_item_id LIMIT 1;

    SELECT order_item_id INTO v_purchase_order_item2
    FROM purchase_order_items ORDER BY order_item_id LIMIT 1 OFFSET 1;

    SELECT movement_id INTO v_stock_movement
    FROM stock_movements ORDER BY movement_id LIMIT 1;

    IF v_cat1 IS NULL OR v_cat2 IS NULL
       OR v_product IS NULL OR v_product2 IS NULL
       OR v_supplier IS NULL OR v_supplier2 IS NULL
       OR v_warehouse IS NULL OR v_warehouse2 IS NULL
       OR v_inventory_product IS NULL
       OR v_purchase_order IS NULL
       OR v_purchase_order_item IS NULL
       OR v_purchase_order_item2 IS NULL
       OR v_stock_movement IS NULL THEN
        RAISE EXCEPTION
            'TEST SETUP FAILED: Required seed records are missing.';
    END IF;

    -- ==========================================
    -- 1. UNIQUE CONSTRAINT TESTS
    -- SQLSTATE 23505
    -- ==========================================

    PERFORM pg_temp.expect_violation(
        'Duplicate category name rejected',
        format(
            'UPDATE categories SET category_name =
             (SELECT category_name FROM categories WHERE category_id = %s)
             WHERE category_id = %s',
            v_cat2, v_cat1
        ),
        '23505'
    );

    PERFORM pg_temp.expect_violation(
        'Duplicate product SKU rejected',
        format(
            'UPDATE products SET sku =
             (SELECT sku FROM products WHERE product_id = %s)
             WHERE product_id = %s',
            v_product2, v_product
        ),
        '23505'
    );

    PERFORM pg_temp.expect_violation(
        'Duplicate supplier email rejected',
        format(
            'UPDATE suppliers SET email =
             (SELECT email FROM suppliers WHERE supplier_id = %s)
             WHERE supplier_id = %s',
            v_supplier, v_supplier2
        ),
        '23505'
    );

    PERFORM pg_temp.expect_violation(
        'Duplicate warehouse name rejected',
        format(
            'UPDATE warehouses SET warehouse_name =
             (SELECT warehouse_name FROM warehouses WHERE warehouse_id = %s)
             WHERE warehouse_id = %s',
            v_warehouse2, v_warehouse
        ),
        '23505'
    );

    PERFORM pg_temp.expect_violation(
        'Duplicate purchase order product pair rejected',
        format(
            'UPDATE purchase_order_items
             SET (purchase_order_id, product_id) =
             (SELECT purchase_order_id, product_id
              FROM purchase_order_items WHERE order_item_id = %s)
             WHERE order_item_id = %s',
            v_purchase_order_item2, v_purchase_order_item
        ),
        '23505'
    );

    -- ==========================================
    -- 2. FOREIGN KEY CONSTRAINT TESTS
    -- SQLSTATE 23503
    -- ==========================================

    PERFORM pg_temp.expect_violation(
        'Invalid product category rejected',
        format(
            'UPDATE products SET category_id = 9223372036854770000
             WHERE product_id = %s', v_product
        ),
        '23503'
    );

    PERFORM pg_temp.expect_violation(
        'Invalid inventory product rejected',
        format(
            'UPDATE inventory SET product_id = 9223372036854770000
             WHERE product_id = %s AND warehouse_id = %s',
            v_inventory_product, v_inventory_warehouse
        ),
        '23503'
    );

    PERFORM pg_temp.expect_violation(
        'Invalid inventory warehouse rejected',
        format(
            'UPDATE inventory SET warehouse_id = 9223372036854770000
             WHERE product_id = %s AND warehouse_id = %s',
            v_inventory_product, v_inventory_warehouse
        ),
        '23503'
    );

    PERFORM pg_temp.expect_violation(
        'Invalid purchase order supplier rejected',
        format(
            'UPDATE purchase_orders SET supplier_id = 9223372036854770000
             WHERE purchase_order_id = %s', v_purchase_order
        ),
        '23503'
    );

    PERFORM pg_temp.expect_violation(
        'Invalid purchase order item order rejected',
        format(
            'UPDATE purchase_order_items
             SET purchase_order_id = 9223372036854770000
             WHERE order_item_id = %s', v_purchase_order_item
        ),
        '23503'
    );

    PERFORM pg_temp.expect_violation(
        'Invalid purchase order item product rejected',
        format(
            'UPDATE purchase_order_items
             SET product_id = 9223372036854770000
             WHERE order_item_id = %s', v_purchase_order_item
        ),
        '23503'
    );

    PERFORM pg_temp.expect_violation(
        'Invalid stock movement product rejected',
        format(
            'UPDATE stock_movements SET product_id = 9223372036854770000
             WHERE movement_id = %s', v_stock_movement
        ),
        '23503'
    );

    PERFORM pg_temp.expect_violation(
        'Invalid stock movement warehouse rejected',
        format(
            'UPDATE stock_movements SET warehouse_id = 9223372036854770000
             WHERE movement_id = %s', v_stock_movement
        ),
        '23503'
    );

    PERFORM pg_temp.expect_violation(
        'Invalid stock movement order item rejected',
        format(
            'UPDATE stock_movements SET order_item_id = 9223372036854770000
             WHERE movement_id = %s', v_stock_movement
        ),
        '23503'
    );

    -- ==========================================
    -- 3. CHECK CONSTRAINT TESTS
    -- SQLSTATE 23514
    -- ==========================================

    PERFORM pg_temp.expect_violation(
        'Negative inventory quantity rejected',
        format(
            'UPDATE inventory SET quantity_on_hand = -1
             WHERE product_id = %s AND warehouse_id = %s',
            v_inventory_product, v_inventory_warehouse
        ),
        '23514'
    );

    PERFORM pg_temp.expect_violation(
        'Negative selling price rejected',
        format(
            'UPDATE products SET selling_price = -1
             WHERE product_id = %s', v_product
        ),
        '23514'
    );

    PERFORM pg_temp.expect_violation(
        'Negative default cost rejected',
        format(
            'UPDATE products SET default_cost = -1
             WHERE product_id = %s', v_product
        ),
        '23514'
    );

    PERFORM pg_temp.expect_violation(
        'Negative reorder level rejected',
        format(
            'UPDATE products SET reorder_level = -1
             WHERE product_id = %s', v_product
        ),
        '23514'
    );

    PERFORM pg_temp.expect_violation(
        'Negative warehouse capacity rejected',
        format(
            'UPDATE warehouses SET capacity = -1
             WHERE warehouse_id = %s', v_warehouse
        ),
        '23514'
    );

    PERFORM pg_temp.expect_violation(
        'Invalid purchase order status rejected',
        format(
            'UPDATE purchase_orders SET status = ''INVALID''
             WHERE purchase_order_id = %s', v_purchase_order
        ),
        '23514'
    );

    PERFORM pg_temp.expect_violation(
        'Delivery date before order date rejected',
        format(
            'UPDATE purchase_orders
             SET expected_delivery_date = order_date - 1
             WHERE purchase_order_id = %s', v_purchase_order
        ),
        '23514'
    );

    PERFORM pg_temp.expect_violation(
        'Zero ordered quantity rejected',
        format(
            'UPDATE purchase_order_items SET quantity_ordered = 0
             WHERE order_item_id = %s', v_purchase_order_item
        ),
        '23514'
    );

    PERFORM pg_temp.expect_violation(
        'Negative received quantity rejected',
        format(
            'UPDATE purchase_order_items SET quantity_received = -1
             WHERE order_item_id = %s', v_purchase_order_item
        ),
        '23514'
    );

    PERFORM pg_temp.expect_violation(
        'Received quantity above ordered quantity rejected',
        format(
            'UPDATE purchase_order_items
             SET quantity_received = quantity_ordered + 1
             WHERE order_item_id = %s', v_purchase_order_item
        ),
        '23514'
    );

    PERFORM pg_temp.expect_violation(
        'Negative purchase order item cost rejected',
        format(
            'UPDATE purchase_order_items SET unit_cost = -1
             WHERE order_item_id = %s', v_purchase_order_item
        ),
        '23514'
    );

    PERFORM pg_temp.expect_violation(
        'Invalid stock movement type rejected',
        format(
            'UPDATE stock_movements SET movement_type = ''INVALID''
             WHERE movement_id = %s', v_stock_movement
        ),
        '23514'
    );

    PERFORM pg_temp.expect_violation(
        'Zero stock movement quantity rejected',
        format(
            'UPDATE stock_movements SET quantity = 0
             WHERE movement_id = %s', v_stock_movement
        ),
        '23514'
    );

    PERFORM pg_temp.expect_violation(
        'Invalid adjustment direction rejected',
        format(
            'UPDATE stock_movements
             SET movement_type = ''ADJUSTMENT'',
                 adjustment_direction = ''INVALID''
             WHERE movement_id = %s', v_stock_movement
        ),
        '23514'
    );

    -- ==========================================
    -- 4. NOT NULL CONSTRAINT TESTS
    -- SQLSTATE 23502
    -- ==========================================

    PERFORM pg_temp.expect_violation(
        'NULL category name rejected',
        format(
            'UPDATE categories SET category_name = NULL
             WHERE category_id = %s', v_cat1
        ),
        '23502'
    );

    PERFORM pg_temp.expect_violation(
        'NULL product SKU rejected',
        format(
            'UPDATE products SET sku = NULL
             WHERE product_id = %s', v_product
        ),
        '23502'
    );

    PERFORM pg_temp.expect_violation(
        'NULL supplier name rejected',
        format(
            'UPDATE suppliers SET supplier_name = NULL
             WHERE supplier_id = %s', v_supplier
        ),
        '23502'
    );

    PERFORM pg_temp.expect_violation(
        'NULL warehouse location rejected',
        format(
            'UPDATE warehouses SET location = NULL
             WHERE warehouse_id = %s', v_warehouse
        ),
        '23502'
    );

    PERFORM pg_temp.expect_violation(
        'NULL inventory quantity rejected',
        format(
            'UPDATE inventory SET quantity_on_hand = NULL
             WHERE product_id = %s AND warehouse_id = %s',
            v_inventory_product, v_inventory_warehouse
        ),
        '23502'
    );

    PERFORM pg_temp.expect_violation(
        'NULL purchase order status rejected',
        format(
            'UPDATE purchase_orders SET status = NULL
             WHERE purchase_order_id = %s', v_purchase_order
        ),
        '23502'
    );

    PERFORM pg_temp.expect_violation(
        'NULL purchase order item cost rejected',
        format(
            'UPDATE purchase_order_items SET unit_cost = NULL
             WHERE order_item_id = %s', v_purchase_order_item
        ),
        '23502'
    );

    PERFORM pg_temp.expect_violation(
        'NULL stock movement type rejected',
        format(
            'UPDATE stock_movements SET movement_type = NULL
             WHERE movement_id = %s', v_stock_movement
        ),
        '23502'
    );

    RAISE NOTICE 'ALL DATABASE INTEGRITY TESTS PASSED.';
END;
$$;

ROLLBACK;
