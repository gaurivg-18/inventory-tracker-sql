
BEGIN;

DO $$
DECLARE
    v_initial_quantity INTEGER;
    v_current_quantity INTEGER;
    v_initial_movements BIGINT;
    v_current_movements BIGINT;
BEGIN
    -- Capture the original database state.
    SELECT quantity_on_hand
    INTO v_initial_quantity
    FROM inventory
    WHERE product_id = 1 AND warehouse_id = 1;

    SELECT COUNT(*)
    INTO v_initial_movements
    FROM stock_movements
    WHERE product_id = 1 AND warehouse_id = 1;

    IF v_initial_quantity IS NULL THEN
        RAISE EXCEPTION 'Test setup failed: inventory record not found.';
    END IF;

    RAISE NOTICE 'Starting stock: %', v_initial_quantity;

    -- TEST 1: Receive stock.
    PERFORM receive_stock(1, 1, 7, 'Automated test: receipt');

    SELECT quantity_on_hand INTO v_current_quantity
    FROM inventory
    WHERE product_id = 1 AND warehouse_id = 1;

    IF v_current_quantity <> v_initial_quantity + 7 THEN
        RAISE EXCEPTION 'TEST FAILED: receive_stock()';
    END IF;

    RAISE NOTICE 'PASS: receive_stock()';

    -- TEST 2: Issue stock.
    PERFORM issue_stock(1, 1, 5, 'Automated test: issue');

    SELECT quantity_on_hand INTO v_current_quantity
    FROM inventory
    WHERE product_id = 1 AND warehouse_id = 1;

    IF v_current_quantity <> v_initial_quantity + 2 THEN
        RAISE EXCEPTION 'TEST FAILED: issue_stock()';
    END IF;

    RAISE NOTICE 'PASS: issue_stock()';

    -- TEST 3: Increase stock adjustment.
    PERFORM adjust_stock(1, 1, 3, 'INCREASE', 'Automated test: increase');

    SELECT quantity_on_hand INTO v_current_quantity
    FROM inventory
    WHERE product_id = 1 AND warehouse_id = 1;

    IF v_current_quantity <> v_initial_quantity + 5 THEN
        RAISE EXCEPTION 'TEST FAILED: increase adjustment';
    END IF;

    RAISE NOTICE 'PASS: adjust_stock() INCREASE';

    -- TEST 4: Decrease stock adjustment.
    PERFORM adjust_stock(1, 1, 2, 'DECREASE', 'Automated test: decrease');

    SELECT quantity_on_hand INTO v_current_quantity
    FROM inventory
    WHERE product_id = 1 AND warehouse_id = 1;

    IF v_current_quantity <> v_initial_quantity + 3 THEN
        RAISE EXCEPTION 'TEST FAILED: decrease adjustment';
    END IF;

    RAISE NOTICE 'PASS: adjust_stock() DECREASE';

    -- TEST 5: Invalid receipt quantity.
    BEGIN
        PERFORM receive_stock(1, 1, 0);
        RAISE EXCEPTION 'TEST FAILED: zero receipt quantity was accepted.';
    EXCEPTION WHEN OTHERS THEN
        IF SQLERRM = 'TEST FAILED: zero receipt quantity was accepted.' THEN
            RAISE;
        END IF;
        IF SQLERRM <> 'Stock receipt quantity must be greater than zero.' THEN
            RAISE;
        END IF;
    END;

    RAISE NOTICE 'PASS: invalid receipt quantity rejected';

    -- TEST 6: Invalid product ID.
    BEGIN
        PERFORM receive_stock(999999, 1, 5);
        RAISE EXCEPTION 'TEST FAILED: invalid product was accepted.';
    EXCEPTION WHEN OTHERS THEN
        IF SQLERRM = 'TEST FAILED: invalid product was accepted.' THEN
            RAISE;
        END IF;
        IF SQLERRM <> 'Product ID 999999 does not exist.' THEN
            RAISE;
        END IF;
    END;

    RAISE NOTICE 'PASS: invalid product rejected';

    -- TEST 7: Invalid warehouse ID.
    BEGIN
        PERFORM receive_stock(1, 999999, 5);
        RAISE EXCEPTION 'TEST FAILED: invalid warehouse was accepted.';
    EXCEPTION WHEN OTHERS THEN
        IF SQLERRM = 'TEST FAILED: invalid warehouse was accepted.' THEN
            RAISE;
        END IF;
        IF SQLERRM <> 'Warehouse ID 999999 does not exist.' THEN
            RAISE;
        END IF;
    END;

    RAISE NOTICE 'PASS: invalid warehouse rejected';

    -- TEST 8: Insufficient stock issue.
    BEGIN
        PERFORM issue_stock(1, 1, 999999);
        RAISE EXCEPTION 'TEST FAILED: insufficient stock was accepted.';
    EXCEPTION WHEN OTHERS THEN
        IF SQLERRM = 'TEST FAILED: insufficient stock was accepted.' THEN
            RAISE;
        END IF;
        IF SQLERRM <> format(
            'Insufficient stock. Available: %s, Requested: %s.',
            v_initial_quantity + 3, 999999
        ) THEN
            RAISE;
        END IF;
    END;

    RAISE NOTICE 'PASS: insufficient stock issue rejected';

    -- TEST 9: Invalid adjustment direction.
    BEGIN
        PERFORM adjust_stock(1, 1, 2, 'INVALID');
        RAISE EXCEPTION 'TEST FAILED: invalid direction was accepted.';
    EXCEPTION WHEN OTHERS THEN
        IF SQLERRM = 'TEST FAILED: invalid direction was accepted.' THEN
            RAISE;
        END IF;
        IF SQLERRM <> 'Invalid adjustment direction. Use INCREASE or DECREASE.' THEN
            RAISE;
        END IF;
    END;

    RAISE NOTICE 'PASS: invalid adjustment direction rejected';

    -- TEST 10: Insufficient stock adjustment.
    BEGIN
        PERFORM adjust_stock(1, 1, 999999, 'DECREASE');
        RAISE EXCEPTION 'TEST FAILED: excessive decrease was accepted.';
    EXCEPTION WHEN OTHERS THEN
        IF SQLERRM = 'TEST FAILED: excessive decrease was accepted.' THEN
            RAISE;
        END IF;
        IF SQLERRM <> format(
            'Insufficient stock for adjustment. Available: %s, Requested: %s.',
            v_initial_quantity + 3, 999999
        ) THEN
            RAISE;
        END IF;
    END;

    RAISE NOTICE 'PASS: insufficient stock adjustment rejected';

    -- TEST 11: Issue from a nonexistent inventory record.
    BEGIN
        PERFORM issue_stock(999999, 999999, 1);
        RAISE EXCEPTION 'TEST FAILED: missing inventory was accepted.';
    EXCEPTION WHEN OTHERS THEN
        IF SQLERRM = 'TEST FAILED: missing inventory was accepted.' THEN
            RAISE;
        END IF;
        IF SQLERRM <> 'No inventory record found for product ID 999999 and warehouse ID 999999.' THEN
            RAISE;
        END IF;
    END;

    RAISE NOTICE 'PASS: missing inventory issue rejected';

    -- TEST 12: Verify movement records.
    SELECT COUNT(*)
    INTO v_current_movements
    FROM stock_movements
    WHERE product_id = 1 AND warehouse_id = 1;

    IF v_current_movements <> v_initial_movements + 4 THEN
        RAISE EXCEPTION 'TEST FAILED: stock movement count mismatch.';
    END IF;

    RAISE NOTICE 'PASS: all four successful operations recorded';

    RAISE NOTICE 'ALL TESTS PASSED. Final temporary stock: %',
        v_current_quantity;
END;
$$;

-- Undo every test operation.
ROLLBACK;
