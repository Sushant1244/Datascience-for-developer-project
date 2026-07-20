# ============================================================
# generate_clean_csvs.R
# Generates all cleaned CSV files into the Clean_code/ folder
# Comparative Property Investment: Norfolk vs Suffolk
# ============================================================
library(DBI)
library(RSQLite)
library(dplyr)
library(readr)
library(tidyr)

BASE       <- "/Users/sumitshah/Developer/Assigment task"
OUT        <- file.path(BASE, "Clean_code")
SCHOOL_OUT <- file.path(OUT, "school")
dir.create(OUT,        showWarnings = FALSE, recursive = TRUE)
dir.create(SCHOOL_OUT, showWarnings = FALSE, recursive = TRUE)

con <- dbConnect(SQLite(), file.path(BASE, "property_investment.db"))

cat("\n╔═══════════════════════════════════════════════════════╗\n")
cat("║     GENERATING ALL CLEANED CSV FILES                  ║\n")
cat("╚═══════════════════════════════════════════════════════╝\n\n")

# ─── target towns ────────────────────────────────────────────
target_towns <- c("NORWICH","KING'S LYNN","GREAT YARMOUTH","DEREHAM",
                  "THETFORD","WYMONDHAM","IPSWICH","BURY ST EDMUNDS",
                  "LOWESTOFT","FELIXSTOWE","HAVERHILL","SUDBURY")

