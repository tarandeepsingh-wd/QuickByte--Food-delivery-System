# Database Concurrency Implementation Report

This document outlines exactly where **Atomicity**, **Row-Level Locking (Pessimistic Locking)**, and **Serialization** have been implemented across the QuickByte platform to prevent race conditions and ensure data integrity.

> [!NOTE]
> All implementations below strictly rely on `await conn.beginTransaction()`, `await conn.commit()`, and `await conn.rollback()` for Atomicity.

## 1. Order Placement (Stock Concurrency)
**File:** `routes/customer.js` (`POST /orders`)
- **Atomicity:** Ensures that creating the order, inserting multiple items, and deducting stock happen as an "all-or-nothing" transaction.
- **Row-Level Lock (`FOR UPDATE`):** Locks the specific item row in `menu_items` before reducing stock. If two customers try to checkout the exact last unit of an item, the database forms a queue. The second customer will re-read the updated stock (which is now `0`) and their transaction safely rolls back, preventing negative stock.

## 2. Order Cancellation vs. Status Updates (Status Conflict)
**File:** `routes/customer.js` (`PUT /orders/:id/cancel`)
**File:** `routes/restaurant.js` (`PUT /orders/:orderId/status`)
- **Atomicity:** Status changes are safely transacted.
- **Row-Level Lock (`FOR UPDATE`):** If a customer hits "Cancel Order" at the exact millisecond the restaurant owner hits "Start Preparing", both connections attempt to lock the same row in `orders`. Whichever arrives second is blocked. The database checks the status *after* obtaining the lock, effectively preventing overrides.

## 3. Secure Payment Processing (Double-Charge Prevention)
**File:** `routes/customer.js` (`POST /payments`)
- **Atomicity:** Pairs the insertion of the `payment` record and the update of the order's status to `CONFIRMED` into a single, unbreakable block.
- **Row-Level Lock (`FOR UPDATE`):** Prevents the classic "Double Charge" e-commerce bug. If a customer spam clicks the "Pay Now" button, the locked order ensures the second request waits. By the time the second request fires, it detects an already inserted `payment_id` and aborts.

## 4. Delivery Partner Assignment (Double-Booking)
**File:** `routes/delivery.js` (`POST /accept/:orderId`)
- **Atomicity:** Assigning the order to a delivery partner and marking that partner as "unavailable" (`is_available = 0`) are strictly tied together.
- **Row-Level Lock (`FOR UPDATE`):** If multiple requests attempt to assign the same delivery partner simultaneously, the subsystem locks the `delivery_partner` row so they cannot be double booked.
- **Serialization:** We specifically introduced `SET TRANSACTION ISOLATION LEVEL SERIALIZABLE;` for this transaction. This explicitly tells MySQL to apply the highest potential isolation, fully eliminating Phantom Reads and simulating a perfectly sequential queue.
