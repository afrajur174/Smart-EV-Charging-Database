"""Exercise the analytical checks without requiring a running MySQL server."""

import unittest
from unittest.mock import Mock

from run_analytics import validate


class ReservationTests(unittest.TestCase):
    def check_groups(self, groups, linked_total):
        session = Mock()
        session.query.return_value = [str(linked_total)]
        spec = {
            "id": "VG07-13",
            "check": "sum:linked",
            "reference": "SELECT COUNT(reservation_id) FROM charging_sessions",
        }
        rows = [f"{state}\t{requests}\t{links}" for state, requests, links in groups]
        validate(spec, ["booking_state", "requests", "linked"], rows, session)

    def test_valid_groups(self):
        self.check_groups([("fulfilled", 3, 3), ("expired", 2, 0), ("canceled", 1, 0)], 3)

    def test_empty_result(self):
        self.check_groups([], 0)

    def test_unfulfilled_groups_must_have_no_links(self):
        for state in ("canceled", "rejected", "expired"):
            with self.subTest(state=state), self.assertRaisesRegex(ValueError, state):
                self.check_groups([(state, 10, 1)], 1)

    def test_each_fulfilled_request_needs_a_link(self):
        with self.assertRaisesRegex(ValueError, "fulfilled"):
            self.check_groups([("fulfilled", 3, 2)], 2)

    def test_independent_total_still_matters(self):
        with self.assertRaisesRegex(ValueError, "independent expected"):
            self.check_groups([("fulfilled", 3, 3)], 4)


if __name__ == "__main__":
    unittest.main()
