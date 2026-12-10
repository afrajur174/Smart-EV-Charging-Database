# Reproduce the VoltGrid study

Generate 10k, 50k and 100k physical tiers with the fixed seed and [dataset configuration](../05_Data/dataset_config.json). Use separate authorized schemas with equivalent table definitions and integrity indexes. [Restore steps](RESTORE.md)

Preserve each workload’s SQL and parameters. Use three baseline warm-ups and 30 measured executions per workload and tier. Alternate paired control and candidate runs with equivalent result hashes. Preserve raw results, median, interquartile range, descriptive p95 and execution plans. [Benchmark method](../07_Performance_Results/BENCHMARK_PLAN.md) [Baseline summaries](../07_Performance_Results/baseline_across_tiers.csv) [Paired summaries](../07_Performance_Results/optimization_across_tiers.csv) [Scalability chart](../07_Performance_Results/charts/scalability.png)

The historical benchmark runners in `04_SQL/11_Performance` include target identity and scope checks for the lab instance. Review target/schema mappings and permissions before adapting them. The measurements cover one host, one client, one MySQL patch and synthetic data. The temporary INSERT probe excludes durable commit cost, and restricted analyst reporting remains deferred.
