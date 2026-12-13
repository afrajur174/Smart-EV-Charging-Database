"""Test MySQL role boundaries and simultaneous booking requests on a fresh instance."""
import argparse
from concurrent.futures import ThreadPoolExecutor
from datetime import datetime, timedelta
import json
from pathlib import Path
import shutil
import subprocess
import time

from mysql_lab import isolated_server, SQL

A, B = "vg55_customer", "vg55_customer_b"
ROLES = {
    "customer": "customer_booking customer_reservations customer_charging",
    "booking": "customer_booking customer_reservations",
    "ops": "ops_charging ops_expire ops_meter ops_fault assess_energy issue_charge",
    "admin": ("assess_energy issue_charge payment admin_ownership admin_deactivate "
              "admin_tariff admin_meter_review maintenance admin_clearance"),
    "finance": "payment refund",
    "technician": "maintenance",
    "analyst": "",
    "auditor": "",
}
READ = "CALL voltgrid.vg55_customer_reservations();"
VIEW = "SELECT * FROM voltgrid.vg55_analyst_inventory ORDER BY region_code;"
RACES = 20


def check(actual, expected):
    if actual != expected:
        raise AssertionError(f"Expected {expected!r}, got {actual!r}")


def check_roles(db):
    query = db.query
    for role, routines in ROLES.items():
        user = B if role == "booking" else "vg55_" + role
        name = "vg55_r_" + role
        check(query(f"SELECT account_locked, ssl_type FROM mysql.user WHERE User='{user}';"),
              "Y\tANY")
        query(f"ALTER USER '{user}'@'localhost' IDENTIFIED BY '{db.password(user)}' ACCOUNT UNLOCK;")
        check(query("SELECT CURRENT_USER(), CURRENT_ROLE();", user),
              f"{user}@localhost\t`{name}`@`%`")
        if not query("SHOW SESSION STATUS LIKE 'Ssl_cipher';", user).startswith("Ssl_cipher\t"):
            raise AssertionError("Missing TLS cipher")
        grants = query(f"""SELECT Routine_name FROM mysql.procs_priv
            WHERE User='{name}' AND Db='voltgrid' AND Proc_priv='Execute';""")
        check(sorted(grants.splitlines()), sorted("vg55_" + r for r in routines.split()))
        query("SELECT user_id FROM voltgrid.users LIMIT 1;", user, 1142)
        query("UPDATE voltgrid.reservations SET booking_state='canceled' WHERE 1=0;", user, 1142)
        query("CALL voltgrid.vg_reservation(NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL);", user, 1370)
        if user in (A, B):
            query("SET ROLE NONE; " + READ, user, 1370)
        else:
            query(READ, user, 1370)
        if role != "analyst":
            query(VIEW, user, 1142)
        if role != "auditor":
            query("SELECT * FROM voltgrid.vg55_audit_events;", user, 1142)
    query("CALL voltgrid.vg55_customer_charging(NULL,NULL,NULL,NULL,NULL,NULL);", B, 1370)
    query("SELECT * FROM voltgrid.regions;", "vg55_analyst", 1142)
    query("SELECT * FROM voltgrid.audit_logs;", "vg55_auditor", 1142)
    check(query(VIEW, "vg55_analyst").splitlines(), ["R1\t1\t2\t33.000", "R2\t0\t0\t0.000"])
    check(query("SELECT account_locked FROM mysql.user WHERE User='vg55_owner';"), "Y")


def wait_count(db, sql, count):
    deadline = time.monotonic() + 8
    while time.monotonic() < deadline:
        if db.query(sql) == str(count):
            return
        time.sleep(0.03)
    raise AssertionError(f"Did not observe {count} locks or waiters")


def race(db, first, second):
    # Hold the common station row until MySQL reports two waiting connections.
    # A fast sequential run must never count as a concurrency test.
    with ThreadPoolExecutor(max_workers=2) as pool:
        with subprocess.Popen(db.connect(), env=db.env, stdin=subprocess.PIPE,
                              stdout=subprocess.DEVNULL, text=True) as gate:
            jobs = []
            try:
                gate.stdin.write("START TRANSACTION; SELECT station_id FROM voltgrid.stations "
                                 "WHERE station_id=1 FOR UPDATE;\n")
                gate.stdin.flush()
                wait_count(db, """SELECT COUNT(*) FROM performance_schema.data_locks
                    WHERE OBJECT_SCHEMA='voltgrid' AND OBJECT_NAME='stations'
                    AND LOCK_TYPE='RECORD' AND LOCK_STATUS='GRANTED';""", 1)
                jobs = [pool.submit(db.query, sql, user) for user, sql in (first, second)]
                wait_count(db, """SELECT COUNT(DISTINCT REQUESTING_THREAD_ID)
                           FROM performance_schema.data_lock_waits;""", 2)
            except AssertionError:
                # Surface an early client failure instead of a generic wait timeout.
                for job in jobs:
                    if job.done():
                        job.result()
                raise
            finally:
                gate.communicate("ROLLBACK;\n", timeout=10)
            check(gate.returncode, 0)
            return [job.result().split("\t") for job in jobs]


def booking(key, owner, start, port=1):
    end = start + timedelta(minutes=30)
    return (f"CALL voltgrid.vg55_customer_booking('{key}','confirm',NULL,"
            f"'{port}','{owner}','{start}','{end}');")


