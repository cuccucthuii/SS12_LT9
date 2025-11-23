CREATE TABLE customers
(
    customer_id SERIAL PRIMARY KEY,
    name        VARCHAR(50) NOT NULL,
    email       VARCHAR(50)
);

CREATE TABLE products
(
    product_id SERIAL PRIMARY KEY,
    name       VARCHAR(50)    NOT NULL,
    price      NUMERIC(10, 2) NOT NULL,
    stock      INT            NOT NULL
);

CREATE TABLE orders
(
    order_id     SERIAL PRIMARY KEY,
    customer_id  INT REFERENCES customers (customer_id),
    product_id   INT REFERENCES products (product_id),
    quantity     INT NOT NULL,
    total_amount NUMERIC(12, 2),
    order_date   TIMESTAMP DEFAULT NOW()
);

INSERT INTO customers (name, email)
VALUES ('Nguyen Van A', 'vana@example.com'), -- ID 1
       ('Tran Thi B', 'thib@example.com'),   -- ID 2
       ('Le Minh C', 'minhc@example.com'),   -- ID 3
       ('Pham Thi D', 'phamd@example.com'),  -- ID 4
       ('Hoang Van E', 'vane@example.com');

INSERT INTO products (name, price, stock)
VALUES ('Áo phông nam', 200.00, 50),  -- ID 1, Price 200.00
       ('Quần jean nữ', 550.00, 30),  -- ID 2, Price 550.00
       ('Giày thể thao', 800.00, 25), -- ID 3, Price 800.00
       ('Túi xách da', 1200.00, 15),  -- ID 4, Price 1200.00
       ('Đồng hồ đeo tay', 950.00, 40);

INSERT INTO orders (customer_id, product_id, quantity, total_amount)
VALUES (1, 1, 2, 400.00),  -- ID 1 mua P1 (2*200)
       (2, 2, 1, 550.00),  -- ID 2 mua P2 (1*550)
       (3, 3, 1, 800.00),  -- ID 3 mua P3 (1*800)
       (4, 4, 3, 3600.00), -- ID 4 mua P4 (3*1200)
       (5, 5, 1, 950.00); -- ID 5 mua P5 (1*950)


SELECT COUNT(*) FROM orders WHERE quantity > 1;

-- READ COMMITTED (Phantom Read XẢY RA)
-- A1
BEGIN;

-- A2: Lần đọc 1
SELECT COUNT(*) FROM orders WHERE quantity > 1;

-- A3: TẠM DỪNG VÀ CHẠY TOÀN BỘ CODE PHIÊN B

-- A6: Lần đọc 2
SELECT COUNT(*) FROM orders WHERE quantity > 1;

-- A7
COMMIT;

-- B3
BEGIN;

-- B4
INSERT INTO orders (customer_id, product_id, quantity, total_amount)
VALUES (1, 5, 5, 4750.00);
-- Thêm một đơn hàng thỏa mãn điều kiện quantity > 1

-- B5
COMMIT;

-- REPEATABLE READ (Phantom Read ĐƯỢC TRÁNH)
-- A1: Thiết lập mức độ cô lập
SET TRANSACTION ISOLATION LEVEL REPEATABLE READ;
BEGIN;

-- A2: Lần đọc 1
SELECT COUNT(*) FROM orders WHERE quantity > 1;

-- A3: TẠM DỪNG VÀ CHẠY TOÀN BỘ CODE PHIÊN B

-- A6: Lần đọc 2
SELECT COUNT(*) FROM orders WHERE quantity > 1;
-- Kết quả sẽ giống A2, Phantom Read được tránh

-- A7
COMMIT;

-- B3
BEGIN;

-- B4
INSERT INTO orders (customer_id, product_id, quantity, total_amount)
VALUES (1, 1, 6, 1200.00);
-- Thêm một đơn hàng thỏa mãn điều kiện quantity > 1

-- B5
COMMIT;