

CREATE DATABASE IF NOT EXISTS quickbyte;
USE quickbyte;


CREATE TABLE IF NOT EXISTS Auth (
    auth_id       VARCHAR(15)  PRIMARY KEY,   -- mobile number
    password_hash VARCHAR(255) NOT NULL,
    role          ENUM('CUSTOMER','RESTAURANT_OWNER','DELIVERY_PARTNER','ADMIN') NOT NULL,
    is_active     BOOLEAN      NOT NULL DEFAULT TRUE,
    created_at    TIMESTAMP    NOT NULL DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE IF NOT EXISTS Admin (
    admin_id   INT          PRIMARY KEY AUTO_INCREMENT,
    auth_id    VARCHAR(15)  NOT NULL UNIQUE,
    full_name  VARCHAR(100) NOT NULL,
    email      VARCHAR(150),
    phone      VARCHAR(15),
    created_at TIMESTAMP    NOT NULL DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (auth_id) REFERENCES Auth(auth_id) ON DELETE CASCADE
);

CREATE TABLE IF NOT EXISTS Customer (
    customer_id INT          PRIMARY KEY AUTO_INCREMENT,
    auth_id     VARCHAR(15)  NOT NULL UNIQUE,
    full_name   VARCHAR(100) NOT NULL,
    email       VARCHAR(150),
    phone       VARCHAR(15),
    created_at  TIMESTAMP    NOT NULL DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (auth_id) REFERENCES Auth(auth_id) ON DELETE CASCADE
);


CREATE TABLE IF NOT EXISTS Restaurant_Owner (
    owner_id   INT          PRIMARY KEY AUTO_INCREMENT,
    auth_id    VARCHAR(15)  NOT NULL UNIQUE,
    full_name  VARCHAR(100) NOT NULL,
    email      VARCHAR(150),
    phone      VARCHAR(15),
    created_at TIMESTAMP    NOT NULL DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (auth_id) REFERENCES Auth(auth_id) ON DELETE CASCADE
);

CREATE TABLE IF NOT EXISTS Delivery_Partner (
    dp_id          INT          PRIMARY KEY AUTO_INCREMENT,
    auth_id        VARCHAR(15)  NOT NULL UNIQUE,
    full_name      VARCHAR(100) NOT NULL,
    email          VARCHAR(150),
    phone          VARCHAR(15),
    vehicle_type   VARCHAR(50)  DEFAULT 'Bike',
    is_available   BOOLEAN      NOT NULL DEFAULT TRUE,
    avg_rating     DECIMAL(3,2) DEFAULT 0.00,
    total_deliveries INT        DEFAULT 0,
    created_at     TIMESTAMP    NOT NULL DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (auth_id) REFERENCES Auth(auth_id) ON DELETE CASCADE
);


CREATE TABLE IF NOT EXISTS Restaurants (
    restaurant_id        INT          PRIMARY KEY AUTO_INCREMENT,
    owner_id             INT          NOT NULL,
    name                 VARCHAR(150) NOT NULL,
    cuisine_type         VARCHAR(100),
    address              TEXT,
    city                 VARCHAR(100),
    phone                VARCHAR(15),
    minimum_order_amount DECIMAL(10,2) DEFAULT 0.00,
    avg_rating           DECIMAL(3,2)  DEFAULT 0.00,
    total_reviews        INT           DEFAULT 0,
    is_approved          BOOLEAN       NOT NULL DEFAULT TRUE,
    created_at           TIMESTAMP     NOT NULL DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (owner_id) REFERENCES Restaurant_Owner(owner_id) ON DELETE CASCADE
);


CREATE TABLE IF NOT EXISTS Menu_Items (
    item_id          INT           PRIMARY KEY AUTO_INCREMENT,
    restaurant_id    INT           NOT NULL,
    name             VARCHAR(150)  NOT NULL,
    price            DECIMAL(10,2) NOT NULL,
    is_vegetarian    BOOLEAN       NOT NULL DEFAULT TRUE,
    preparation_time INT           DEFAULT 20,   -- minutes
    description      TEXT,
    quantity         INT           DEFAULT 100,
    is_available     BOOLEAN       NOT NULL DEFAULT TRUE,
    created_at       TIMESTAMP     NOT NULL DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (restaurant_id) REFERENCES Restaurants(restaurant_id) ON DELETE CASCADE
);


CREATE TABLE IF NOT EXISTS Orders (
    order_id         INT           PRIMARY KEY AUTO_INCREMENT,
    customer_id      INT           NOT NULL,
    restaurant_id    INT           NOT NULL,
    status           ENUM('PLACED','CONFIRMED','PREPARING','READY_FOR_PICKUP',
                          'OUT_FOR_DELIVERY','DELIVERED','CANCELLED')
                     NOT NULL DEFAULT 'PLACED',
    delivery_charges DECIMAL(10,2) DEFAULT 0.00,
    total_amount     DECIMAL(10,2) NOT NULL,
    customer_address TEXT,
    expected_time    INT,                         -- minutes
    created_at       TIMESTAMP     NOT NULL DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (customer_id)   REFERENCES Customer(customer_id),
    FOREIGN KEY (restaurant_id) REFERENCES Restaurants(restaurant_id)
);


CREATE TABLE IF NOT EXISTS Order_Items (
    order_item_id       INT  PRIMARY KEY AUTO_INCREMENT,
    order_id            INT  NOT NULL,
    item_id             INT  NOT NULL,
    quantity            INT  NOT NULL DEFAULT 1,
    special_instruction TEXT,
    FOREIGN KEY (order_id) REFERENCES Orders(order_id) ON DELETE CASCADE,
    FOREIGN KEY (item_id)  REFERENCES Menu_Items(item_id)
);


CREATE TABLE IF NOT EXISTS Payment (
    payment_id     INT           PRIMARY KEY AUTO_INCREMENT,
    order_id       INT           NOT NULL,
    customer_id    INT           NOT NULL,
    amount         DECIMAL(10,2) NOT NULL,
    payment_method ENUM('UPI','CARD','WALLET','COD','NET_BANKING') DEFAULT 'COD',
    status         ENUM('PENDING','COMPLETED','FAILED','REFUNDED')  DEFAULT 'PENDING',
    created_at     TIMESTAMP     NOT NULL DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (order_id)    REFERENCES Orders(order_id),
    FOREIGN KEY (customer_id) REFERENCES Customer(customer_id)
);


CREATE TABLE IF NOT EXISTS Deliveries (
    delivery_id INT PRIMARY KEY AUTO_INCREMENT,
    order_id    INT NOT NULL,
    dp_id       INT NOT NULL,
    status      ENUM('ASSIGNED','PICKED_UP','DELIVERED') NOT NULL DEFAULT 'ASSIGNED',
    created_at  TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (order_id) REFERENCES Orders(order_id),
    FOREIGN KEY (dp_id)    REFERENCES Delivery_Partner(dp_id)
);


CREATE TABLE IF NOT EXISTS Rating (
    rating_id        INT PRIMARY KEY AUTO_INCREMENT,
    order_id         INT NOT NULL UNIQUE,
    restaurant_rating TINYINT DEFAULT 5,          -- 1 to 5
    delivery_rating   TINYINT DEFAULT 5,          -- 1 to 5
    restaurant_review TEXT,
    delivery_review   TEXT,
    created_at        TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (order_id) REFERENCES Orders(order_id)
);


CREATE TABLE IF NOT EXISTS Commission (
    commission_id         INT           PRIMARY KEY AUTO_INCREMENT,
    order_id              INT           NOT NULL,
    dp_id                 INT,
    restaurant_id         INT,
    delivery_commission   DECIMAL(10,2) DEFAULT 0.00,
    restaurant_commission DECIMAL(10,2) DEFAULT 0.00,
    platform_profit       DECIMAL(10,2) DEFAULT 0.00,
    created_at            TIMESTAMP     NOT NULL DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (order_id)       REFERENCES Orders(order_id),
    FOREIGN KEY (dp_id)          REFERENCES Delivery_Partner(dp_id),
    FOREIGN KEY (restaurant_id)  REFERENCES Restaurants(restaurant_id)
);


CREATE TABLE IF NOT EXISTS Notification (
    notification_id INT PRIMARY KEY AUTO_INCREMENT,
    receiver_role   ENUM('CUSTOMER','RESTAURANT_OWNER','DELIVERY_PARTNER','ADMIN') NOT NULL,
    receiver_id     INT,
    message         TEXT NOT NULL,
    is_read         BOOLEAN   NOT NULL DEFAULT FALSE,
    created_at      TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
);




-- Mobile: 9999999999, Password: Admin@123
INSERT IGNORE INTO Auth (auth_id, password_hash, role) VALUES
('9999999999', '$2a$10$N9qo8uLOickgx2ZMRZoMyeIjZAgcfl7p92ldGxad68LJZdL17lh/K', 'ADMIN');
-- Password hash above = bcrypt of 'Admin@123'

INSERT IGNORE INTO Admin (auth_id, full_name, email) VALUES
('9999999999', 'Super Admin', 'admin@quickbyte.com');


SELECT 'Schema created successfully!' AS status;
SHOW TABLES;


-- 1. CUSTOMER TABLE

CREATE INDEX idx_customer_phone
ON Customer(phone);

CREATE INDEX idx_customer_email
ON Customer(email);


-- 2. RESTAURANTS TABLE

CREATE INDEX idx_restaurants_city
ON Restaurants(city);

CREATE INDEX idx_restaurants_cuisine
ON Restaurants(cuisine_type);


-- 3. MENU_ITEMS TABLE

CREATE INDEX idx_menu_restaurant
ON Menu_Items(restaurant_id);

CREATE INDEX idx_menu_available
ON Menu_Items(is_available);


-- 4. ORDERS TABLE

CREATE INDEX idx_orders_customer
ON Orders(customer_id);

CREATE INDEX idx_orders_status
ON Orders(status);

CREATE INDEX idx_orders_restaurant
ON Orders(restaurant_id);


-- 5. PAYMENT TABLE

CREATE INDEX idx_payment_order
ON Payment(order_id);

CREATE INDEX idx_payment_status
ON Payment(status);


-- 6. DELIVERIES TABLE

CREATE INDEX idx_deliveries_partner
ON Deliveries(dp_id);

CREATE INDEX idx_deliveries_status
ON Deliveries(status);

CREATE INDEX idx_deliveries_order
ON Deliveries(order_id);




SHOW INDEX FROM Customer;
SHOW INDEX FROM Restaurants;
SHOW INDEX FROM Menu_Items;
SHOW INDEX FROM Orders;
SHOW INDEX FROM Payment;
SHOW INDEX FROM Deliveries;
