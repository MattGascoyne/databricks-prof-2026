-- Databricks notebook source
-- MAGIC %python
-- MAGIC spark.sql("SELECT 1")

-- COMMAND ----------

CREATE CATALOG 2026_prof;
CREATE SCHEMA 2026_prof.orders;


-- COMMAND ----------

drop table  2026_prof.orders.prof_001_orders

-- COMMAND ----------

CREATE TABLE 2026_prof.orders.prof_001_orders
(order_id INT, status STRING, amount DECIMAL(10,2)    )


-- COMMAND ----------

INSERT INTO 2026_prof.orders.prof_001_orders 
SELECT 1001, 'paid', 100.00
UNION ALL
SELECT 1002, 'pending', 50.00
UNION ALL
SELECT 1003, 'paid', 75.00

-- COMMAND ----------

select * from 2026_prof.orders.prof_001_orders

-- COMMAND ----------

MERGE INTO  2026_prof.orders.prof_001_orders targ
USING 
(SELECT 1002 as order_id, 'paid' as status, 50.00 as amount
UNION ALL
SELECT 1004, 'pending', 25.00) src
ON targ.order_id = src.order_id
WHEN MATCHED THEN UPDATE SET targ.status = src.status,  targ.amount = src.amount
WHEN NOT MATCHED THEN INSERT *


-- COMMAND ----------

SELECT assert_true((SELECT COUNT(*) FROM 2026_prof.orders.prof_001_orders) = 4, 'Fail')

-- COMMAND ----------

SELECT assert_true(
  COUNT(*) = 1
  AND MAX(status) = 'paid'
  AND MAX(amount) = 100.00,
  'Order 1001 is missing, duplicated, or incorrect'
)
FROM 2026_prof.orders.prof_001_orders
WHERE order_id = 1001;

-- COMMAND ----------

SELECT assert_true(
  COUNT(*) = 1
  AND MAX(status) = 'pending'
  AND MAX(amount) = 25.00,
  'Order 1004 is missing, duplicated, or incorrect'
)
FROM 2026_prof.orders.prof_001_orders
WHERE order_id = 1004;

-- COMMAND ----------

SELECT assert_true(
  COUNT(*) = 1
  AND MAX(status) = 'paid'
  AND MAX(amount) = 100.00,
  'Order 1002 is missing, duplicated, or incorrect'
)
FROM 2026_prof.orders.prof_001_orders
WHERE order_id = 1001;

-- COMMAND ----------

SELECT assert_true(
  COUNT(*) = 1
  AND MAX(status) = 'paid'
  AND MAX(amount) = 50.00,
  'Order 1004 is missing, duplicated, or incorrect'
)
FROM 2026_prof.orders.prof_001_orders
WHERE order_id = 1003;