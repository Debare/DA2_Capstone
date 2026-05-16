# R/00-clean.R
# ---------------------------------------------------------------------------
# Bvndle — raw-to-clean pipeline for the DA II Capstone.
#
# Reads:
#   data/raw/user_details_2.csv       (161,088 sign-ups; demographics)
#   data/raw/user_coins_dets_2.csv    (122,861 activated users; coin activity
#                                      INCLUDING event-count columns)
#
# Note on superseded extract:
#   data/raw/user_coins_details.csv was the FIRST coin pull from Bvndle's data
#   team. It is retained in data/raw/ for the audit trail but is NOT read by
#   this script. The second pull (user_coins_dets_2.csv) added credit_count
#   and debit_count columns AND re-fetched the underlying numbers; treating it
#   as canonical avoids mixing two snapshots.
#
# Writes:
#   data/clean/bvndle_users_anon.csv  (161,088 × 24)
#
# Run from the project root in RStudio:
#   source("R/00-clean.R")
# ---------------------------------------------------------------------------

suppressPackageStartupMessages({
  library(tidyverse)
  library(janitor)
  library(here)
})

# Date Bvndle pulled the (canonical) extract — used as the reference for
# "days since" calculations.
EXTRACT_DATE <- as.Date("2026-05-12")

# ---------------------------------------------------------------------------
# Load
# ---------------------------------------------------------------------------
u <- read_csv(
  here("data", "raw", "user_details_2.csv"),
  col_types = cols(
    user_id       = col_character(),
    signup_date   = col_character(),    # parsed below to handle mm/dd/yyyy
    tier          = col_character(),
    signup_source = col_character(),
    partner_brand = col_character()
  )
)

c_ <- read_csv(
  here("data", "raw", "user_coins_dets_2.csv"),
  col_types = cols(
    user_id               = col_character(),
    total_coins_credited  = col_double(),
    total_coins_debited   = col_double(),
    total_coins_cashedout = col_double(),
    credit_count          = col_double(),
    debit_count           = col_double(),
    wallet_balance        = col_double(),
    latest_activity_date  = col_character(),
    has_redeemed          = col_integer()
  )
)

# ---------------------------------------------------------------------------
# Standardise the user table
# ---------------------------------------------------------------------------
u <- u |>
  mutate(
    tier = if_else(is.na(tier), "No_Tier",
                   str_replace_all(str_replace(tier, "^Bvndle ", ""), " ", "_")),
    signup_source = replace_na(signup_source, "Unknown"),
    partner_brand = recode(partner_brand,
                           "Partner A"                 = "Partner_A",
                           "Partner B"                 = "Partner_B",
                           "Partner C"                 = "Partner_C",
                           "Not onboarded by Partner"  = "Not_Onboarded"),
    signup_date = as.Date(signup_date, format = "%m/%d/%Y")
  )

# ---------------------------------------------------------------------------
# Standardise the coins table
# ---------------------------------------------------------------------------
c_ <- c_ |>
  rename(
    coins_earned     = total_coins_credited,
    coins_debited    = total_coins_debited,   # debited INCLUDES cashedout
    coins_cashedout  = total_coins_cashedout,
    coins_balance    = wallet_balance,
    last_active_date = latest_activity_date
  ) |>
  mutate(last_active_date = as.Date(last_active_date, format = "%m/%d/%Y"))

# ---------------------------------------------------------------------------
# Join (left): keep all 161,088 sign-ups; non-activated users keep NA coin fields
# ---------------------------------------------------------------------------
bv <- u |>
  left_join(c_, by = "user_id") |>
  mutate(
    # activation flag
    is_activated = !is.na(coins_earned),

    # merchant spend = debited - cashedout (per Bvndle data team clarification)
    coins_to_merchant = coalesce(coins_debited, 0) - coalesce(coins_cashedout, 0),

    # rates (NA when denominator is zero)
    redemption_rate          = if_else(coins_earned  > 0, coins_to_merchant / coins_earned,  NA_real_),
    cashout_rate             = if_else(coins_earned  > 0, coins_cashedout    / coins_earned,  NA_real_),
    merchant_share_of_debit  = if_else(coins_debited > 0, coins_to_merchant / coins_debited, NA_real_),

    # NEW: average coin value per event — proxies for "size of a typical action"
    coins_per_credit_event   = if_else(credit_count > 0, coins_earned   / credit_count, NA_real_),
    coins_per_debit_event    = if_else(debit_count  > 0, coins_debited  / debit_count,  NA_real_),

    # time features
    days_since_signup      = as.integer(EXTRACT_DATE - signup_date),
    days_since_last_active = as.integer(EXTRACT_DATE - last_active_date),

    # binary helpers for modelling
    has_tier     = as.integer(tier != "No_Tier"),
    is_partner_a = as.integer(partner_brand == "Partner_A"),

    # non-activated users cannot have redeemed
    has_redeemed = coalesce(has_redeemed, 0L)
  ) |>
  select(
    user_id,
    signup_date,
    tier, has_tier,
    signup_source,
    partner_brand, is_partner_a,
    is_activated,
    coins_earned, coins_debited, coins_cashedout, coins_to_merchant, coins_balance,
    credit_count, debit_count,
    coins_per_credit_event, coins_per_debit_event,
    redemption_rate, cashout_rate, merchant_share_of_debit,
    last_active_date,
    days_since_signup, days_since_last_active,
    has_redeemed
  )

# ---------------------------------------------------------------------------
# Write
# ---------------------------------------------------------------------------
out_path <- here("data", "clean", "bvndle_users_anon.csv")
write_csv(bv, out_path)

# ---------------------------------------------------------------------------
# Console summary
# ---------------------------------------------------------------------------
cat("\nWrote:", out_path, "\n")
cat("Rows:", nrow(bv), "   Cols:", ncol(bv), "\n\n")

cat("--- tier distribution ---\n");            print(bv |> count(tier, sort = TRUE))
cat("\n--- partner_brand distribution ---\n"); print(bv |> count(partner_brand, sort = TRUE))
cat("\n--- signup_source distribution ---\n"); print(bv |> count(signup_source, sort = TRUE))

cat("\n--- has_redeemed × is_activated ---\n")
print(bv |> tabyl(is_activated, has_redeemed) |> adorn_totals(c("row", "col")))

cat("\n--- credit_count / debit_count summary (activated users) ---\n")
print(bv |> filter(is_activated) |>
        summarise(across(c(credit_count, debit_count),
                         list(median = ~ median(.x, na.rm = TRUE),
                              p95    = ~ quantile(.x, 0.95, na.rm = TRUE),
                              max    = ~ max(.x, na.rm = TRUE)))))

invisible(bv)
