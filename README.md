# PLP Data Analytics Assignment 7: PesaPap Growth Analytics

PesaPap is a Kenyan digital-payments start-up. The Head of Growth needs a KPI scorecard, answers to growth questions written in SQL, and a recommendation on whether to roll out a simplified sign-up screen. Group B of an experiment saw the new screen.

Built with Python (pandas, scipy) and SQLite.

## Headline recommendation

**Roll out the simplified sign-up screen.** Group B converted at 13.81% against 10.46% for group A. That is 3.34 percentage points higher, a relative lift of 32.0%. The chi-square test gives p = 0.0061, and the 95% confidence interval for the difference is 1.01 to 5.67 percentage points. Users were assigned at random, so the screen can be credited for the lift. The real gain could be as small as about 1 point, and we only measured sign-up conversion, not later activity. See `reports/growth_memo.md` for the full memo.

## Growth memo (summary)

Full memo: [reports/growth_memo.md](reports/growth_memo.md)

- **Result:** group B converted at 13.81% against 10.46% for group A, a lift of 3.34 percentage points (32.0%). The chi-square test gives p = 0.0061, and the 95% confidence interval is 1.01 to 5.67 points.
- **Impact:** about 25 more converted users a month, from about 750 signups a month (between 8 and 43).
- **Recommendation:** roll out the simplified sign-up screen to all new users, then track what converted users do in their first 30 days.
- **Caveats:** the real gain could be as small as 1 point. Only sign-up conversion was measured. 31.1% of transactions are dated before signup and were left out of the KPIs.

## Data quality finding

3,737 of 12,000 transactions (31.1%) are dated before the user's signup date. They belong to 1,749 users. The raw table is kept unchanged. A view called `valid_transactions` keeps only the 8,263 transactions on or after signup, and all KPIs, RFM and cohort results use it.

## Tables

The database `pesapap.db` is built by the notebook from the three CSV files.

| Table | Description | Primary key | Foreign key |
|---|---|---|---|
| `users` | One row per user: signup date, county, acquisition channel (3,000 rows) | `user_id` | none |
| `transactions` | One row per payment: date, product, amount in KES (12,000 rows) | `txn_id` | `user_id` references `users(user_id)` |
| `experiment` | One row per user: experiment group (A or B) and whether they converted (3,000 rows) | `user_id` | `user_id` references `users(user_id)` |

View: `valid_transactions` = transactions dated on or after the user's signup date (8,263 rows).

## How to run

1. Install the libraries:

   ```
   pip install -r requirements.txt
   ```

2. Create the data files (users.csv, transactions.csv, experiment.csv):

   ```
   python generate_data.py
   ```

3. Open `pesapap_analysis.ipynb` and run it from top to bottom (Restart and Run All). It builds `pesapap.db` and runs every query in `sql/queries.sql` with `pd.read_sql`.

The database and the generated CSV files are not committed. They are created again by the steps above.

## Files

- `generate_data.py`: the PesaPap data generator (seed 77)
- `sql/queries.sql`: the validation query and questions a to h, each with a comment stating the business question
- `pesapap_analysis.ipynb`: database build, SQL results, KPI scorecard with metric dictionary, RFM segments, cohort retention, and the experiment analysis
- `reports/growth_memo.md`: one-page memo (Result, Impact, Recommendation, Caveats)
- `requirements.txt`: Python libraries used
- `.gitignore`: excludes `*.db` and the generated CSV files
