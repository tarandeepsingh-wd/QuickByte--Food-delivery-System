

-- Transaction 1: Order Placement

DROP PROCEDURE IF EXISTS SP_PlaceOrder;

CREATE PROCEDURE SP_PlaceOrder(
    IN p_customer_id INT,
    IN p_restaurant_id INT,
    IN p_item_id INT,
    IN p_quantity INT,
    IN p_delivery_charges DECIMAL(10,2),
    IN p_total_amount DECIMAL(10,2),
    IN p_customer_address VARCHAR(255),
    OUT p_order_id INT
)
BEGIN
    DECLARE v_available_qty INT;

    DECLARE EXIT HANDLER FOR SQLEXCEPTION 
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;

    START TRANSACTION;

    SELECT availability_quantity 
    INTO v_available_qty 
    FROM menu_items 
    WHERE item_id = p_item_id 
    AND restaurant_id = p_restaurant_id 
    FOR UPDATE;

    IF v_available_qty >= p_quantity THEN

        INSERT INTO orders (
            customer_id,
            restaurant_id,
            status,
            delivery_charges,
            total_amount,
            customer_address
        ) 
        VALUES (
            p_customer_id,
            p_restaurant_id,
            'PLACED',
            p_delivery_charges,
            p_total_amount,
            p_customer_address
        );

        SET p_order_id = LAST_INSERT_ID();

        INSERT INTO order_items (
            order_id,
            item_id,
            quantity
        ) 
        VALUES (
            p_order_id,
            p_item_id,
            p_quantity
        );

        UPDATE menu_items 
        SET availability_quantity = availability_quantity - p_quantity 
        WHERE item_id = p_item_id;

        COMMIT;

    ELSE

        ROLLBACK;

        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Insufficient stock. Order aborted.';

    END IF;

END //



-- Transaction 2: Order Cancellation

DROP PROCEDURE IF EXISTS SP_CancelOrder;

CREATE PROCEDURE SP_CancelOrder(
    IN p_order_id INT,
    IN p_customer_id INT
)
BEGIN
    DECLARE v_status VARCHAR(50);
    DECLARE v_owner INT;

    DECLARE EXIT HANDLER FOR SQLEXCEPTION 
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;

    START TRANSACTION;

    SELECT status, customer_id 
    INTO v_status, v_owner
    FROM orders 
    WHERE order_id = p_order_id 
    FOR UPDATE;

    IF v_owner != p_customer_id THEN

        ROLLBACK;

        SIGNAL SQLSTATE '45000' 
        SET MESSAGE_TEXT = 'Unauthorized to cancel this order.';

    END IF;

    IF v_status = 'PLACED' 
       OR v_status = 'CONFIRMED' THEN

        UPDATE orders 
        SET status = 'CANCELLED' 
        WHERE order_id = p_order_id;

        COMMIT;

    ELSE

        ROLLBACK;

        SIGNAL SQLSTATE '45000' 
        SET MESSAGE_TEXT = 'Cannot cancel: Order already processing.';

    END IF;

END //



-- Transaction 3: Delivery Partner Assignment

DROP PROCEDURE IF EXISTS SP_AssignDeliveryPartner;

CREATE PROCEDURE SP_AssignDeliveryPartner(
    IN p_order_id INT,
    IN p_dp_id INT
)
BEGIN
    DECLARE v_is_available INT;
    DECLARE v_assigned_already INT DEFAULT 0;

    DECLARE EXIT HANDLER FOR SQLEXCEPTION 
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;

    SET TRANSACTION ISOLATION LEVEL SERIALIZABLE;

    START TRANSACTION;

    SELECT is_available 
    INTO v_is_available 
    FROM delivery_partner 
    WHERE dp_id = p_dp_id 
    FOR UPDATE;

    IF v_is_available = 0 THEN

        ROLLBACK;

        SIGNAL SQLSTATE '45000' 
        SET MESSAGE_TEXT = 'Partner not available.';

    END IF;

    SELECT COUNT(*) 
    INTO v_assigned_already
    FROM deliveries 
    WHERE order_id = p_order_id 
    AND status IN ('ASSIGNED', 'PICKED_UP');

    IF v_assigned_already > 0 THEN

        ROLLBACK;

        SIGNAL SQLSTATE '45000' 
        SET MESSAGE_TEXT = 'Order already assigned.';

    ELSE

        INSERT INTO deliveries (
            order_id,
            dp_id,
            status
        ) 
        VALUES (
            p_order_id,
            p_dp_id,
            'ASSIGNED'
        );

        UPDATE delivery_partner 
        SET is_available = 0 
        WHERE dp_id = p_dp_id;

        COMMIT;

    END IF;

END //



-- Transaction 4: Menu Item Update

DROP PROCEDURE IF EXISTS SP_UpdateMenuItem;

CREATE PROCEDURE SP_UpdateMenuItem(
    IN p_item_id INT,
    IN p_name VARCHAR(255),
    IN p_price DECIMAL(10,2),
    IN p_is_veg TINYINT,
    IN p_prep_time INT,
    IN p_desc TEXT,
    IN p_qty INT,
    IN p_is_available TINYINT
)
BEGIN

    DECLARE EXIT HANDLER FOR SQLEXCEPTION 
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;

    SET TRANSACTION ISOLATION LEVEL SERIALIZABLE;

    START TRANSACTION;

    SELECT item_id 
    FROM menu_items 
    WHERE item_id = p_item_id 
    FOR UPDATE;

    UPDATE menu_items 
    SET name = p_name,
        price = p_price,
        is_vegetarian = p_is_veg,
        preparation_time = p_prep_time,
        description = p_desc,
        availability_quantity = p_qty,
        is_available = p_is_available
    WHERE item_id = p_item_id;

    COMMIT;

END //

DELIMITER ;