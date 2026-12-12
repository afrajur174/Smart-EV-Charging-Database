"""Offline checks for W05 and the local schema evidence used by the benchmarks."""

from hashlib import sha256
import json
import os
from pathlib import Path
import unittest
from unittest.mock import patch

from benchmark import EVIDENCE, SCHEMA, query_for
from selectivity import INDEX, queries
from verify_reference import checked_ddl, hash_text


class MeterQueryTests(unittest.TestCase):
    def test_reference_files(self):
        report = json.loads((EVIDENCE / "analytics_results.json").read_text(encoding="utf-8"))
        self.assertEqual(report["status"], "PASS")
        self.assertEqual({r["id"] for r in report["records"]}, {f"VG07-{i:02}" for i in range(1, 41)})
        for record in report["records"]:
            tsv = EVIDENCE / "outputs" / (record["id"] + ".tsv")
            # A Windows checkout can translate each LF in a reference file to CRLF.
            data = tsv.read_bytes().replace(b"\r\n", b"\n")
            self.assertEqual(sha256(data).hexdigest(), record["output_sha256"], record["id"])

    def test_one_day_is_the_original_query(self):
        self.assertEqual(queries(1)[1], query_for("W05"))

    def test_exclusive_end_and_identical_filters(self):
        for days, end in [(1, "06-15"), (7, "06-21"), (30, "07-14")]:
            with self.subTest(days=days):
                control, candidate, count = queries(days)
                self.assertEqual(control.replace(f" IGNORE INDEX ({INDEX})", ""), candidate)
                for sql in (control, candidate, count):
                    self.assertIn("c.initiated_at >= '2025-06-14 16:00:00'", sql)
                    self.assertIn(f"c.initiated_at < '2025-{end} 16:00:00'", sql)

    def test_changed_query_stops_experiment(self):
        with patch("selectivity.query_for", return_value="SELECT 1"):
            with self.assertRaises(RuntimeError):
                queries(7)


class SchemaEvidenceTests(unittest.TestCase):
    def setUp(self):
        self.files = {}
        env = patch.dict(os.environ, VOLTGRID_SCHEMA_RUN=str(Path(__file__).parent))
        env.start()
        self.addCleanup(env.stop)
        for method, reader in [("read_text", self.read), ("read_bytes", lambda path: self.read(path).encode())]:
            mock = patch.object(Path, method, autospec=True, side_effect=reader)
            mock.start()
            self.addCleanup(mock.stop)
        self.ddl = "example\tCREATE TABLE example (id int)"
        self.summary = dict(prepared=647, executed=647, selected=647, unchanged=True,
                            results={"PASS": 647}, error=None)
        self.write("summary.json", self.summary)
        for stage in ("before", "after"):
            self.files[f"{stage}-show-create-tables.txt"] = self.ddl
            self.write(f"{stage}-state.json", dict(show_create_sha256=hash_text(self.ddl),
                                                   counts=dict.fromkeys(SCHEMA, 0)))

    def write(self, name, value):
        self.files[name] = json.dumps(value)

    def read(self, path, **kwargs):
        if path.name not in self.files:
            raise FileNotFoundError(path)
        return self.files[path.name]

    def test_complete_run(self):
        self.assertEqual(checked_ddl({}), (self.ddl, "local_full_test"))

    def test_incomplete_run(self):
        self.write("summary.json", dict(self.summary, executed=646))
        with self.assertRaises(RuntimeError):
            checked_ddl({})

    def test_changed_tables(self):
        self.files["after-show-create-tables.txt"] = "changed"
        with self.assertRaises(RuntimeError):
            checked_ddl({})

    def test_missing_snapshot(self):
        del self.files["before-show-create-tables.txt"]
        with self.assertRaises(FileNotFoundError):
            checked_ddl({})


if __name__ == "__main__":
    unittest.main()
