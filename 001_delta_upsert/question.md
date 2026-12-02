# Project 001: Make a Delta upsert safe to replay

**Time:** 10-15 minutes to implement, plus about 5 minutes for review.

**Goal:** Apply an incremental batch to a Delta table, then prove that replaying the batch leaves the table's contents unchanged.

This is a small foundation for the CDC and pipeline-testing objectives in Section 1 of the [exam topics](../resources/dbr_topics.md). Later projects will introduce out-of-order events, duplicate source keys, and managed CDC pipelines.

## Scenario

An order-processing job has received a small batch containing an updated order and a new order. The job may be retried, so processing the same batch twice must produce the same final data as processing it once.

## Setup and data

Use the Databricks SQL editor or a notebook attached to suitable compute. Work in an existing catalog and schema where you can create a practice table. Name the table `prof_001_orders`, using its fully qualified name in your work. If that name already exists, choose a fresh practice-table name.

Use this explicit schema:

| Column | Type |
| --- | --- |
| order_id | INT |
| status | STRING |
| amount | DECIMAL(10,2) |

Initial target data:

| order_id | status | amount |
| --- | --- | --- |
| 1001 | paid | 100.00 |
| 1002 | pending | 50.00 |
| 1003 | paid | 75.00 |

Incoming batch:

| order_id | status | amount |
| --- | --- | --- |
| 1002 | paid | 50.00 |
| 1004 | pending | 25.00 |

Represent the incoming batch as a temporary view or DataFrame; entering these rows directly is sufficient. No file upload is needed.

## Your task

1. Create a Delta target table with the explicit schema and seed it with the initial data. Keep this setup separate from the batch-processing step.
2. Implement an upsert using SQL `MERGE INTO` or the PySpark Delta merge API. Match on `order_id`, update existing orders, and insert new orders. Orders absent from this batch must remain in the target.
3. Run the upsert once and verify the result.
4. Run only the upsert again with the exact same incoming batch. Do not reset or reseed the target between runs.
5. Add executable checks that verify the expected rows after the first run and that the full row contents are unchanged after the replay. A row-count check alone is insufficient. Use SQL checks or PySpark assertions, whichever fits your implementation.

## Success criteria

- The target remains a Delta table with the specified schema.
- After either upsert run, it contains exactly these four rows:

| order_id | status | amount |
| --- | --- | --- |
| 1001 | paid | 100.00 |
| 1002 | paid | 50.00 |
| 1003 | paid | 75.00 |
| 1004 | pending | 25.00 |

- Every `order_id` appears exactly once.
- Orders 1001 and 1003 survive even though they are absent from the incoming batch.
- Your checks pass after both runs. Replay correctness here concerns table contents; a second run does not have to avoid creating a Delta commit.

## What to leave for review

Save your implementation and checks in this folder as `solution.sql` or `solution.py`, or export your notebook into this folder. Include the fully qualified practice-table name and the check results in a short `notes.md` so I can review your work.

When you are finished, ask me to review it and ask sample questions. I will ask the questions one at a time.

## Reference if you need it

[Databricks: Upsert into a Delta Lake table using merge](https://docs.databricks.com/aws/en/delta/merge)

Use the matching cloud tab in the documentation if your workspace is on Azure or Google Cloud. Ask for a hint if you get stuck.