def check_bookings(db):
    query = db.query
    start = datetime.fromisoformat(query("SELECT UTC_DATE() + INTERVAL 2 DAY;"))
    step = timedelta(minutes=30)
    query(booking("foreign", 1, start), B, 51011)
    query(booking("foreign", 2, start), A, 51011)
    query(booking("invalid", 2, start, "1x"), B, 51012)
    query("SET time_zone='+01:00'; " + booking("zone", 1, start), A, 51013)
    check(query("SELECT COUNT(*) FROM voltgrid.operation_requests;"), "0")

    # Both customers may reuse a client key. Their receipts must be independent.
    for i in range(RACES):
        key = f"slot-{i}"
        results = race(db, (A, booking(key, 1, start)), (B, booking(key, 2, start)))
        check(sorted(row[0] for row in results), ["BOOKING_CONFLICT", "OK"])
        check([row[3] for row in results], ["0", "0"])
        check(query(f"""SELECT COUNT(*) FROM voltgrid.reservations
            WHERE port_id=1 AND booked_from='{start}' AND booking_state='confirmed';"""), "1")
        start += step

    pair = race(db, (A, booking("ports", 1, start)), (B, booking("ports", 2, start, 2)))
    check([r[0] for r in pair], ["OK", "OK"])
    rid = pair[0][1]
    cancel = f"CALL voltgrid.vg55_customer_booking('stop','cancel','{rid}',NULL,NULL,NULL,NULL);"
    query(cancel, B, 51011)
    query(cancel.replace(rid, pair[1][1]), A, 51011)
    check(query(f"SELECT booking_state FROM voltgrid.reservations WHERE reservation_id={rid};"),
          "confirmed")
    check(query(cancel, A).split("\t")[0], "OK")
    check(query(cancel, A).split("\t")[3], "1")
    start += step
    pair = race(db, (A, booking("left", 1, start)), (B, booking("right", 2, start + step)))
    check([r[0] for r in pair], ["OK", "OK"])
    start += 2 * step
    pair = race(db, (A, booking("early", 1, start)),
                (B, booking("late", 2, start + timedelta(minutes=15))))
    check(sorted(r[0] for r in pair), ["BOOKING_CONFLICT", "OK"])
    start += 2 * step
    pair = race(db, (A, booking("car1", 1, start)), (A, booking("car2", 1, start, 2)))
    check(sorted(r[0] for r in pair), ["BOOKING_CONFLICT", "OK"])
    start += step
    request = (A, booking("repeat", 1, start))
    pair = race(db, request, request)
    check(pair[0][:3], pair[1][:3])
    check(pair[0][0], "OK")
    check(sorted(r[3] for r in pair), ["0", "1"])
    query(booking("repeat", 1, start, 2), A, 1644)

    for owner, user in enumerate((A, B), 1):
        trusted = query(f"""SELECT reservation_id,port_id,booked_from,booked_until,booking_state
            FROM voltgrid.reservations WHERE ownership_id={owner}
            ORDER BY booked_from,reservation_id;""")
        if not trusted:
            raise AssertionError("Empty customer history")
        check(query(READ, user), trusted)
    check(query("SELECT COUNT(*) FROM voltgrid.reservations;"), str(RACES + 7))
    check(query("SELECT COUNT(*) FROM voltgrid.reservations WHERE booking_state='canceled';"), "1")
    expected = str(2 * RACES + 10)
    check(query("SELECT COUNT(*) FROM voltgrid.operation_requests;"), expected)
    check(query("SELECT COUNT(*) FROM voltgrid.audit_logs;"), expected)
    check(query("SELECT COUNT(*) FROM voltgrid.vg55_audit_events;", "vg55_auditor"), expected)
    check(query("""SELECT COUNT(DISTINCT request_key) FROM voltgrid.operation_requests r
        JOIN voltgrid.audit_logs a ON r.request_key=a.correlation_key
        WHERE a.detail=r.result_code AND r.result_code IN ('OK','BOOKING_CONFLICT');"""), expected)
    return int(expected)


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--mysql-bin", type=Path,
                        default=Path(shutil.which("mysql") or "C:/MySQL/bin/mysql.exe").parent)
    args = parser.parse_args()
    with isolated_server(args.mysql_bin) as db:
        db.install()
        version = db.query("SELECT VERSION();")
        try:
            check_roles(db)
            records = check_bookings(db)
        finally:
            db.query((SQL / "07_Security/090_lock_runtime_logins.sql").read_text(encoding="utf8"))
            check(db.query("SELECT COUNT(*) FROM mysql.user WHERE LEFT(User,5)='vg55_' "
                           "AND account_locked='N';"), "0")
    print(json.dumps({
        "mysql": version, "status": "passed", "tls_logins": len(ROLES),
        "analyst_regions": 2, "customers": 2, "same_slot_races": RACES,
        "observed_two_waiters": RACES + 5,
        "other_races": ["different ports", "adjacent slots", "partial overlap",
                        "same vehicle", "duplicate request"],
        "matched_receipts_and_events": records, "unlocked_project_accounts_at_end": 0
    }, indent=2))


if __name__ == "__main__":
    main()
