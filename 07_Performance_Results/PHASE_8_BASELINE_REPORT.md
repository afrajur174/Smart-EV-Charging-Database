# VoltGrid Phase 8 baseline performance

**Complete on 2026-12-10 CST.** The 10k, 50k and 100k physical tiers each completed ten fixed workloads and 300 measured iterations after 30 warm-ups. Both smaller archives passed all 80 checks at restore and matched the native 32-table definitions and 77 index definitions. Across all three tiers, the runs preserved exact row counts and all results matched their validated workload cohorts. [10k restore and definitions](tier_restores/10k-verified.json) [50k restore and definitions](tier_restores/50k-verified.json) [Combined latency statistics](baseline_across_tiers.csv)

## Physical scalability results

| Workload | 10k median ms | 50k median ms | 100k median ms |
| --- | ---: | ---: | ---: |
| W01 Port timeline | 0.316 | 0.391 | 0.554 |
| W02 Regional quarter charging counts | 15.981 | 75.822 | 211.801 |
| W03 Station booking outcomes | 0.411 | 0.486 | 0.556 |
| W04 Regional July energy | 24.272 | 97.479 | 261.161 |
| W05 Daily meter evidence | 4.429 | 144.647 | 42.901 |
| W06 Regional issued charges | 22.327 | 98.996 | 212.760 |
| W07 Payment and refund reconciliation | 19.289 | 93.019 | 185.982 |
| W08 Uncaptured charges | 11.586 | 64.068 | 369.718 |
| W09 Customer history | 0.405 | 0.443 | 0.548 |
| W10 Fault and maintenance | 10.532 | 11.157 | 15.350 |

W01, W03 and W09 stayed below 0.6 ms median server latency across all scales. Between 10k and 100k, W02 increased about 13.25x, W06 increased 9.53x, and W08 increased 31.91x. W08 materialized the paid set at each tier. At 100k it deduplicated 89,669 successful charge references and probed the materialized set for 95,106 charges. The experiment measured neither cache miss rates nor a theoretical scaling exponent. [Scalability figure](charts/scalability.png) [10k W08 plan](baseline/10k/plans/W08.analyze.txt) [100k W08 plan](baseline/100k/plans/W08.analyze.txt)

W05 was nonmonotonic. In the standalone 50k baseline, MySQL scanned 192,006 meter readings and probed the sessions primary key for each. The 10k and 100k plans scanned sessions first and probed meter readings only for in-range sessions. The 50k paired optimization later used a session-first control plan. Its index effect is calculated against that paired control, which avoids combining separate runs and different plans into a single speedup. [50k standalone plan](baseline/50k/plans/W05.analyze.txt) [50k paired control](optimization/50k/I01/plans/W05.control.analyze.txt) [100k standalone plan](baseline/100k/plans/W05.analyze.txt)

Raw measurements and five-number summaries are available for every tier. The three sets contain 60 separate native plan outputs. [10k raw timing](baseline/10k/raw_timings.csv) [50k raw timing](baseline/50k/raw_timings.csv) [100k raw timing](baseline/100k/raw_timings.csv) [Combined medians, IQR and p95](baseline_across_tiers.csv)

## 100k results

Times below are milliseconds. IQR is Q3 minus Q1. The runner linearly interpolates quantiles at `(n - 1) * p`. It reports p95 descriptively because each workload has 30 samples. [Raw timing CSV](baseline/100k/raw_timings.csv) [Full statistics](baseline/100k/summary.csv) [Chart](charts/baseline_100k.png)

| ID | Fixed workload | Server median | Server IQR | Server p95 | Client median | Client IQR | Client p95 | Rows returned |
| --- | --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| [W01](baseline/100k/plans/W01.sql) | Selective port timeline | 0.554 | 0.119 | 1.108 | 0.931 | 0.204 | 1.920 | 41 |
| [W02](baseline/100k/plans/W02.sql) | Regional quarter charging counts | 211.801 | 24.425 | 316.725 | 212.717 | 24.656 | 317.461 | 15 |
| [W03](baseline/100k/plans/W03.sql) | Station booking outcomes | 0.556 | 0.225 | 0.969 | 0.857 | 0.389 | 1.463 | 3 |
| [W04](baseline/100k/plans/W04.sql) | Regional July energy with a local-date expression | 261.161 | 78.984 | 378.225 | 261.898 | 78.725 | 379.229 | 5 |
| [W05](baseline/100k/plans/W05.sql) | Daily cohort metering evidence | 42.901 | 6.466 | 54.650 | 44.241 | 6.397 | 56.043 | 270 |
| [W06](baseline/100k/plans/W06.sql) | Regional issued charges and tariff join | 212.760 | 12.241 | 290.333 | 213.910 | 12.094 | 290.974 | 15 |
| [W07](baseline/100k/plans/W07.sql) | Regional capture and refund reconciliation | 185.982 | 5.441 | 198.695 | 186.934 | 5.560 | 199.310 | 5 |
| [W08](baseline/100k/plans/W08.sql) | Uncaptured charges anti-join | 369.718 | 6.880 | 394.016 | 370.463 | 6.522 | 394.708 | 12 |
| [W09](baseline/100k/plans/W09.sql) | Customer charging history | 0.548 | 0.059 | 1.021 | 0.838 | 0.110 | 1.599 | 1 |
| [W10](baseline/100k/plans/W10.sql) | Fault-to-maintenance cohort | 15.350 | 1.842 | 19.455 | 16.375 | 1.554 | 20.808 | 10 |

