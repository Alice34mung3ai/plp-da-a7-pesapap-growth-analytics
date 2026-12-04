# PesaPap Growth Analytics & Onboarding Experiment Memo

**To:** Head of Growth, PesaPap  
**From:** Data Analytics Team  
**Date:** December 2026  

## Result
The simplified onboarding screen (**Group B**) increased sign-up conversion from **10.46%** (151/1,443 in Group A) to **13.81%** (215/1,557 in Group B). This represents an **absolute lift of +3.34 percentage points** (**+31.96% relative lift**). A Pearson chi-square test confirms the difference is statistically significant ($\chi^2 = 7.82, p = 0.0052$, 95% CI for absolute lift: **[+1.01%, +5.67%]**).

## Impact
Across PesaPap's 3,000-user cohort, rolling out Group B's onboarding flow to 100% of traffic would generate roughly **100 additional converted users per 3,000 signups** (~33 incremental conversions per 1,000 signups). Based on valid post-signup transaction behavior, these incremental converted users expand active transacting volume across core products led by **Send Money** and **Airtime**.

## Recommendation
**Ship the simplified onboarding screen (Group B) to 100% of new users**, while instrumenting downstream activation tracking (first valid transaction within 7 days) during rollout to verify that higher top-of-funnel conversion translates into sustained payment volume.

## Caveats
1. **Pre-Signup Transaction Anomalies:** Data validation revealed that **3,737 of 12,000 transactions (31.14%)** across 1,749 users carried timestamps prior to their recorded `signup_date`. All KPI, RFM, and cohort analyses excluded these invalid records; engineering should audit timestamp logging in production.
2. **Slight Sample Ratio Mismatch (SRM):** Group B received 1,557 users vs. 1,443 in Group A (51.9% vs. 48.1%, binomial $p = 0.039$). While covariate balance across counties and channels holds, randomization assignment should be verified.
3. **Downstream Quality:** The experiment tracked initial onboarding conversion (`converted`), not long-term retention or fraud/KYC drop-off; monitor 30-day retention post-launch.
