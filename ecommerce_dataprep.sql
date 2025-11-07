-- Data Clean up/ Preparation

-- orders table: separate the date and time into different columns (will be used for analysis to compare delivered date and estimated delivery date)
SELECT *
FROM orders;

UPDATE orders
SET order_delivered_timestamp = NULL
WHERE order_delivered_timestamp = "";

ALTER TABLE orders
ADD temp_datetime DATETIME;

UPDATE orders
SET temp_datetime= STR_TO_DATE(order_delivered_timestamp, '%Y-%m-%d %H:%i:%s');

ALTER TABLE orders
ADD order_delivered_date DATE;

ALTER TABLE orders
ADD order_delivered_time TIME;

UPDATE orders
SET order_delivered_date = CAST(temp_datetime AS DATE);

UPDATE orders
SET order_delivered_time = CAST(temp_datetime AS TIME);

ALTER TABLE orders
DROP COLUMN temp_datetime;

UPDATE orders
SET order_purchase_timestamp = NULL
WHERE order_delivered_timestamp = "";

ALTER TABLE orders
ADD temp_datetime DATETIME;

UPDATE orders
SET temp_datetime= STR_TO_DATE(order_purchase_timestamp, '%Y-%m-%d %H:%i:%s');

ALTER TABLE orders
ADD order_purchase_date DATE;

ALTER TABLE orders
ADD order_purchase_time TIME;

UPDATE orders
SET order_purchase_date = CAST(temp_datetime AS DATE);

UPDATE orders
SET order_purchase_time = CAST(temp_datetime AS TIME);

ALTER TABLE orders
DROP COLUMN temp_datetime;