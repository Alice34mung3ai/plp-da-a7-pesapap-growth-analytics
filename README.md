# PesaPap Growth Analytics (`plp-da-a7-pesapap-growth-analytics`)

## Project Summary
End-to-end growth analytics evaluation for **PesaPap**, a Kenyan digital-payments start-up. This repository validates raw user, transaction, and experiment logs, establishes a SQL-backed KPI scorecard, analyzes user engagement via RFM segmentation and cohort retention, and evaluates an A/B test on a simplified onboarding flow.

## Database Schema

| Table | Primary Key | Foreign Keys | Description |
| :--- | :--- | :--- | :--- |
| `users` | `user_id` | None | Registered user profiles (`user_id`, `signup_date`, `county`, `acquisition_channel`). |
| `transactions` | `txn_id` | `user_id` $\rightarrow$ `users.user_id` | Payment transactions (`txn_id`, `user_id`, `txn_date`, `product`, `amount` in KES). |
| `experiment` | `user_id` | `user_id` $\rightarrow$ `users.user_id` | Onboarding A/B test assignment (`A` = Control, `B` = Simplified UI) and `converted` flag (`0`/`1`). |

## How to Run
1. **Install dependencies:**
   ```bash
   pip install -r requirements.txt
   ```
2. **Generate synthetic datasets (`seed = 77`):**
   ```bash
   python generate_data.py
   ```
3. **Run the analysis notebook:**
   Open `pesapap_analysis.ipynb` in Jupyter or VS Code and select **Restart & Run All** to build `pesapap.db`, execute `sql/queries.sql`, and render all scorecards and statistical tests.

## Headline Recommendation
**Roll out the simplified onboarding screen (Group B) to 100% of new users.** Group B increased onboarding conversion from **10.46%** to **13.81%** (**+3.34 percentage points** / **+31.96% relative lift**, $\chi^2 = 7.82, p = 0.0052$, 95% CI: `[+1.01%, +5.67%]`), while engineering audits upstream logging to resolve the **31.14%** pre-signup transaction timestamp anomaly.
