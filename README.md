# VoltGrid · EV charging network database

VoltGrid is a MySQL database for a simulated EV charging network. Can we trace a bill back to the meter readings and the price in effect when charging started? Our [Workbench demo](04_SQL/11_Performance/demo.sql) does this for five charging sessions.

We developed the idea and the database together. [FETH AYOUB and SOYKOT AFRAJUR RAHMAN](CONTRIBUTORS.md) share academic credit equally.

[Import the database](04_SQL/12_Export/README.md) · [Explore the schema](03_Database_Design/LOGICAL_DATABASE_SCHEMA.md) · [View the ER diagram](docs/figures/fig_conceptual_er.png) · [Check the results](VERIFICATION.md)

## From a booking to a bill

![One session can have one charge, multiple payment attempts and refunds.](docs/figures/fig_billing_keys.png)

1. A driver books a compatible port or starts a session directly. The session records the vehicle ownership and tariff version that apply at that time.
2. The meter sends readings. An assessment links the readings used to calculate the delivered energy.
3. The system can issue one charge per session. Payment attempts and refunds have their own records, so a retry preserves the earlier attempt.

The reference data covers five regions, 300 stations and 1,000 ports. Of 100,000 session attempts, 98,028 started charging and 95,106 received a charge. [Explore all 40 queries](04_SQL/09_Queries/ANALYTICAL_QUERY_CATALOG.md)

## Run the project

For a demonstration, [import the single SQL file](04_SQL/12_Export/README.md) on a fresh MySQL 8.0 instance. It includes the data and the final index.

To repeat the full test sequence, start with the [restore guide](docs/RESTORE.md) on a separate MySQL instance. Run the [schema tests](04_SQL/10_Testing/Phase_5_3/run_tests.py) on empty tables before you install routines or load data. The [SQL guide](04_SQL/README.md) explains the order.

**Try it in Workbench.** Open [demo.sql](04_SQL/11_Performance/demo.sql) on the loaded database. The second result shows how the first five bills were calculated. Session 1 used 33.379 kWh at 1.25 CNY per kWh, which rounds to 41.72 CNY.

Run the offline checks from the project root.

```sh
python -B 04_SQL/check_evidence.py
python -B 04_SQL/09_Queries/test_analytics.py
python -B 04_SQL/11_Performance/test_performance.py
```

## What we measured

The original experiment compared 10,000, 50,000 and 100,000 sessions. At 100,000, an index on `charging_sessions.initiated_at` cut the daily meter query's median time from 39.185 to 2.973 ms. It added about 2.52 MiB and increased median time for a 5,000-row insert by 12.76%. Other indexes slowed some queries. [Paired measurements](07_Performance_Results/optimization_across_tiers.csv) · [Experiment details](07_Performance_Results/PHASE_9_OPTIMIZATION_REPORT.md)

Does the same index help for a month of data? In our repeat on MySQL 8.0.44, the drop in median server time went from 91.37% for one day to 21.92% for 30 days. In one 50k trial MySQL ignored the index entirely. [See the date ranges, plans and timings](04_SQL/11_Performance/README.md)

## Can two drivers book the same port?

We sent two requests at the same time for the same port and half hour. A locking read in the receipt table sometimes caused a deadlock. After we matched the lookup to the primary key, all 20 races produced one booking and one `BOOKING_CONFLICT`. Both drivers could book when one slot ended exactly as the next began.

The [runtime test](04_SQL/10_Testing/run_runtime.py) starts a temporary MySQL server. It checks eight logins, including two customers who cannot read or cancel each other's bookings. [Results and instructions](VERIFICATION.md#two-customers-one-port)

[Schema and keys](03_Database_Design/LOGICAL_DATABASE_SCHEMA.md) · [Transactions](03_Database_Design/TRANSACTION_DESIGN.md) · [Synthetic data](05_Data/README.md) · [Project history](GITHUB_COMPLETION_REPORT.md)
