# ============================================================
# clean_data.R
# Step 2 of the Pipeline: Load raw RDS files produced by
# import_data.R, clean and standardise each dataset, and
# save clean CSVs to cleaned_data/ for use by EDA scripts
# Comparative Property Investment: Norfolk vs Suffolk
# ============================================================
library(tidyverse)
library(stringr)

BASE         <- "/Users/sumitshah/Developer/Assigment task"   # ← Project folder path
cleaned_path <- file.path(BASE, "cleaned_data")

cat("\n╔═══════════════════════════════════════════════════════╗\n")
cat("║         CLEAN DATA — DATA STANDARDISATION             ║\n")
cat("╚═══════════════════════════════════════════════════════╝\n\n")

# ─── Helper: suppress-to-NA coercion ────────────────────────
supp_to_na <- function(x) suppressWarnings(as.numeric(x))

# ─── Target Norfolk/Suffolk districts ───────────────────────
target_districts <- c(
  "Norwich", "Breckland", "Broadland", "Great Yarmouth",
  "King's Lynn and West Norfolk", "North Norfolk", "South Norfolk",
  "Ipswich", "East Suffolk", "West Suffolk", "Mid Suffolk", "Babergh"
)

# ─── Helper: clean postcode ──────────────────────────────────
clean_postcode <- function(x) str_trim(str_to_upper(gsub("\\s+", "", x)))

# ─── Check cleaned_data folder ──────────────────────────────
if (!dir.exists(cleaned_path)) {
  stop("cleaned_data/ folder not found. Run import_data.R first.")
}
cat("✓ cleaned_data/ folder found\n\n")

# ============================================================
# A1. Clean House Price Data
# The Land Registry Price Paid CSV has NO header row.
# Columns are positional (16 columns per record):
#   1=TransactionID  2=Price       3=DateOfTransfer  4=Postcode
#   5=PropertyType   6=OldNew      7=Duration        8=PAON
#   9=SAON           10=Street     11=Locality       12=Town/City
#   13=District      14=County     15=PPDCategory    16=RecordStatus
# ============================================================
cat("# A1. Cleaning House Price Data\n")
cat("────────────────────────────────────────────────────────\n")

raw_house <- readRDS(file.path(cleaned_path, "raw_house.rds"))
cat("  Raw rows  :", format(nrow(raw_house), big.mark = ","), "\n")
cat("  Num cols  :", ncol(raw_house), "\n")

# The CSV was read with first-row-as-header so col names are garbage.
# We know the structure: every 16 columns = one record set.
# Import_data.R reads ALL 5 year CSVs into one df — each CSV has 16 cols.
# Assign the correct 16 standard names by position.
LAND_REG_COLS <- c(
  "transaction_id","price","transfer_date","postcode",
  "property_type","old_new","duration","paon","saon",
  "street","locality","town","district","county",
  "ppd_category","record_status"
)

# If ncol is 16, assign directly; otherwise the CSVs were stacked correctly
if (ncol(raw_house) == 16) {
  names(raw_house) <- LAND_REG_COLS
} else {
  # Multiple CSVs may have been row-bound — each has 16 cols → total 16
  # Fallback: pick columns by position number from the actual names
  cat("  ⚠ Unexpected column count:", ncol(raw_house),
      "— trying positional rename\n")
  names(raw_house)[1:min(16, ncol(raw_house))] <-
    LAND_REG_COLS[1:min(16, ncol(raw_house))]
}

# Build house_clean with correct column names
house_clean <- raw_house %>%
  mutate(
    postcode = clean_postcode(postcode),
    price    = supp_to_na(price),
    year     = as.integer(str_sub(as.character(transfer_date), 1, 4)),
    month    = as.integer(str_sub(as.character(transfer_date), 6, 7)),
    town     = str_to_upper(str_trim(as.character(town)))
  ) %>%
  filter(!is.na(price), !is.na(year), price > 0, price < 5e6,
         !is.na(postcode), nchar(postcode) >= 5) %>%
  select(postcode, price, year, month, town,
         property_type, old_new, duration)

