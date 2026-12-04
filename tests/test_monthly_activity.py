import datetime
from pathlib import Path
import re
import sqlite3
import unittest


class MonthlyActivitySQLTest(unittest.TestCase):
    def test_distinct_pages_per_book_per_day_and_empty_year(self):
        source = (Path(__file__).resolve().parents[1] /
                  "components/simpleui/infra/sui_stats_ledger.lua").read_text()
        section = source.split("local function fetchDays(conn, lo, hi)", 1)[1]
        query = re.search(r"query\(conn, string.format\(\[\[(.*?)\]\]", section, re.S)[1]
        stamp = lambda month, day: int(datetime.datetime(2026, month, day, 12).timestamp())
        db = sqlite3.connect(":memory:")
        db.execute("CREATE TABLE page_stat_data (start_time, page, id_book, duration)")
        db.executemany("INSERT INTO page_stat_data VALUES (?, ?, ?, ?)", [
            (stamp(1, 2), 1, 1, 10), (stamp(1, 2), 1, 1, 15),
            (stamp(1, 2), 1, 2, 10), (stamp(1, 3), 1, 1, 10),
            (stamp(1, 3), 2, 1, 0), (stamp(10, 5), 8, 1, 5)])
        start = lambda year: int(datetime.datetime(year, 1, 1).timestamp())
        def daily_pages(year):
            sql = query % (start(year), f" AND start_time < {start(year + 1)}")
            return [(row[0], row[-1]) for row in db.execute(sql)]

        self.assertEqual(daily_pages(2026), [("2026-01-02", 2), ("2026-01-03", 1), ("2026-10-05", 1)])
        self.assertEqual(daily_pages(2027), [])
        db.close()


if __name__ == "__main__":
    unittest.main()
