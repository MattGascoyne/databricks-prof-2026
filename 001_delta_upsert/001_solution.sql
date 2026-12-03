-- Databricks notebook source
-- MAGIC %python
-- MAGIC spark.sql("SELECT 1")

-- COMMAND ----------

CREATE CATALOG 2026_prof;
CREATE SCHEMA 2026_prof.orders;


-- COMMAND ----------

CREATE OR REFRESH STREAMING TABLE orders_validated (
  CONSTRAINT complete_order_id
    EXPECT (order_id IS NOT NULL) ON VIOLATION FAIL UPDATE,
  CONSTRAINT valid_amount
    EXPECT (amount >= 0) ON VIOLATION DROP ROW,
  CONSTRAINT valid_status
    EXPECT (status IN ('NEW', 'PAID', 'CANCELLED')),
  CONSTRAINT consistent_dates
    EXPECT (order_date <= ship_date OR ship_date IS NULL)
)
AS SELECT * FROM STREAM(orders_raw);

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