cat("  Cleaned rows:", format(nrow(house_clean), big.mark=","), "\n")
cat("  Year range  :", min(house_clean$year, na.rm=TRUE), "–",
                       max(house_clean$year, na.rm=TRUE), "\n")

# Yearly aggregation
hp_yearly <- house_clean %>%
  group_by(town, year) %>%
  summarise(avg_house_price    = mean(price, na.rm=TRUE),
            median_house_price = median(price, na.rm=TRUE),
            transaction_count  = n(), .groups="drop")
write_csv(hp_yearly, file.path(cleaned_path, "house_prices_yearly.csv"))

# Monthly aggregation
hp_monthly <- house_clean %>%
  group_by(town, year, month) %>%
  summarise(avg_house_price    = mean(price, na.rm=TRUE),
            median_house_price = median(price, na.rm=TRUE),
            transaction_count  = n(), .groups="drop")
write_csv(hp_monthly, file.path(cleaned_path, "house_prices_monthly.csv"))

cat(sprintf("  ✓ house_prices_yearly.csv:  %s rows\n", format(nrow(hp_yearly),  big.mark=",")))
cat(sprintf("  ✓ house_prices_monthly.csv: %s rows\n\n", format(nrow(hp_monthly), big.mark=",")))

# ============================================================
# B1. Clean Broadband Performance Data
# ============================================================
cat("# B1. Cleaning Broadband Performance Data\n")
cat("────────────────────────────────────────────────────────\n")

raw_bb <- readRDS(file.path(cleaned_path, "raw_broadband.rds"))
cat("  Raw rows:", format(nrow(raw_bb), big.mark = ","), "\n")

# Try to detect the postcode column (different files use different names)
pcd_col <- intersect(c("postcode", "Postcode", "postcode_space", "Postcode.Space"), names(raw_bb))[1]

# Load our valid postcode list to filter
if (file.exists(file.path(cleaned_path, "raw_postcodes.rds"))) {
  nfk_sfk_postcodes <- readRDS(file.path(cleaned_path, "raw_postcodes.rds")) %>%
    mutate(pcd_clean = clean_postcode(pcds)) %>%
    pull(pcd_clean)
} else {
  nfk_sfk_postcodes <- character(0)
  message("  ⚠ No postcode filter available — keeping all rows")
}

# B2. Clean fact_broadband_perf
cat("# B2. Cleaning fact_broadband_perf\n")
cat("────────────────────────────────────────────────────────\n")

fact_broadband_perf <- raw_bb %>%
  mutate(postcode = clean_postcode(.[[pcd_col]])) %>%
  filter(if (length(nfk_sfk_postcodes) > 0) postcode %in% nfk_sfk_postcodes else TRUE) %>%
  mutate(
    median_download_mbps = supp_to_na(`Median download speed (Mbit/s)`),
    avg_download_mbps    = supp_to_na(`Average download speed (Mbit/s)`),
    avg_upload_mbps      = supp_to_na(`Average upload speed (Mbit/s)`),
    min_download_mbps    = supp_to_na(`Minimum download speed (Mbit/s)`),
    max_download_mbps    = supp_to_na(`Maximum download speed (Mbit/s)`)
  ) %>%
  select(postcode, median_download_mbps, avg_download_mbps,
         avg_upload_mbps, min_download_mbps, max_download_mbps) %>%
  distinct(postcode, .keep_all = TRUE) %>%
  filter(!is.na(postcode))

write_csv(fact_broadband_perf, file.path(cleaned_path, "broadband_perf_cleaned.csv"))
cat(sprintf("  ✓ fact_broadband_perf: %s rows\n\n", format(nrow(fact_broadband_perf), big.mark = ",")))

# ============================================================
# C1. Clean Crime Data
# ============================================================
cat("# C1. Cleaning Crime Data\n")
cat("────────────────────────────────────────────────────────\n")

raw_crime <- readRDS(file.path(cleaned_path, "raw_crime.rds"))
cat("  Raw rows:", format(nrow(raw_crime), big.mark = ","), "\n")

