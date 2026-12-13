# Reproduce the VoltGrid study

## Check the saved evidence

From the project root, run `python -B 04_SQL/check_evidence.py` with Python 3.12. This reads the saved files without opening MySQL. It checks each query and result hash, counts rows, verifies the 30 rounds per group and recomputes the median server times and the 36 paired percentage changes.

## Repeat the database checks

1. Use the [restore guide](RESTORE.md) for the table tests, load and analytical queries. Keep the generated manifest and committed load record together.
2. Run [the two-customer test](../VERIFICATION.md#two-customers-one-port) separately. It creates a temporary server with two customers, two ports and an empty region.
3. For the [benchmark](../04_SQL/11_Performance/README.md), generate the 10k, 50k and 100k tiers from the same [configuration](../05_Data/dataset_config.json). Start with the same 77 indexes on all three schemas. The standalone course file includes the final index, so it is unsuitable as an unmodified baseline.
4. Keep each workload's parameters fixed. After three warm-up runs, measure each workload 30 times. Alternate control and candidate runs. Compare result hashes before interpreting the timing difference.

[Baseline medians](../07_Performance_Results/baseline_across_tiers.csv) · [Paired comparisons](../07_Performance_Results/optimization_across_tiers.csv) · [Scaling chart](../07_Performance_Results/charts/scalability.png)

The original runs used MySQL 8.0.46. We repeated checks on 8.0.44. Timings depend on hardware, cache state and optimizer statistics. The write probe used a temporary table and excluded durable commit time. [Verification notes](../VERIFICATION.md)
