# VoltGrid Phase 9 optimization evidence

**Complete on 2026-12-10 CST.** Seven index candidates, three rewrites and a combined variant produced 12 paired comparisons at each of the three physical tiers. All 2,160 measured read executions matched their corresponding Phase 8 result sets. The live reference now carries one visible metering index and all 77 integrity indexes. The June maintenance rewrite is available as an equivalent query. [Three-tier baseline](PHASE_8_BASELINE_REPORT.md) [Cross-tier comparisons](optimization_across_tiers.csv) [Final deployment evidence](final_optimization/deployment.json)

## Comparative read results

Each comparison used three warm-ups per variant and 30 measured repetitions per variant. The same single-client workload, parameters and sorted result ran in both sides. The order alternated between control-first and candidate-first across adjacent rounds. An index comparison created one optional invisible index. The control did not enable it, and the candidate session enabled it. The prior Phase 8 B0 run preceded all optional indexes. [MySQL invisible indexes](https://dev.mysql.com/doc/refman/8.0/en/invisible-indexes.html)

Positive improvement means faster. Improvement is 100 times (control median minus candidate median) divided by the control median. Speedup is the control median divided by the candidate median. The table reports server duration and gives client medians for comparison. Each individual summary retains IQR and descriptive p95.

### Cross-tier comparison and disposition

| Candidate | Workload | 10k reduction | 50k reduction | 100k reduction | 100k speedup | Disposition |
| --- | --- | ---: | ---: | ---: | ---: | --- |
| I01 | W02 Regional volumes | 1.91% | -0.39% | -0.05% | 1.000x | Neutral for this join |
| I01 | W05 Daily metering | 85.44% | 91.88% | 92.41% | 13.180x | Retain index |
| I01R | W04 July energy | 70.94% | 68.24% | 7.67% | 1.083x | Combined effect varies with scale |
| I02 | W01 Equality-first port key | 9.17% | 12.12% | 25.03% | 1.334x | Defer on absolute benefit |
| I03 | W01 Date-first port key | -7.76% | -2.99% | -3.29% | 0.968x | Reject for this query |
| I04 | W03 Booking coverage | 2.84% | 13.00% | 22.20% | 1.285x | Defer on absolute benefit |
| I05 | W06 Issued-revenue coverage | -27.68% | -129.44% | -136.10% | 0.424x | Reject |
| I06 | W07 Capture reconciliation coverage | 19.51% | 18.67% | -184.78% | 0.351x | Reject for the reference |
| I07 | W10 Fault detection date | 5.09% | 7.80% | 9.39% | 1.104x | Prefer the rewrite |
| R01 | W04 Half-open UTC range | 57.44% | 53.95% | 8.24% | 1.090x | Use the sargable SQL |
| R02 | W08 Paid-set anti-join | -162.99% | -146.76% | 9.82% | 1.109x | Preserve original across tiers |
| R03 | W10 Scoped maintenance aggregation | 63.82% | 52.18% | 42.28% | 1.733x | Retain rewrite |

The I01 metering index gave a covering range scan for 26, 139 and 277 matching sessions across the three tiers. Paired median time fell from 4.333 to 0.631 ms, 19.549 to 1.587 ms and 39.185 to 2.973 ms, respectively. The 50k standalone baseline had a different plan. These effects use each candidate's contemporaneous control. [10k metering plan](optimization/10k/I01/plans/W05.candidate.analyze.txt) [50k metering plan](optimization/50k/I01/plans/W05.candidate.analyze.txt) [Installed metering plan](final_optimization/W05-final.analyze.txt)

I05 regressed at every scale. At 100k MySQL drove through the network and sessions and then probed 98,028 charges. I06 used a covering range scan returning 11,300 payments at 50k. At 100k, the candidate-enabled plan instead drove by sessions and made 100,000 lookups using the preexisting payment-to-charge key. A visible candidate can change the chosen plan even when that candidate is absent from the selected access path. R02 also reversed direction across scales, with large regressions on both smaller tiers. [Issued-revenue regression plan](optimization/100k/I05/plans/W06.candidate.analyze.txt) [50k payment plan](optimization/50k/I06/plans/W07.candidate.analyze.txt) [100k payment plan](optimization/100k/I06/plans/W07.candidate.analyze.txt) [Comparison figure](charts/cross_tier_optimization.png)

### Representative 100k readings

| Comparison | Workload | Server control ms | Server candidate ms | Median improvement | Speedup | Client control ms | Client candidate ms |
| --- | --- | ---: | ---: | ---: | ---: | ---: | ---: |
| [I01](optimization/100k/I01/summary.csv) | W02 | 197.184 | 197.273 | -0.05% | 1.000x | 197.945 | 198.136 |
| [I01](optimization/100k/I01/summary.csv) | W05 | 39.185 | 2.973 | +92.41% | 13.180x | 40.339 | 4.368 |
| [I01R](optimization/100k/I01/summary.csv) | W04 | 207.900 | 191.962 | +7.67% | 1.083x | 208.595 | 193.009 |
| [I02](optimization/100k/I02/summary.csv) | W01 | 0.571 | 0.428 | +25.03% | 1.334x | 1.026 | 0.861 |
| [I03](optimization/100k/I03/summary.csv) | W01 | 0.550 | 0.569 | -3.29% | 0.968x | 1.047 | 1.001 |
| [I04](optimization/100k/I04/summary.csv) | W03 | 0.551 | 0.429 | +22.20% | 1.285x | 0.904 | 0.737 |
| [I05](optimization/100k/I05/summary.csv) | W06 | 194.616 | 459.487 | -136.10% | 0.424x | 195.302 | 460.188 |
| [I06](optimization/100k/I06/summary.csv) | W07 | 185.369 | 527.892 | -184.78% | 0.351x | 186.125 | 528.659 |
| [I07](optimization/100k/I07/summary.csv) | W10 | 12.333 | 11.175 | +9.39% | 1.104x | 12.935 | 11.867 |
| [R01](optimization/100k/R01/summary.csv) | W04 | 210.298 | 192.979 | +8.24% | 1.090x | 211.081 | 193.802 |
| [R02](optimization/100k/R02/summary.csv) | W08 | 366.192 | 330.224 | +9.82% | 1.109x | 367.068 | 330.987 |
| [R03](optimization/100k/R03/summary.csv) | W10 | 11.818 | 6.821 | +42.28% | 1.733x | 12.518 | 7.610 |

## Hypotheses, observed plans and disposition

### I01 W02

Single-column range access should reduce rows scanned for a period, especially the one-day meter cohort. The optimizer kept the existing port join path with about 1,000 loops. Neutral for this workload. [Control plan](optimization/100k/I01/plans/W02.control.analyze.txt) [Candidate plan](optimization/100k/I01/plans/W02.candidate.analyze.txt) [Raw timings](optimization/100k/I01/raw_timings.csv)

### I01 W05

Single-column range access should reduce rows scanned for a period, especially the one-day meter cohort. The measured plan changed from a scan of 100,000 sessions to a covering range scan of 277 matching sessions. Recommend for selective meter cohorts, subject to the tier checks. [Control plan](optimization/100k/I01/plans/W05.control.analyze.txt) [Candidate plan](optimization/100k/I01/plans/W05.candidate.analyze.txt) [Raw timings](optimization/100k/I01/raw_timings.csv)

### I01R W04

Combine the half-open UTC rewrite with the optional initiated_at index. The range rewrite made the expression sargable. The plan still used the existing port key. Attribute the measured difference to the combined variant and keep the rewrite available. [Control plan](optimization/100k/I01/combined/plans/W04.control.analyze.txt) [Candidate plan](optimization/100k/I01/combined/plans/W04.candidate.analyze.txt) [Raw timings](optimization/100k/I01/raw_timings.csv)

### I02 W01

Equality-first key should narrow the port timeline by date and reduce sorting. The equality-first composite used both range predicates and returned 41 rows without the baseline sort. Faster, with a 0.143 ms median saving. Defer the extra structure for this submillisecond workload. [Control plan](optimization/100k/I02/plans/W01.control.analyze.txt) [Candidate plan](optimization/100k/I02/plans/W01.candidate.analyze.txt) [Raw timings](optimization/100k/I02/raw_timings.csv)

### I03 W01

Date-first ordering narrows the date, while the later port criterion may leave more entries to inspect. The date-first option left the existing port lookup and sort in place. Reject for the tested selective port workload. [Control plan](optimization/100k/I03/plans/W01.control.analyze.txt) [Candidate plan](optimization/100k/I03/plans/W01.candidate.analyze.txt) [Raw timings](optimization/100k/I03/raw_timings.csv)

### I04 W03

Port and date can bound the range, while booking_state can supply the grouped outcome from the key. The covering booking index used port lookups and supplied booking state from the index. Faster, with a 0.122 ms median saving. Defer on absolute impact. [Control plan](optimization/100k/I04/plans/W03.control.analyze.txt) [Candidate plan](optimization/100k/I04/plans/W03.candidate.analyze.txt) [Raw timings](optimization/100k/I04/raw_timings.csv)

### I05 W06

Date first allows a window scan. The secondary key carries the charge operands and implicit session primary key. The candidate-enabled plan drove by ports and sessions, then applied the charge date condition after 98,028 session-level charge lookups. Reject. Visibility changed the plan and increased latency. [Control plan](optimization/100k/I05/plans/W06.control.analyze.txt) [Candidate plan](optimization/100k/I05/plans/W06.candidate.analyze.txt) [Raw timings](optimization/100k/I05/raw_timings.csv)

### I06 W07

State equality and date range can filter captures through a covering key carrying link and amount. The candidate-enabled plan entered through the network, then performed 100,000 payment lookups by the existing charge link. Reject. A covering candidate can still change the chosen join order unfavorably. [Control plan](optimization/100k/I06/plans/W07.control.analyze.txt) [Candidate plan](optimization/100k/I06/plans/W07.candidate.analyze.txt) [Raw timings](optimization/100k/I06/raw_timings.csv)

### I07 W10

A one-month detection predicate could gain range access on a compact secondary key. The candidate bounded the fault scan to 390 rows while the maintenance aggregate still processed the full table. Below the 10% median threshold. Prefer the measured cohort rewrite. [Control plan](optimization/100k/I07/plans/W10.control.analyze.txt) [Candidate plan](optimization/100k/I07/plans/W10.candidate.analyze.txt) [Raw timings](optimization/100k/I07/raw_timings.csv)

### R01 W04

Use an equivalent half-open UTC range so the time predicate can use an ordered key. The UTC half-open bounds avoid computing a calendar date on every compared row. The plan retained the same access path. Keep the simpler sargable form used by the analytical catalog. The paired benefit was 8.24%. [Control plan](optimization/100k/R01/plans/W04.control.analyze.txt) [Candidate plan](optimization/100k/R01/plans/W04.candidate.analyze.txt) [Raw timings](optimization/100k/R01/raw_timings.csv)

### R02 W08

Replace the per-charge anti-existence condition with a distinct paid-set anti-join. The optimizer used a materialized paid set in both versions. The rewritten left anti-join preserved all 12 monthly totals. Promising but below the practical 10% threshold in this workload sample. [Control plan](optimization/100k/R02/plans/W08.control.analyze.txt) [Candidate plan](optimization/100k/R02/plans/W08.candidate.analyze.txt) [Raw timings](optimization/100k/R02/raw_timings.csv)

### R03 W10

Restrict maintenance pre-aggregation to the selected fault cohort before the final regional roll-up. The maintenance aggregate shrank to 137 groups after filtering the June faults, compared with 1,666 groups in the control. Retain the query rewrite as the preferred tested form. It requires no additional index. [Control plan](optimization/100k/R03/plans/W10.control.analyze.txt) [Candidate plan](optimization/100k/R03/plans/W10.candidate.analyze.txt) [Raw timings](optimization/100k/R03/raw_timings.csv)

## Storage and write trade-offs

The initial InnoDB metadata snapshots reported unchanged allocation during the timed index trials. A separate diagnostic later refreshed statistics with ANALYZE TABLE before adding each candidate, after adding it, and after removal. The figures below are approximate allocated secondary-index bytes for the affected table. These refreshes took place outside the latency experiments and may change plans on future runs. The developer account could not read mysql.innodb_index_stats. [Native storage evidence](optimization/100k/storage_refresh.json)

| Candidate | Table | 10k extra bytes | 50k extra bytes | 100k extra bytes |
| --- | --- | ---: | ---: | ---: |
| I01 | charging_sessions | 245,760 | 1,589,248 | 2,637,824 |
| I02 | charging_sessions | 278,528 | 1,589,248 | 3,686,400 |
| I03 | charging_sessions | 278,528 | 1,589,248 | 3,686,400 |
| I04 | reservations | 163,840 | 1,589,248 | 2,637,824 |
| I05 | session_charges | 360,448 | 2,637,824 | 4,734,976 |
| I06 | payments | 524,288 | 3,686,400 | 5,783,552 |
| I07 | fault_events | 65,536 | 98,304 | 131,072 |

[Allocation comparison data](index_storage_comparison.csv) · [Storage figure](charts/index_allocation_by_tier.png)

An isolated I01 write probe replayed 5,000 source rows into each of two session-local InnoDB copies after three warm-ups. Each variant had 30 measured runs. The baseline INSERT median was 122.126 ms and the candidate median was 137.708 ms, a 12.76% increase. Every batch rolled back and each temporary table returned to zero rows. Copying source rows and maintaining the optional key were included. Temporary-table foreign-key checks, durable redo and commit behavior were outside this probe. [Write measurements](optimization/100k/I01-write-probe/raw_timings.csv) [Probe inventory](optimization/100k/I01-write-probe/inventory.json)

## Final index configuration and limitations

The reference has **78 indexes**, comprising all 77 integrity indexes and `ix_vg09_sessions_initiated` on `charging_sessions(initiated_at)`. The developer installed I01 after validating all three physical tiers. The installed index passed equivalence checks for all ten reference workloads. The final metering plan uses the expected covering range scan. All 3,145,336 reference rows, ten triggers and the original template hash were preserved. Both research schemas retain the 77-index baseline. [Final evidence](final_optimization/deployment.json) [Final index SQL](../04_SQL/11_Performance/02_retain_daily_meter_index.sql)

The June maintenance rewrite reduced median latency by 42.28% to 63.82% across the three tiers. At 100k, it reduced materialized maintenance groups from 1,666 to 137. The saved query also matched the 100k output after I01 was installed. The sargable July range was already available in the analytical catalog. [Recommended maintenance SQL](../04_SQL/09_Queries/optimized/VG07-34_scoped_maintenance.sql) [Final maintenance plan](final_optimization/W10-rewrite-final.analyze.txt)

The exact table DDL comparison found eight CHECK clauses whose MySQL-rendered ASCII string literals now carry an `_ascii` introducer. The prior rendering used `_utf8mb4` for the same ASCII content. All other DDL lines and the 77 index definitions matched. The verifier compared both forms on each affected live row using null-safe truth equivalence and found zero differences. All 176 CHECKs remain enforced. [Reference verification](final_reference_verification.json) [MySQL repertoire](https://dev.mysql.com/doc/refman/8.0/en/charset-repertoire.html) [MySQL collation coercibility](https://dev.mysql.com/doc/refman/8.0/en/charset-collation-coercibility.html)

The selected index trades write cost and storage for selective reads. Paired timings used a single client, fixed parameter cohorts and a shared warmed server. The temporary write probe measures index maintenance on a 5,000-row batch. Durable commit cost, mixed workloads and concurrent performance remain outside this measurement. Predicate selectivity, plan changes, cache state and the single synthetic network limit generalization. Restricted analyst reporting remains deferred, and the full fresh-target installation has yet to be tested. [Reproduction workflow](../04_SQL/11_Performance/README.md)
