# Original benchmark proposal

The workload numbers below belong to the planning stage. In the final experiment W05 measured daily meter evidence. Use the [executed workload definitions](../04_SQL/11_Performance/benchmark_config.json) to read the [measured results](baseline_across_tiers.csv).

## Experimental configurations

Mandatory tiers are 10,000, 50,000 and 100,000 charging sessions. The optional 1,000,000-session stress tier depends on an approved pilot showing feasible disk headroom, data load time, memory footprint and run duration. Record actual related records at each tier, including meter readings, reservations, faults, maintenance, billing and audit data. Maintain referential closure and comparable distributions using deterministic stratification. Keep the master footprint and observation window constant across mandatory tiers. Document any stress-tier deviations explicitly.

| Variant | Integrity indexes | Candidate index |
| --- | --- | --- |
| B0 | All primary, unique and foreign-key-supporting indexes required for integrity | No optional workload index |
| B1 | Same required coverage | Workload-specific single-column secondary candidate |
| B2 | Same required coverage | Workload-specific composite secondary candidate instead of the B1 candidate |

Inventory explicit and implicit indexes. If a required index already supplies equivalent access, retain it and choose a distinct candidate or report the comparison as uninformative. Compare one optional index change at a time, change index configuration outside timing, and keep business semantics identical.

## Workload and evidence

| ID | Workload | Comparison |
| --- | --- | --- |
| W01 | Time-bounded history for a port, optionally ordered by start | Start-time candidate versus port and start-time composite |
| W02 | Multi-table JOIN from sessions through ports and stations to regions, with time and geography predicates | Compare access paths at several selectivities with integrity join keys present |
| W03 | Aggregate terminal charging session counts and accepted energy, including interrupted charging, by region and completion period | Compare date candidate with state and completion-date composite, noting sort or temporary work |
| W04 | JOIN sessions to meter evidence and aggregate a fixed cohort | Keep required child lookup coverage, compare session-cohort access and record child plan |
| W05 | Reservation and availability lookup for requested intervals | Cover adjacency, no eligible port, sparse periods and peaks. Compare single port or time predicates with a composite scoped to port and booking state/time |
| W06 | Billing reconciliation across session, assessment, charge, payment and refund | Compare age and state filters for unresolved assessments and payments, with multi-table reconciliation of capture, net revenue and refund headroom |
| W07 | Concurrent transaction correctness | Orchestrate competing bookings and starts, expiry versus start, ownership transfer versus confirmation, planned maintenance versus booking, critical fault versus start, pending payment reconciliation versus retry, and concurrent refunds. Record outcomes and check every invariant after each scheduled attempt. Run separately from single-client latency tests. |
| W08 | Write and storage overhead | Load or replay identical inserts, updates and mixed batches on separately restored snapshots. Compare elapsed time, throughput, secondary-index size, table size, and lock or retry statistics. Use fixed batch sizes, transaction scopes and commit settings. |

## Reproducibility and measurement

1. Record exact MySQL patch version, operating system, CPU, RAM, disk, storage engine, InnoDB buffer pool size and relevant settings, isolation and durability settings, client versions, connection and time zone, statistics refresh procedure, disk and cache conditions, and measurement instrumentation. Keep these fixed across variants. Log the index manifest and the method and units used to obtain index size.
2. Freeze dataset checksums and queries. From a recorded seed, choose parameter sets stratified by region, activity, outcome and measured selectivity, including representative sparse, dense and boundary cases. Record the parameter manifest and use the same parameter order and data at each within-tier comparison. Record achieved selectivity at each tier.
3. Verify equivalent results before comparing performance. Canonically order result sets or hash a stable representation with fixed decimal and null handling. For correctness and write phases, also compare final states, row counts and expected transition and constraint outcomes. Retain evidence for failed runs and explain any exclusion.
4. Use warm-cache single-client runs for primary latency comparisons. Run three untimed warm-ups and at least 30 measured runs per selected configuration and workload using a fixed parameter manifest. Counterbalance variant order across measurement blocks and use the same cache preparation each time. Use independent reruns if a result depends strongly on order or machine load. Cold-cache testing is optional and separate, with an explicit reset protocol and cache-state reporting. Keep concurrency schedules and write snapshots separate from the read benchmark.
5. Measure client elapsed time with a monotonic clock from submission until full result consumption. Where available, record server elapsed time and rows examined for the exact statement event, plus rows returned. Preserve raw units and account for unavailable counters. The server rows-examined measure excludes work internal to storage engines. [MySQL statement event metrics](https://dev.mysql.com/doc/refman/8.0/en/performance-schema-events-statements-current-table.html)
6. Collect EXPLAIN and EXPLAIN ANALYZE in separate diagnostic runs. Store selected index, access type, estimated and actual rows as available, iterator loops and relevant work such as sorting. EXPLAIN ANALYZE executes the read query and depends on the installed patch level (MySQL 8.0.18 or later). Do not include these diagnostics in ordinary timing samples. [MySQL EXPLAIN documentation](https://dev.mysql.com/doc/refman/8.0/en/explain.html)
7. Report **median and IQR** as primary latency statistics, with a declared quantile method. Use p95 descriptively only. At 30 observations it is sensitive to a small number of tail runs and is weak evidence for a stable tail effect. Preserve raw time series and report variability across blocks, matched parameter groups and independent reruns. If uncertainty intervals are used, document their assumptions and resample at an appropriate independent or paired unit. Treat inconsistent results or weak precision as inconclusive.
8. For relevant index optimizations, use a **practical threshold of at least 10% median latency reduction** relative to the equivalent B0 run, calculated as (B0 median − candidate median) ÷ B0 median. Apply the threshold only to valid comparable timings and interpret it alongside uncertainty, rows examined, index size and write overhead. Equivalent results and reproducibility are mandatory acceptance criteria. A speedup is not assumed.

A run record includes dataset ID and counts, index manifest and size, workload and parameter IDs, order/block, cache state, raw time and units, returned rows, outcome, correctness evidence, plan reference and local environment. Baseline and paired candidate comparisons are complete across all three physical tiers. Diagnostic iterator row counts are available in the native plans. [Baseline report](PHASE_8_BASELINE_REPORT.md) [Optimization report](PHASE_9_OPTIMIZATION_REPORT.md)

## Phase 4 logical baseline

The [optimization study](PHASE_9_OPTIMIZATION_REPORT.md) compares optional indexes against the original schema. Retain at least the mandatory baseline manifest in every variant. The 10% practical threshold is not an overall project pass criterion. Verify engine capabilities and lock/correctness behavior after Phase 5 authorization. The optional stress tier remains dependent on an approved feasibility pilot.