The baseline spans equality lookups, selective local date ranges, several multi-table joins, customer history, station reservations, metering, regional revenue, refund reconciliation, and service response. Each workload has a separate EXPLAIN JSON and EXPLAIN ANALYZE TREE. The plan capture ran after ordinary timing. For example, W05 scanned 100,000 charging sessions and sent 277 matched sessions into meter lookups. W08 used a nested-loop anti-join after materializing a distinct set of successful captures. [W05 actual plan](baseline/100k/plans/W05.analyze.txt) [W08 actual plan](baseline/100k/plans/W08.analyze.txt) [MySQL EXPLAIN manual](https://dev.mysql.com/doc/refman/8.0/en/explain.html)

## Experimental controls

- One native CLI connection per tier used a read-only consistent InnoDB snapshot, UTC and a predetermined workload order. Each query ran three untimed warm-ups followed by 30 measured repetitions with identical parameters. Every result hash matched that workload cohort. The timing window includes receiving the full result.
- The client clock measures local submission, transport, result handling and a framing SELECT. Server timing measures the target statement only using MySQL session SHOW PROFILES. Performance Schema statement history returned error 1142 for the developer account. The profiling fallback is documented as deprecated in MySQL 8.0. It remained on for all measured variants, so profiling overhead may affect comparisons. [MySQL SHOW PROFILES](https://dev.mysql.com/doc/refman/8.0/en/show-profiles.html)
- The host reported Windows 11 build 26300, an AMD Ryzen 5 4600H, 12 logical processors and about 15.4 GiB visible RAM. MySQL and the Win64 native client reported 8.0.46. The tiers shared a 128 MiB InnoDB buffer pool and ran sequentially. The 100k measurements came from the earlier authorized session. The 50k and 100k allocated footprints exceed the buffer pool. Repeated runs can still incur I/O, and the active working set depends on the query. Cache conditions were naturally warmed. [10k settings](baseline/10k/environment.json) [50k settings](baseline/50k/environment.json) [100k settings](baseline/100k/environment.json)
- These are steady repeated measurements of this synthetic workload on one workstation and one MySQL service. The run collected no user-level contention measurements or optimizer-independent rows-examined counters. Iterator row counts are available in the diagnostic plans.

## Physical tier inventory

| Tier | Charging sessions | Meter readings | Total rows | Gzip bytes | Approximate InnoDB bytes at baseline |
| --- | ---: | ---: | ---: | ---: | --- |
| [10k](../05_Data/generated/10k/manifest.json) | 10,000 | 38,394 | 359,196 | 9,868,039 | 56,508,416 |
| [50k](../05_Data/generated/50k/manifest.json) | 50,000 | 192,006 | 1,596,597 | 44,318,752 | 164,511,744 |
| [100k](../05_Data/generated/100k/manifest.json) | 100,000 | 384,515 | 3,145,336 | 87,446,128 | 432,373,760 |

The deterministic tiers share the same 300 stations, 1,000 ports, 100 technicians and observation year. Their archived sessions are nested by session ID, and each archive includes its own support data. The smaller schemas were loaded in separate transactions using the approved source DDL. The 10k INSERT stage took 7.692 seconds and the 50k stage took 31.783 seconds. These scoped restores covered table DDL and data. Phase 11 separately verified the full 100k archive with routines and security objects. Result equivalence applies within tier and parameter set. [Tier inventory CSV](tier_inventory.csv) [Across-tier distributions](tier_distributions.json) [10k restore execution](tier_restores/10k.json) [50k restore execution](tier_restores/50k.json) [Restoration discussion](../docs/RESTORE.md)

The benchmark driver protects existing evidence directories and checks archive counts and baseline index availability. The live 100k reference now carries the final optional index. Use an authorized equivalent target at B0 to reproduce the original 100k baseline. [Workload configuration](../04_SQL/11_Performance/benchmark_config.json) [Reproduction instructions](../04_SQL/11_Performance/README.md)
