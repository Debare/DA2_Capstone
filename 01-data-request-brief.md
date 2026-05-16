# Bvndle — Data Request Brief

**From:** Shakiru Muraina (consultant)
**To:** Bvndle Data Team
**Cc:** Ikechukwu Nwaguru (Acting MD)
**Date:** 11 May 2026
**Status:** Approved by Acting MD on 10 May 2026
**Purpose:** Anonymised user-level extract for an LBS Data Analytics II academic submission. The extract supports a logistic-regression study of which user characteristics predict redemption versus cash-out — directly relevant to the 2026 habit-loop thesis we have been working on.

---

## 1. Scope

A single CSV containing **one row per Bvndle user**, drawn from the population of accounts created between **Bvndle inception (Nov 2023) and 30 April 2026**.

| Item | Spec |
|------|------|
| Granularity | One row per user |
| Sample size | **3,000–5,000 users**, drawn at random, **stratified by tier** so each of Starter / Fast Lane / Fire Mode / VIP / Inner Circle is represented in proportion to the live user base |
| Time window | Account creation Nov 2023 → 30 April 2026 |
| Format | UTF-8 CSV, `,` delimiter, `\n` line endings, header row |
| Filename | `bvndle_users_anon_YYYYMMDD.csv` |
| Delivery | Encrypted email to murainashakiru@gmail.com or shared drive link with view+download |
| Turnaround requested | By end of day **11 May 2026** if possible; otherwise by close of business **12 May 2026** |

If a stratified pull is operationally heavy, a simple random sample of 5,000 users is acceptable — flag the change in the email so I can document it in the submission's data-provenance section.

## 2. Required Fields

Please pull the following columns. Type, definition, and worked example are given so the data team can map this directly onto the production schema.

| # | Field | Type | Definition | Example |
|---|-------|------|------------|---------|
| 1 | `user_id` | string (anonymised) | **Internal Bvndle user id replaced before export.** Use the format `U00001`, `U00002` … `U05000` in pull order. The crosswalk between original id and anonymised id should not be included in the CSV — keep it on a separate file the data team retains internally. | `U00042` |
| 2 | `signup_date` | date (YYYY-MM-DD) | Account creation date | `2024-08-12` |
| 3 | `tier` | string | One of: `Starter`, `Fast Lane`, `Fire Mode`, `VIP`, `Inner Circle`. Use the user's **current** tier as of the extract date. | `Fast Lane` |
| 4 | `signup_channel` | string | One of: `App`, `Card`, `BRF`, `Partner_Referral`, `Other`. Map any subcategories into one of these five buckets — if there is a richer field internally please include it as a sixth field `signup_channel_detail`. | `BRF` |
| 5 | `partner_brand` | string | If the user was acquired via or is bonded to a named partner brand, give the partner name. Otherwise `None`. **Mask before export** as `Partner_A … Partner_K` and supply the crosswalk in a separate file. | `Partner_C` |
| 6 | `missions_completed` | integer | Lifetime count of missions completed | `17` |
| 7 | `coins_earned` | integer | Lifetime sum of coins credited to the user | `4,250` |
| 8 | `coins_redeemed` | integer | Lifetime sum of coins spent at merchants | `800` |
| 9 | `coins_cashed_out` | integer | Lifetime sum of coins converted to naira | `2,200` |
| 10 | `coins_balance` | integer | Current spendable balance as of extract date | `1,250` |
| 11 | `last_active_date` | date | Most recent activity date (any event) | `2026-04-28` |
| 12 | `has_redeemed` | integer (0/1) | `1` if `coins_redeemed > 0`, else `0`. Derived field — please include rather than ask me to compute. | `1` |

If field 5 (`partner_brand`) cannot be supplied without revealing commercially sensitive partnerships, replacing the value with `None` for all users is acceptable; the analysis will lose one explanatory variable but remains valid.

If field 11 (`last_active_date`) is non-trivial to compute, an `is_active_30d` boolean (active in the trailing 30 days as of extract date) is an acceptable substitute.

## 3. Anonymisation & Confidentiality

- **No raw `user_id`, no email, no phone number, no national identifier.** The CSV must be free of every PII column. Anonymisation must happen *before* the CSV is sent.
- **Partner brand masked** as above.
- **No financial figures Bvndle treats as confidential** beyond what is implied by per-user coin counts.
- The CSV will live in a private GitHub repository accessible only to me and to the LBS examiner who reviews this submission. No raw row-level data will be published on RPubs. Only aggregate statistics, hypothesis tests, the correlation matrix, and the regression coefficients will appear in the public document.
- I will share the published RPubs URL with the Acting MD before final submission so any concern can be addressed.

## 4. Sampling Justification (for our records)

A stratified random sample of 3,000–5,000 users:

- comfortably exceeds the 100-row floor specified in the LBS assessment brief;
- gives statistical power well above the threshold for the planned ANOVA, chi-square, and logistic-regression tests at α = 0.05;
- is small enough that the data pull does not strain the production database; and
- preserves tier representation so the regression's tier coefficients are identifiable even for the smaller VIP and Inner Circle strata.

## 5. Questions for the Data Team

1. Is stratified sampling by tier supported in the current extract pipeline, or should we default to a simple random sample of 5,000?
2. Are `coins_redeemed` and `coins_cashed_out` mutually exclusive in the production schema, or does the same coin event sometimes fall into both?
3. Does `coins_balance` already net out expired or burned coins, or is the *gross* current balance what's stored?
4. Is there a `signup_channel_detail` field richer than the five-bucket roll-up that we could include as a bonus column?
5. Is `partner_brand` populated for all acquired users, or only for a subset?

## 6. Deliverables Back to Me

- The anonymised CSV (filename above)
- A one-paragraph email confirming: time window pulled, sampling approach used, any field substitutions, the data-team contact who pulled it (for the academic-integrity audit trail)
- A note on any deviations from this brief

---

**Contact for clarifications:** Shakiru Muraina — murainashakiru@gmail.com
