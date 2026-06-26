
-- ----------------------------------------------------------------------------
-- 1. ORDER PLACEMENT (Stock Quantity Conflict)
-- Location: routes/customer.js (POST /api/customer/orders)
-- Isolation Level: DEFAULT (REPEATABLE READ) + row-level FOR UPDATE locks
-- ----------------------------------------------------------------------------
START TRANSACTION;

-- Lock the customer row to prevent concurrent orders by the same user
SELECT * FROM customer WHERE auth_id = 'user_auth_id' FOR UPDATE;

-- Loop through each item in the cart and lock it
SELECT item_id, name, availability_quantity 
FROM menu_items 
WHERE item_id = 1 AND restaurant_id = 10 
FOR UPDATE;

-- [FAILURE PATH]: If availability_quantity < requested_quantity
-- ROLLBACK;

-- [SUCCESS PATH]: If sufficient stock:
INSERT INTO orders (customer_id, restaurant_id, status, delivery_charges, total_amount, customer_address) 
VALUES (1, 10, 'PLACED', 30, 500, 'Customer Address');

INSERT INTO order_items (order_id, item_id, quantity) VALUES (100, 1, 2);
UPDATE menu_items SET availability_quantity = availability_quantity - 2 WHERE item_id = 1;

COMMIT;

-- ----------------------------------------------------------------------------
-- 2. ORDER CANCELLATION (Order Status Conflict)
-- Location: routes/customer.js (PUT /api/customer/orders/:id/cancel)
-- Isolation Level: DEFAULT (REPEATABLE READ) + row-level FOR UPDATE locks
-- ----------------------------------------------------------------------------
START TRANSACTION;

-- Lock the specific order to prevent the restaurant from updating its status simultaneously
SELECT order_id, status, customer_id 
FROM orders 
WHERE order_id = 100 
FOR UPDATE;

-- [FAILURE PATH]: If status is already 'PREPARING' or beyond (was updated concurrently)
-- ROLLBACK;

-- [SUCCESS PATH]: If status is still 'PLACED' or 'CONFIRMED'
UPDATE orders SET status = 'CANCELLED' WHERE order_id = 100;

COMMIT;

-- ----------------------------------------------------------------------------
-- 3. PAYMENT PROCESSING (Duplicate Payment Prevention)
-- Location: routes/customer.js (POST /api/customer/payments)
-- Isolation Level: DEFAULT (REPEATABLE READ) + row-level FOR UPDATE locks
-- ----------------------------------------------------------------------------
START TRANSACTION;

-- Lock the order row
SELECT status FROM orders WHERE order_id = 100 FOR UPDATE;

-- Re-check if a payment already exists:
SELECT payment_id FROM payment WHERE order_id = 100;

-- [FAILURE PATH]: If existing payment length > 0 (paid concurrently)
-- ROLLBACK;

-- [SUCCESS PATH]: If no payment exists
INSERT INTO payment (order_id, customer_id, amount, payment_method, status) 
VALUES (100, 1, 500, 'CREDIT_CARD', 'COMPLETED');

UPDATE orders SET status = 'CONFIRMED' WHERE order_id = 100;

COMMIT;

-- ----------------------------------------------------------------------------
-- 4. DELIVERY PARTNER ASSIGNMENT (Double Assignment Conflict)
-- Location: routes/delivery.js (POST /api/delivery/accept/:orderId)
-- Isolation Level: SERIALIZABLE + row-level FOR UPDATE locks
-- ----------------------------------------------------------------------------
SET TRANSACTION ISOLATION LEVEL SERIALIZABLE;
START TRANSACTION;

-- Lock the delivery partner row to prevent two orders from grabbing them at once
SELECT dp_id, is_available 
FROM delivery_partner 
WHERE dp_id = 5 
FOR UPDATE;

-- [FAILURE PATH]: If is_available = 0 (partner was grabbed by a concurrently committing transaction)
-- ROLLBACK;

-- Check if order is already assigned
SELECT delivery_id FROM deliveries WHERE order_id = 100 AND status IN ('ASSIGNED','PICKED_UP');

-- [FAILURE PATH]: If order is already assigned
-- ROLLBACK;

-- [SUCCESS PATH]:
INSERT INTO deliveries (order_id, dp_id, status) VALUES (100, 5, 'ASSIGNED');
UPDATE delivery_partner SET is_available = 0 WHERE dp_id = 5;

COMMIT;

-- ----------------------------------------------------------------------------
-- 5. UPDATE ORDER STATUS (Restaurant modifying status)
-- Location: routes/restaurant.js (PUT /api/restaurant/orders/:orderId/status)
-- Isolation Level: DEFAULT (REPEATABLE READ) + row-level FOR UPDATE locks
-- ----------------------------------------------------------------------------
START TRANSACTION;

-- Lock the order row to prevent customer from canceling while we update
SELECT *
FROM orders 
WHERE order_id = 100
FOR UPDATE;

-- [FAILURE PATH]: If order is 'CANCELLED' (customer cancelled it concurrently)
-- ROLLBACK;

-- [SUCCESS PATH]:
UPDATE orders SET status = 'PREPARING' WHERE order_id = 100;

COMMIT;

-- ----------------------------------------------------------------------------
-- 6. MENU ITEM PRICE & STOCK UPDATE (Consistency Conflict with Orders)
-- Location: routes/restaurant.js (PUT /api/restaurant/menu/:itemId)
-- Isolation Level: SERIALIZABLE + row-level FOR UPDATE locks
-- ----------------------------------------------------------------------------
SET TRANSACTION ISOLATION LEVEL SERIALIZABLE;
START TRANSACTION;

-- Lock the menu item so that any concurrent order placements (Transaction #1) 
-- will BLOCK until this price/stock update is finalized.
SELECT item_id FROM menu_items WHERE item_id = 1 FOR UPDATE;

-- [SUCCESS PATH]: Always commits unless there is a rare DB connection error
UPDATE menu_items 
SET name = 'New Item Name', price = 250, is_vegetarian = 1, 
    preparation_time = 20, description = 'Updated Description', 
    availability_quantity = 50, is_available = 1 
WHERE item_id = 1;

COMMIT;