# Standardise column names (Police UK CSVs use consistent headers)
crime_clean <- raw_crime %>%
  select(
    month          = Month,
    lsoa_code      = `LSOA code`,
    lsoa_name      = `LSOA name`,
    crime_type     = `Crime type`,
    last_outcome   = `Last outcome category`
  ) %>%
  filter(!is.na(lsoa_code), !is.na(crime_type)) %>%
  mutate(
    year  = as.integer(str_sub(month, 1, 4)),
    month = as.integer(str_sub(month, 6, 7))
  )

write_csv(crime_clean, file.path(cleaned_path, "crime_cleaned.csv"))
cat(sprintf("  ✓ crime_cleaned.csv: %s rows\n\n", format(nrow(crime_clean), big.mark = ",")))

# ============================================================
# D1. Clean School Attainment Data
# ============================================================
cat("# D1. Cleaning School Data\n")
cat("────────────────────────────────────────────────────────\n")

raw_school <- readRDS(file.path(cleaned_path, "raw_school.rds"))
cat("  Raw rows:", format(nrow(raw_school), big.mark = ","), "\n")
cat("  Columns :", paste(head(names(raw_school), 20), collapse = ", "), "...\n")

# Detect attainment column — it changes name across years
att8_col <- intersect(c("ATT8SCR", "ATT8SCR_FSM6CL", "P8MEA", "ATT8SCR_NFSM",
                         "ATTAINMENT8", "Att8Scr"), names(raw_school))[1]
urn_col  <- intersect(c("URN", "Urn"), names(raw_school))[1]
pcd_col2 <- intersect(c("POSTCODE", "Postcode", "postcode"), names(raw_school))[1]
town_col <- intersect(c("TOWN", "Town"), names(raw_school))[1]

school_clean <- raw_school %>%
  filter(!is.na(.[[urn_col]])) %>%
  mutate(
    urn              = as.character(.[[urn_col]]),
    postcode         = clean_postcode(.[[pcd_col2]]),
    town             = str_to_upper(str_trim(if (!is.null(town_col) && town_col %in% names(.)) .[[town_col]] else NA_character_)),
    attainment_8     = supp_to_na(if (!is.null(att8_col) && att8_col %in% names(.)) .[[att8_col]] else NA_real_),
    academic_year    = academic_year,
    county           = county
  ) %>%
  filter(!is.na(urn), !is.na(postcode)) %>%
  select(urn, postcode, town, attainment_8, academic_year, county) %>%
  distinct()

write_csv(school_clean, file.path(cleaned_path, "school_cleaned.csv"))
cat(sprintf("  ✓ school_cleaned.csv: %s rows\n\n", format(nrow(school_clean), big.mark = ",")))

# ============================================================
# E. Save summary of all cleaned tables
# ============================================================
cat("# E. Saving cleaned tables locally\n")
cat("────────────────────────────────────────────────────────\n")

saveRDS(house_clean,         file.path(cleaned_path, "house_clean.rds"))
saveRDS(fact_broadband_perf, file.path(cleaned_path, "broadband_clean.rds"))
saveRDS(crime_clean,         file.path(cleaned_path, "crime_clean.rds"))
saveRDS(school_clean,        file.path(cleaned_path, "school_clean.rds"))

tables <- c("house_clean", "broadband_clean", "crime_clean", "school_clean")
cat("  Tables saved locally as .rds files:\n")
for (tbl in tables) {
  cat("    ✓", tbl, ".rds\n", sep = "")
}

# ============================================================
cat("\n╔═══════════════════════════════════════════════════════╗\n")
cat("║       ✅ CLEAN DATA COMPLETE!                         ║\n")
cat("╚═══════════════════════════════════════════════════════╝\n\n")

cat("📁 Cleaned files saved to:", cleaned_path, "\n")
cat("  • house_prices_yearly.csv\n")
cat("  • house_prices_monthly.csv\n")
cat("  • broadband_perf_cleaned.csv\n")
cat("  • crime_cleaned.csv\n")
cat("  • school_cleaned.csv\n\n") 
cat("  • house_clean.rds\n")
cat("  • broadband_clean.rds\n")
cat("  • crime_clean.rds\n")
cat("  • school_clean.rds\n\n")
cat("Next step: Run db_builder.R or individual EDA_*.R scripts\n\n")
