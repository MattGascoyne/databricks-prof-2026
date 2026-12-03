# Databricks notebook source
spark.sql("select 1")

# COMMAND ----------

# MAGIC %sql
# MAGIC CREATE CATALOG 2026_prof;
# MAGIC CREATE SCHEMA 2026_prof.orders;
# MAGIC

# COMMAND ----------

# MAGIC %sql
# MAGIC CREATE OR REFRESH STREAMING TABLE orders_validated (
# MAGIC   CONSTRAINT complete_order_id
# MAGIC     EXPECT (order_id IS NOT NULL) ON VIOLATION FAIL UPDATE,
# MAGIC   CONSTRAINT valid_amount
# MAGIC     EXPECT (amount >= 0) ON VIOLATION DROP ROW,
# MAGIC   CONSTRAINT valid_status
# MAGIC     EXPECT (status IN ('NEW', 'PAID', 'CANCELLED')),
# MAGIC   CONSTRAINT consistent_dates
# MAGIC     EXPECT (order_date <= ship_date OR ship_date IS NULL)
# MAGIC )
# MAGIC AS SELECT * FROM STREAM(orders_raw);

# COMMAND ----------

# MAGIC %sql
# MAGIC drop table  2026_prof.orders.prof_001_orders

# COMMAND ----------

# MAGIC %sql
# MAGIC
# MAGIC CREATE TABLE 2026_prof.orders.prof_001_orders
# MAGIC (order_id INT, status STRING, amount DECIMAL(10,2)    )
# MAGIC

# COMMAND ----------

# MAGIC %sql
# MAGIC INSERT INTO 2026_prof.orders.prof_001_orders 
# MAGIC SELECT 1001, 'paid', 100.00
# MAGIC UNION ALL
# MAGIC SELECT 1002, 'pending', 50.00
# MAGIC UNION ALL
# MAGIC SELECT 1003, 'paid', 75.00

# COMMAND ----------

# MAGIC %sql
# MAGIC select * from 2026_prof.orders.prof_001_orders

# COMMAND ----------

# MAGIC %sql
# MAGIC MERGE INTO  2026_prof.orders.prof_001_orders targ
# MAGIC USING 
# MAGIC (SELECT 1002 as order_id, 'paid' as status, 50.00 as amount
# MAGIC UNION ALL
# MAGIC SELECT 1004, 'pending', 25.00) src
# MAGIC ON targ.order_id = src.order_id
# MAGIC WHEN MATCHED THEN UPDATE SET targ.status = src.status,  targ.amount = src.amount
# MAGIC WHEN NOT MATCHED THEN INSERT *
# MAGIC