# VoltGrid SQL workspace

The owner deployed voltgrid and all 32 InnoDB tables in Workbench. The dedicated login path now supports direct CLI work for each authorized phase. Phase 5.2 is complete. Table definitions, CHECKs and the scheduled-event inventory passed. [Final review](PHASE_5_2_FINAL_REVIEW.md) · [Deployment execution log](DEPLOYMENT_EXECUTION_LOG.md)

## Direct execution workflow

1. Review the SQL and phase authorization. Start with read-only checks and verify the dedicated account, target and enabled FK checks. Use TCP 127.0.0.1:3306, database voltgrid and login path voltgrid. Keep authentication within MySQL's native client.
2. Run the reviewed files in dependency order. Stop at the first MySQL error, preserve the native exit code and capture full non-sensitive result sets and diagnostics in the project. Use UTC for the session and explicit UTC values for DATETIME fields.
3. Reconcile result sets with the logical and physical baseline and record outstanding limitations.

Where PowerShell can load project scripts, pin each reviewed file's SHA-256 and use the reusable runner. The example verifies the already-deployed final layer. [Invoke-VoltGridSql.ps1](Invoke-VoltGridSql.ps1)

```powershell
$file = '04_SQL/10_Testing/000_verify_dependency_layer.sql'
# Capture this hash after reviewing the exact file to execute.
$approvedHash = (Get-FileHash -LiteralPath $file -Algorithm SHA256).Hash
& .\04_SQL\Invoke-VoltGridSql.ps1 -SqlFile $file -ExpectedSha256 $approvedHash -CompletedLayer 9 -RunLabel phase5_2
```

The runner accepts one or more paired SQL files and reviewed hashes. It checks the complete queue before execution, restricts paths and schema targets, pins the local server identity and refuses destructive operations. ReadOnly is the default. Change mode supports reviewed, schema-qualified InnoDB table creation, index creation, single additive ALTER operations and INSERT VALUES. Other statement shapes require an appropriate reviewed path in a separately authorized phase. Approve only queries whose results are safe to log. The runner retains ordered XML result-set fragments, including empty result sets, plus stderr, file hashes and native exit codes under `04_SQL/Execution_Logs`.

This host's effective PowerShell execution policy is Restricted and blocked the saved script. The runner passed the PowerShell parser check. Direct mysql.exe remains available from the shell and was used for verification with the same identity and UTC/read-only settings. Continue authorized work through that client while the policy applies.

```powershell
mysql --login-path=voltgrid --database=voltgrid -e "SELECT VERSION(), CURRENT_USER(), DATABASE();"
```

The Phase 5.3 Python harness uses the same native client and adds per-case transactions, expected-error checks and independent cleanup verification. All 647 cases passed. [Test instructions](10_Testing/Phase_5_3/README.md) · [Test report](10_Testing/PHASE_5_3_TEST_REPORT.md)

Phase 5.4 installed 22 invoker-context procedures. The operational harness checks committed effects, failure and concurrency outcomes and then explicitly removes only its fixture scope. The final Phase 5.3 regression passed with the documented routine inventory. [Procedure workflow](04_Stored_Procedures/README.md) · [Phase 5.4 test report](10_Testing/PHASE_5_4_TEST_REPORT.md)

Phase 5.5 security and Phase 5.6 functional and concurrency testing are complete. The guard-only administrator run installed the final DELETE guards. Restricted analyst reporting is deferred, and the developer CLI supports the regional inventory query and the targeted final-schema concurrency suite. [Security report](10_Testing/PHASE_5_5_COMPLETION_REPORT.md) [Functional and concurrency report](10_Testing/PHASE_5_6_COMPLETION_REPORT.md)

Phase 5.7 verified the empty implementation baseline and prepared ordered restore bundles. Phase 6 then loaded the validated 100,000-session reference dataset. Treat the Phase 5 empty-schema fixture runs as historical evidence. Use an authorized empty target for any future replay. [Final implementation review](10_Testing/PHASE_5_7_COMPLETION_REPORT.md) [Export and restoration](12_Export/README.md) [Dataset workflow](../05_Data/README.md)

## Package

| Directory | Contents |
| --- | --- |
| 00_Environment | Read-only server metadata and schema conflicts |
| 01_Database and 02_Tables | Original deployment files retained for evidence |
| 03_Integrity_Indexes | Inline in the table definitions |
| 04_Stored_Procedures | Guarded operations, helper routines, catalog and deployment manifest |
| 05_Triggers and 07_Security | Deployed staged history protections and restricted runtime provisioning sources |
| 10_Testing | Dependency-layer, definition and identity checks, plus the Phase 5.3 integrity suite |
| 09_Queries | Forty validated business queries, complete TSV outputs and analytical query catalog |
| 11_Performance | Fixed workloads, persistent CLI benchmark harness, isolated-tier restore and index experiments |
| Execution_Logs | Full verification results, reviewed CHECK evidence and Phase 5.3 execution transcripts |
| 12_Export | Ordered definition bundles, final implementation manifest and restoration instructions |
| Other SQL directories | Reserved for later authorized work |

[Implementation manifest](IMPLEMENTATION_MANIFEST.md) · [Compatibility review](../03_Database_Design/MYSQL_COMPATIBILITY_REVIEW.md)