# ════════════════════════════════════════════════════════════
cat("[1/10] broadband_cleaned.csv — town-level broadband averages\n")
# ════════════════════════════════════════════════════════════
broadband_cleaned <- dbGetQuery(con, "
  SELECT t.town_name, d.district_name, c.county_name,
         ROUND(AVG(bp.avg_download_speed), 2) AS avg_download_speed,
         ROUND(AVG(bp.max_download_speed), 2) AS max_download_speed,
         ROUND(AVG(bp.median_download_speed), 2) AS median_download_speed,
         ROUND(AVG(bp.avg_upload_speed), 2)    AS avg_upload_speed,
         COUNT(bp.postcode)                     AS postcode_count
  FROM broadband_performance bp
  JOIN postcodes p  ON bp.postcode     = p.postcode
  JOIN towns t      ON p.town_id       = t.town_id
  JOIN districts d  ON t.district_id   = d.district_id
  JOIN counties c   ON d.county_id     = c.county_id
  GROUP BY t.town_name, d.district_name, c.county_name
  ORDER BY c.county_name, d.district_name, t.town_name
") %>% filter(!is.na(avg_download_speed))
write_csv(broadband_cleaned, file.path(OUT, "broadband_cleaned.csv"))
cat("  ✓ broadband_cleaned.csv —", nrow(broadband_cleaned), "rows\n\n")

# ════════════════════════════════════════════════════════════
cat("[2/10] broadband_postcode_cleaned.csv — postcode-level broadband\n")
# ════════════════════════════════════════════════════════════
broadband_postcode_cleaned <- dbGetQuery(con, "
  SELECT p.postcode_display AS postcode, t.town_name,
         d.district_name, c.county_name,
         bp.avg_download_speed, bp.max_download_speed,
         bp.median_download_speed, bp.avg_upload_speed,
         bc.sfbb_availability_pct  AS sfbb_pct,
         bc.ufbb_availability_pct  AS ufbb_pct,
         bc.fttp_availability_pct  AS gigabit_pct
  FROM broadband_performance bp
  LEFT JOIN broadband_coverage bc ON bp.postcode = bc.postcode
  JOIN postcodes p  ON bp.postcode   = p.postcode
  JOIN towns t      ON p.town_id     = t.town_id
  JOIN districts d  ON t.district_id = d.district_id
  JOIN counties c   ON d.county_id   = c.county_id
  ORDER BY c.county_name, t.town_name
") %>% filter(!is.na(avg_download_speed))
write_csv(broadband_postcode_cleaned, file.path(OUT, "broadband_postcode_cleaned.csv"))
cat("  ✓ broadband_postcode_cleaned.csv —", nrow(broadband_postcode_cleaned), "rows\n\n")

# ════════════════════════════════════════════════════════════
cat("[3/10] crime_cleaned.csv — all crime records with district info\n")
# ════════════════════════════════════════════════════════════
crime_cleaned <- dbGetQuery(con, "
  SELECT cr.crime_id, cr.month, cr.crime_type, cr.last_outcome,
         l.lsoa_code, l.lsoa_name,
         d.district_name, c.county_name
  FROM crimes cr
  JOIN lsoas l     ON cr.lsoa_code  = l.lsoa_code
  JOIN districts d ON l.district_id = d.district_id
  JOIN counties c  ON d.county_id   = c.county_id
  ORDER BY cr.month, c.county_name
")
write_csv(crime_cleaned, file.path(OUT, "crime_cleaned.csv"))
cat("  ✓ crime_cleaned.csv —", format(nrow(crime_cleaned), big.mark=","), "rows\n\n")

# ════════════════════════════════════════════════════════════
cat("[4/10] crime_annual_cleaned.csv — annual crime counts by district & type\n")
# ════════════════════════════════════════════════════════════
crime_annual_cleaned <- crime_cleaned %>%
  mutate(year = as.integer(substr(month, 1, 4))) %>%
  group_by(county_name, district_name, year, crime_type) %>%
  summarise(crime_count = n(), .groups = "drop") %>%
  arrange(county_name, district_name, year, crime_type)
write_csv(crime_annual_cleaned, file.path(OUT, "crime_annual_cleaned.csv"))
cat("  ✓ crime_annual_cleaned.csv —", nrow(crime_annual_cleaned), "rows\n\n")

# ════════════════════════════════════════════════════════════
cat("[5/10] crime_town_cleaned.csv — crime counts mapped to target towns\n")
# ════════════════════════════════════════════════════════════
crime_town_cleaned <- dbGetQuery(con, "
  SELECT t.town_name, d.district_name, c.county_name,
         cr.crime_type,
         CAST(SUBSTR(cr.month,1,4) AS INTEGER) AS year,
         COUNT(*) AS crime_count
  FROM crimes cr
  JOIN lsoas l     ON cr.lsoa_code  = l.lsoa_code
  JOIN postcodes p ON l.lsoa_code   = p.lsoa_code
  JOIN towns t     ON p.town_id     = t.town_id
  JOIN districts d ON t.district_id = d.district_id
  JOIN counties c  ON d.county_id   = c.county_id
  GROUP BY t.town_name, d.district_name, c.county_name, cr.crime_type, year
  ORDER BY c.county_name, t.town_name, year, cr.crime_type
")
write_csv(crime_town_cleaned, file.path(OUT, "crime_town_cleaned.csv"))
cat("  ✓ crime_town_cleaned.csv —", nrow(crime_town_cleaned), "rows\n\n")

# ════════════════════════════════════════════════════════════
cat("[6/10] house_prices_cleaned.csv — all transactions 2021-2025\n")
# ════════════════════════════════════════════════════════════
house_prices_cleaned <- dbGetQuery(con, "
  SELECT hp.transaction_id, hp.price, hp.year, hp.transfer_date,
         hp.property_type, hp.old_new, hp.duration,
         t.town_name, d.district_name, c.county_name
  FROM house_prices hp
  JOIN postcodes p ON hp.postcode   = p.postcode
  JOIN towns t     ON p.town_id     = t.town_id
  JOIN districts d ON t.district_id = d.district_id
  JOIN counties c  ON d.county_id   = c.county_id
  ORDER BY hp.year, c.county_name, t.town_name
")
write_csv(house_prices_cleaned, file.path(OUT, "house_prices_cleaned.csv"))
cat("  ✓ house_prices_cleaned.csv —", format(nrow(house_prices_cleaned), big.mark=","), "rows\n\n")

# ════════════════════════════════════════════════════════════
cat("[7/10] house_prices_monthly.csv — monthly averages by town\n")
# ════════════════════════════════════════════════════════════
house_prices_monthly <- house_prices_cleaned %>%
  mutate(month = as.integer(substr(transfer_date, 6, 7))) %>%
  group_by(county_name, district_name, town_name, year, month) %>%
  summarise(
    avg_price         = round(mean(price, na.rm = TRUE), 2),
    median_price      = round(median(price, na.rm = TRUE), 2),
    transaction_count = n(),
    .groups = "drop"
  ) %>%
  arrange(county_name, town_name, year, month)
write_csv(house_prices_monthly, file.path(OUT, "house_prices_monthly.csv"))
cat("  ✓ house_prices_monthly.csv —", nrow(house_prices_monthly), "rows\n\n")

# ════════════════════════════════════════════════════════════
cat("[8/10] population_cleaned.csv — LSOA population with district info\n")
# ════════════════════════════════════════════════════════════
population_cleaned <- dbGetQuery(con, "
  SELECT lp.lsoa_code, l.lsoa_name,
         d.district_name, c.county_name,
         lp.population_2021
  FROM lsoa_populations lp
  JOIN lsoas l     ON lp.lsoa_code  = l.lsoa_code
  JOIN districts d ON l.district_id = d.district_id
  JOIN counties c  ON d.county_id   = c.county_id
  ORDER BY c.county_name, d.district_name
")
# Add district-level totals
district_totals <- population_cleaned %>%
  group_by(county_name, district_name) %>%
  summarise(district_population = sum(population_2021, na.rm=TRUE), .groups="drop")
population_cleaned <- population_cleaned %>%
  left_join(district_totals, by = c("county_name","district_name"))
write_csv(population_cleaned, file.path(OUT, "population_cleaned.csv"))
cat("  ✓ population_cleaned.csv —", nrow(population_cleaned), "rows\n\n")

# ════════════════════════════════════════════════════════════
cat("[9/10] school/ folder — school attainment CSVs by year\n")
# ════════════════════════════════════════════════════════════
school_all <- dbGetQuery(con, "
  SELECT sa.urn, sa.academic_year, sa.attainment_8_score,
         s.postcode, t.town_name, d.district_name, c.county_name
  FROM school_attainments sa
  JOIN schools s   ON sa.urn        = s.urn
  JOIN postcodes p ON s.postcode    = p.postcode
  JOIN towns t     ON p.town_id     = t.town_id
  JOIN districts d ON t.district_id = d.district_id
  JOIN counties c  ON d.county_id   = c.county_id
  ORDER BY sa.academic_year, c.county_name, t.town_name
")
# Save one CSV per academic year
for (yr in sort(unique(school_all$academic_year))) {
  yr_clean  <- gsub("/", "-", yr)
  yr_data   <- school_all %>% filter(academic_year == yr)
  fname     <- paste0("school_", yr_clean, "_cleaned.csv")
  write_csv(yr_data, file.path(SCHOOL_OUT, fname))
  cat("  ✓ school/", fname, "—", nrow(yr_data), "rows\n")
}
# Also save a combined school file
write_csv(school_all, file.path(OUT, "school_cleaned.csv"))
cat("  ✓ school_cleaned.csv (all years) —", nrow(school_all), "rows\n\n")

# ════════════════════════════════════════════════════════════
cat("[10/10] recommendation CSVs — full scores, top 10, top 3\n")
# ════════════════════════════════════════════════════════════
rec_raw <- read_csv(file.path(BASE, "output_plots", "recommendation_results.csv"),
                    show_col_types = FALSE)

# Full scores with all metrics — rename columns clearly
recommendation_full_scores <- rec_raw %>%
  rename(
    town        = town_name,
    district    = district_name,
    county      = county_name,
    house_price = avg_price,
    bb_speed_mbps = avg_speed,
    annual_crime_rate_per10k = crime_rate,
    drug_crimes   = total_drug,
    robbery_crimes = total_robbery,
    vehicle_crimes = total_vehicle,
    total_crimes  = total_crimes,
    avg_attainment_8 = avg_attainment
  ) %>%
  # Recalculate all normalised scores (1-10 scale)
  mutate(
    house_price_score = round(10 - ((house_price - min(house_price, na.rm=TRUE)) /
                                    (max(house_price, na.rm=TRUE) - min(house_price, na.rm=TRUE)) * 9), 2),
    internet_speed_score = round(1 + ((bb_speed_mbps - min(bb_speed_mbps, na.rm=TRUE)) /
                                       (max(bb_speed_mbps, na.rm=TRUE) - min(bb_speed_mbps, na.rm=TRUE)) * 9), 2),
    crime_score = round(10 - ((total_crimes - min(total_crimes, na.rm=TRUE)) /
                               (max(total_crimes, na.rm=TRUE) - min(total_crimes, na.rm=TRUE)) * 9), 2),
    school_score = round(1 + ((avg_attainment_8 - min(avg_attainment_8, na.rm=TRUE)) /
                               (max(avg_attainment_8, na.rm=TRUE) - min(avg_attainment_8, na.rm=TRUE)) * 9), 2),
    overall_score = round((house_price_score * 0.40) +
                           (internet_speed_score * 0.30) +
                           (crime_score * 0.30), 2)
  ) %>%
  arrange(desc(overall_score)) %>%
  mutate(rank = row_number()) %>%
  select(rank, town, district, county, house_price, house_price_score,
         bb_speed_mbps, internet_speed_score,
         annual_crime_rate_per10k, drug_crimes, robbery_crimes, vehicle_crimes,
         total_crimes, crime_score,
         avg_attainment_8, school_score, overall_score)

write_csv(recommendation_full_scores, file.path(OUT, "recommendation_full_scores.csv"))
cat("  ✓ recommendation_full_scores.csv —", nrow(recommendation_full_scores), "towns\n")

recommendation_top10 <- recommendation_full_scores %>% head(10)
write_csv(recommendation_top10, file.path(OUT, "recommendation_top10.csv"))
cat("  ✓ recommendation_top10.csv — top 10 towns\n")

recommendation_top3 <- recommendation_full_scores %>% head(3)
write_csv(recommendation_top3, file.path(OUT, "recommendation_top3.csv"))
cat("  ✓ recommendation_top3.csv — top 3 towns\n\n")

# ════════════════════════════════════════════════════════════
cat("[BONUS] merged_dataset.csv — all metrics combined per town\n")
# ════════════════════════════════════════════════════════════
# House prices 2025 per town
hp_town <- dbGetQuery(con, "
  SELECT t.town_name, d.district_name, c.county_name,
         ROUND(AVG(hp.price),2) AS avg_house_price_2025,
         COUNT(*)               AS transactions_2025
  FROM house_prices hp
  JOIN postcodes p ON hp.postcode   = p.postcode
  JOIN towns t     ON p.town_id     = t.town_id
  JOIN districts d ON t.district_id = d.district_id
  JOIN counties c  ON d.county_id   = c.county_id
  WHERE hp.year = 2025
  GROUP BY t.town_name
")

# Broadband per town
bb_town <- broadband_cleaned %>%
  select(town_name, avg_download_speed, max_download_speed)

# Crime per town (total across all years)
crime_tot <- crime_town_cleaned %>%
  group_by(town_name) %>%
  summarise(total_crimes = sum(crime_count, na.rm=TRUE), .groups="drop")

# School per town (latest year)
school_town <- school_all %>%
  filter(academic_year == "2024-2025") %>%
  group_by(town_name) %>%
  summarise(avg_attainment_8 = round(mean(attainment_8_score, na.rm=TRUE), 2), .groups="drop")

# Population per town (via LSOA)
pop_town <- dbGetQuery(con, "
  SELECT t.town_name, SUM(lp.population_2021) AS town_population
  FROM lsoa_populations lp
  JOIN lsoas l     ON lp.lsoa_code  = l.lsoa_code
  JOIN postcodes p ON l.lsoa_code   = p.lsoa_code
  JOIN towns t     ON p.town_id     = t.town_id
  GROUP BY t.town_name
")

# Merge everything
merged_dataset <- hp_town %>%
  left_join(bb_town,    by = "town_name") %>%
  left_join(crime_tot,  by = "town_name") %>%
  left_join(school_town,by = "town_name") %>%
  left_join(pop_town,   by = "town_name") %>%
  mutate(
    crime_rate_per10k = round((total_crimes / town_population) * 10000, 2)
  ) %>%
  arrange(county_name, district_name, town_name)

write_csv(merged_dataset, file.path(OUT, "merged_dataset.csv"))
cat("  ✓ merged_dataset.csv —", nrow(merged_dataset), "towns\n\n")

# ════════════════════════════════════════════════════════════
dbDisconnect(con)
cat("╔═══════════════════════════════════════════════════════╗\n")
cat("║       ✅ ALL CLEAN CSVs GENERATED!                    ║\n")
cat("╚═══════════════════════════════════════════════════════╝\n\n")
cat("📁 Location:", OUT, "\n\n")
cat("  broadband_cleaned.csv\n")
cat("  broadband_postcode_cleaned.csv\n")
cat("  crime_cleaned.csv\n")
cat("  crime_annual_cleaned.csv\n")
cat("  crime_town_cleaned.csv\n")
cat("  house_prices_cleaned.csv\n")
cat("  house_prices_monthly.csv\n")
cat("  population_cleaned.csv\n")
cat("  school_cleaned.csv\n")
cat("  school/ (per-year CSVs)\n")
cat("  recommendation_full_scores.csv\n")
cat("  recommendation_top10.csv\n")
cat("  recommendation_top3.csv\n")
cat("  merged_dataset.csv\n\n")
