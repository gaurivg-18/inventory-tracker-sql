-- ============================================
-- Inventory Stock Operations
-- Procedure 1: Receive Stock
-- ============================================

CREATE OR REPLACE FUNCTION receive_stock(
    p_product_id BIGINT,
    p_warehouse_id BIGINT,
    p_quantity INTEGER,
    p_notes TEXT DEFAULT NULL
)
RETURNS VOID
LANGUAGE plpgsql
AS $$
BEGIN
    -- Validate quantity
    IF p_quantity IS NULL OR p_quantity <= 0 THEN
        RAISE EXCEPTION
            'Stock receipt quantity must be greater than zero.';
    END IF;

    -- Validate product
    IF NOT EXISTS (
        SELECT 1
        FROM products
        WHERE product_id = p_product_id
    ) THEN
        RAISE EXCEPTION
            'Product ID % does not exist.', p_product_id;
    END IF;

    -- Validate warehouse
    IF NOT EXISTS (
        SELECT 1
        FROM warehouses
        WHERE warehouse_id = p_warehouse_id
    ) THEN
        RAISE EXCEPTION
            'Warehouse ID % does not exist.', p_warehouse_id;
    END IF;

    -- Insert or update inventory
    INSERT INTO inventory (
        product_id,
        warehouse_id,
        quantity_on_hand,
        updated_at
    )
    VALUES (
        p_product_id,
        p_warehouse_id,
        p_quantity,
        CURRENT_TIMESTAMP
    )
    ON CONFLICT (product_id, warehouse_id)
    DO UPDATE SET
        quantity_on_hand =
            inventory.quantity_on_hand
            + EXCLUDED.quantity_on_hand,
        updated_at = CURRENT_TIMESTAMP;

    -- Record stock movement
    INSERT INTO stock_movements (
        product_id,
        warehouse_id,
        movement_type,
        quantity,
        notes
    )
    VALUES (
        p_product_id,
        p_warehouse_id,
        'IN',
        p_quantity,
        p_notes
    );

END;
$$;
-- ============================================
-- Procedure 2: Issue Stock
-- ============================================

CREATE OR REPLACE FUNCTION issue_stock(
    p_product_id BIGINT,
    p_warehouse_id BIGINT,
    p_quantity INTEGER,
    p_notes TEXT DEFAULT NULL
)
RETURNS VOID
LANGUAGE plpgsql
AS $$
DECLARE
    v_current_quantity INTEGER;
BEGIN
    -- Validate quantity
    IF p_quantity IS NULL OR p_quantity <= 0 THEN
        RAISE EXCEPTION
            'Stock issue quantity must be greater than zero.';
    END IF;

    -- Lock the inventory row to prevent concurrent stock issues
    SELECT quantity_on_hand
    INTO v_current_quantity
    FROM inventory
    WHERE product_id = p_product_id
      AND warehouse_id = p_warehouse_id
    FOR UPDATE;

    -- Validate inventory record
    IF NOT FOUND THEN
        RAISE EXCEPTION
            'No inventory record found for product ID % and warehouse ID %.',
            p_product_id, p_warehouse_id;
    END IF;

    -- Check available stock
    IF v_current_quantity < p_quantity THEN
        RAISE EXCEPTION
            'Insufficient stock. Available: %, Requested: %.',
            v_current_quantity, p_quantity;
    END IF;

    -- Reduce inventory
    UPDATE inventory
    SET quantity_on_hand = quantity_on_hand - p_quantity,
        updated_at = CURRENT_TIMESTAMP
    WHERE product_id = p_product_id
      AND warehouse_id = p_warehouse_id;

    -- Record stock movement
    INSERT INTO stock_movements (
        product_id,
        warehouse_id,
        movement_type,
        quantity,
        notes
    )
    VALUES (
        p_product_id,
        p_warehouse_id,
        'OUT',
        p_quantity,
        p_notes
    );

END;
$$;
-- ============================================
-- Procedure 3: Adjust Stock
-- ============================================

CREATE OR REPLACE FUNCTION adjust_stock(
    p_product_id BIGINT,
    p_warehouse_id BIGINT,
    p_quantity INTEGER,
    p_direction VARCHAR(10),
    p_notes TEXT DEFAULT NULL
)
RETURNS VOID
LANGUAGE plpgsql
AS $$
DECLARE
    v_current_quantity INTEGER;
BEGIN
    -- Validate quantity
    IF p_quantity IS NULL OR p_quantity <= 0 THEN
        RAISE EXCEPTION
            'Adjustment quantity must be greater than zero.';
    END IF;

    -- Validate adjustment direction
    IF p_direction IS NULL
       OR p_direction NOT IN ('INCREASE', 'DECREASE') THEN
        RAISE EXCEPTION
            'Invalid adjustment direction. Use INCREASE or DECREASE.';
    END IF;

    -- Lock inventory row
    SELECT quantity_on_hand
    INTO v_current_quantity
    FROM inventory
    WHERE product_id = p_product_id
      AND warehouse_id = p_warehouse_id
    FOR UPDATE;

    IF NOT FOUND THEN
        RAISE EXCEPTION
            'Inventory record not found for product ID % and warehouse ID %.',
            p_product_id, p_warehouse_id;
    END IF;

    -- Prevent negative inventory
    IF p_direction = 'DECREASE'
       AND v_current_quantity < p_quantity THEN
        RAISE EXCEPTION
            'Insufficient stock for adjustment. Available: %, Requested: %.',
            v_current_quantity, p_quantity;
    END IF;

    -- Update inventory
    UPDATE inventory
    SET quantity_on_hand =
        CASE
            WHEN p_direction = 'INCREASE'
                THEN quantity_on_hand + p_quantity
            WHEN p_direction = 'DECREASE'
                THEN quantity_on_hand - p_quantity
        END,
        updated_at = CURRENT_TIMESTAMP
    WHERE product_id = p_product_id
      AND warehouse_id = p_warehouse_id;

    -- Record adjustment movement
    INSERT INTO stock_movements (
        product_id,
        warehouse_id,
        movement_type,
        adjustment_direction,
        quantity,
        notes
    )
    VALUES (
        p_product_id,
        p_warehouse_id,
        'ADJUSTMENT',
        p_direction,
        p_quantity,
        p_notes
    );

END;
$$;