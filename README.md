# VoltGrid

VoltGrid is an undergraduate database systems project for a simulated electric vehicle charging network. It models the operational path from vehicle ownership and reservations through charging, metering, billing, payments and maintenance. It also measures how equivalent MySQL queries perform at three physical data sizes.

SOYKOT AFRAJUR RAHMAN (`afrajur174`) and FETH AYOUB (`A8youn`) each have 50% agreed academic credit. [Contributors](CONTRIBUTORS.md)

VoltGrid uses one private repository owned by `afrajur174`. After accepting the owner’s invitation, either member can work on a branch and open a pull request into `main`. Each member uses their own GitHub account and records the work they performed. [Repository](https://github.com/afrajur174/Smart-EV-Charging-Database) [Collaboration and publication report](GITHUB_COMPLETION_REPORT.md)

**Academic title**  
Design, Implementation and Performance Optimization of a Smart EV Charging Network Management Database Based on MySQL.

## Architecture and implementation

The schema separates infrastructure, ownership history, charging and metering evidence, finance, service and audit records. InnoDB foreign keys and enforced CHECK constraints protect declarative rules. Procedures coordinate state changes with transactions, row locks and request receipts. Triggers protect selected history, and restricted roles demonstrate scoped gateway and view access. [Logical design](03_Database_Design/LOGICAL_DATABASE_SCHEMA.md) [Transaction design](03_Database_Design/TRANSACTION_DESIGN.md) [Security architecture](04_SQL/07_Security/SECURITY_ARCHITECTURE.md)

| Component | Reference deployment |
| --- | --- |
| Database | MySQL Community Server 8.0.46 with InnoDB |
| Tables and columns | 32 and 199 |
| Foreign keys and enforced CHECKs | 43 and 176 |
| Procedures, triggers and views | 41, 10 and 2 |
| Indexes | 77 integrity indexes and one optional metering index |
| Synthetic rows and charging sessions | 3,145,336 and 100,000 |
| Meter readings | 384,515 |
| Validated analytical queries | 40 |

The project uses Python for generation, validation and experiments and the native MySQL CLI for SQL. Windows PowerShell was used on the measured host. The SQL is organized into nine table dependency layers and separate routine, trigger, security and query files. [SQL workflow](04_SQL/README.md) [Final implementation manifest](04_SQL/12_Export/FINAL_IMPLEMENTATION_MANIFEST.json)

## Setup and data

Use a separately authorized empty MySQL target, a schema-scoped developer and native MySQL authentication. The 100k archive passed an empty-schema rehearsal on MySQL 8.0.46. It restored 3,145,336 rows, 41 procedures, ten triggers, two views and 78 indexes. All 80 integrity checks and five regional reconciliation rows matched. [Restore guide](docs/RESTORE.md)

Use the project’s Python 3.15 workflow from the repository root to reproduce the synthetic tiers.

```powershell
python -B 05_Data/build_dataset.py 10k
python -B 05_Data/build_dataset.py 50k
python -B 05_Data/build_dataset.py 100k
```

The versioned seed, generator and manifests describe the dependency order and expected counts. Load and validate only on a reviewed empty destination. [Dataset workflow](05_Data/README.md) [Data validation](05_Data/DATASET_VALIDATION_REPORT.md)

## SQL and performance research

The 40 analytical queries demonstrate joins, CTEs, exact-decimal reconciliation and window functions. The study compares 10k, 50k and 100k physical tiers under fixed query parameters, with separate baseline and paired runs. It records raw timings, medians, interquartile ranges, descriptive p95 and native execution plans. Paired comparisons verify equivalent results. [SQL demonstrations](04_SQL/09_Queries/ANALYTICAL_QUERY_CATALOG.md) [Research method and results](07_Performance_Results/PHASE_7_TO_9_REPORT.md)

- The retained initiation index reduced the daily metering query median from 39.185 to 2.973 ms at 100k. Its estimated allocation increased by 2.52 MiB, and the temporary batch INSERT median increased by 12.76%.
- The fault and maintenance rewrite improved the query at all three scales. At 100k the paired median fell from 11.818 to 6.821 ms.
- At 100k the issued-revenue and payment-reconciliation covering indexes increased the respective paired medians by 136.10% and 184.78%. The final configuration omits those candidates.

Use the recorded workloads, timing summaries and native plans to reproduce or interpret comparisons. [Benchmark plan](07_Performance_Results/BENCHMARK_PLAN.md) [Optimization report](07_Performance_Results/PHASE_9_OPTIMIZATION_REPORT.md) [Reproducibility guide](docs/REPRODUCIBILITY.md)

## Limitations and project status

The study represents one computer, one MySQL patch version, one benchmark client and synthetic data. The INSERT probe measures temporary batches. Restricted analyst reporting remains deferred after 45 of 46 restricted runtime assertions passed. The restore rehearsal used an isolated schema on the same server. [Security results](04_SQL/10_Testing/PHASE_5_5_COMPLETION_REPORT.md) [Project status](01_Project_Planning/PROJECT_STATUS.md)

| Directory | Purpose |
| --- | --- |
| `01_Project_Planning/` | Scope, roadmap, status, environment and decisions |
| `03_Database_Design/` | Conceptual and logical models, normalization and implementation plan |
| `04_SQL/` | Schema, guarded procedures, security, triggers, validation and analytical queries |
| `05_Data/` | Deterministic Python generator and dataset validation |
| `07_Performance_Results/` | Benchmark methodology, measurements and analysis |
| `docs/` | Restoration, reproducibility and technical figures |

Start with the [project specification](01_Project_Planning/PROJECT_SPECIFICATION.md), [roadmap](01_Project_Planning/DEVELOPMENT_ROADMAP.md), and [status](01_Project_Planning/PROJECT_STATUS.md).
