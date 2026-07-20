# ============================================================
# import_data.R
# Step 1 of the Pipeline: Read all raw files, validate them,
# and save as standardised RDS/CSV files in cleaned_data/
# Comparative Property Investment: Norfolk vs Suffolk
# ============================================================
library(tidyverse)

BASE         <- getwd()
cleaned_path <- file.path(BASE, "cleaned_data")
dir.create(cleaned_path, showWarnings = FALSE, recursive = TRUE)

cat("\n╔═══════════════════════════════════════════════════════╗\n")
cat("║         IMPORT DATA — RAW FILE INGESTION              ║\n")
cat("╚═══════════════════════════════════════════════════════╝\n\n")

# ============================================================
# 1. Path Constants
# ============================================================
cat("# 1. Path Constants\n")
cat("────────────────────────────────────────────────────────\n")

HOUSE_DIR        <- file.path(BASE, "House Pricing")
BROADBAND_DIR    <- file.path(BASE, "Boardband")
POSTCODE_FILE    <- file.path(BASE, "PCD_OA21_LSOA21_MSOA21_LAD_MAY26_UK_LU.csv")
POPULATION_FILE  <- file.path(BASE, "Population2011_1656567141570.csv")

# Norfolk school folders (LA code 926, note: "Norkfolk" spelling in folder names)
NORFOLK_SCHOOL_FOLDERS <- list(
  "2021-2022" = file.path(BASE, "2021-2022"),
  "2022-2023" = file.path(BASE, "2022-2023"),
  "2023-2024" = file.path(BASE, "2023-2024"),
  "2024-2025" = file.path(BASE, "2024-2025")
)

# Suffolk school folders (LA code 935, note: inconsistent "Sufflok"/"Sufflock" spelling)
SUFFOLK_SCHOOL_FOLDERS <- list(
  "2021-2022" = file.path(BASE, "Sufflok 2021-2022"),
  "2022-2023" = file.path(BASE, "Sufflock 2022-2023"),
  "2023-2024" = file.path(BASE, "Sufflok 2023-2024"),
  "2024-2025" = file.path(BASE, "Sufflok 2024-2025")
)

CRIME_DIR <- file.path(BASE, "Crime Data")

cat("✓ Path constants defined\n\n")

# ============================================================
# 2. Load Crime Data (36 months × 2 counties)
# ============================================================
cat("# 2. Load Crime Data\n")
cat("────────────────────────────────────────────────────────\n")

crime_files <- list.files(CRIME_DIR, pattern = "\\.csv$",
                          recursive = TRUE, full.names = TRUE)
cat("  Found", length(crime_files), "crime CSV files\n")

raw_crime <- map_dfr(crime_files, function(f) {
  tryCatch(
    read_csv(f, col_types = cols(.default = "c"), show_col_types = FALSE),
    error = function(e) { message("  ⚠ Could not read: ", f); NULL }
  )
})

cat("  Rows loaded:", format(nrow(raw_crime), big.mark = ","), "\n")
cat("  Columns    :", paste(names(raw_crime), collapse = ", "), "\n")
saveRDS(raw_crime, file.path(cleaned_path, "raw_crime.rds"))
cat("  ✓ raw_crime.rds saved\n\n")

# ============================================================
# 3. Load House Pricing Data (2021-2025)
# ============================================================
cat("# 3. Load House Pricing Data\n")
cat("────────────────────────────────────────────────────────\n")

house_files <- list.files(BASE, pattern = "^House Pricing.*\\.csv$",
                          full.names = TRUE)
cat("  Found", length(house_files), "house pricing CSVs\n")

raw_house <- map_dfr(house_files, function(f) {
  tryCatch(
    read_csv(f, col_names = FALSE, col_types = cols(.default = "c"), show_col_types = FALSE),
    error = function(e) { message("  ⚠ Could not read: ", f); NULL }
  )
})

cat("  Rows loaded:", format(nrow(raw_house), big.mark = ","), "\n")
saveRDS(raw_house, file.path(cleaned_path, "raw_house.rds"))
cat("  ✓ raw_house.rds saved\n\n")

# ============================================================
# 4. Load Broadband Data
# ============================================================
cat("# 4. Load Broadband Data\n")
cat("────────────────────────────────────────────────────────\n")

bb_files <- list.files(BROADBAND_DIR, pattern = "\\.csv$",
                       recursive = TRUE, full.names = TRUE)
cat("  Found", length(bb_files), "broadband CSV files\n")

raw_broadband <- map_dfr(bb_files, function(f) {
  tryCatch(
    read_csv(f, col_types = cols(.default = "c"), show_col_types = FALSE),
    error = function(e) { message("  ⚠ Could not read: ", f); NULL }
  )
})

cat("  Rows loaded:", format(nrow(raw_broadband), big.mark = ","), "\n")
saveRDS(raw_broadband, file.path(cleaned_path, "raw_broadband.rds"))
cat("  ✓ raw_broadband.rds saved\n\n")

# ============================================================
# 5. Load School Data (Norfolk + Suffolk all years)
# ============================================================
cat("# 5. Load School Data\n")
cat("────────────────────────────────────────────────────────\n")

load_school_year <- function(folder_map, county) {
  all_rows <- list()
  for (yr in names(folder_map)) {
    fld <- folder_map[[yr]]
    if (!dir.exists(fld)) { message("  ⚠ Missing folder: ", fld); next }
    csvs <- list.files(fld, pattern = "\\.csv$", recursive = TRUE, full.names = TRUE)
    for (f in csvs) {
      tryCatch({
        df <- read_csv(f, col_types = cols(.default = "c"), show_col_types = FALSE)
        df$academic_year <- yr
        df$county        <- county
        all_rows[[f]]    <- df
      }, error = function(e) message("  ⚠ Could not read: ", f))
    }
  }
  bind_rows(all_rows)
}

raw_school_norfolk <- load_school_year(NORFOLK_SCHOOL_FOLDERS, "Norfolk")
raw_school_suffolk <- load_school_year(SUFFOLK_SCHOOL_FOLDERS, "Suffolk")
raw_school         <- bind_rows(raw_school_norfolk, raw_school_suffolk)

cat("  Norfolk rows:", format(nrow(raw_school_norfolk), big.mark = ","), "\n")
cat("  Suffolk rows:", format(nrow(raw_school_suffolk), big.mark = ","), "\n")
cat("  Total rows  :", format(nrow(raw_school), big.mark = ","), "\n")
saveRDS(raw_school, file.path(cleaned_path, "raw_school.rds"))
cat("  ✓ raw_school.rds saved\n\n")

# ============================================================
# 6. Load Postcode Lookup & Population
# ============================================================
cat("# 6. Load Postcode & Population Files\n")
cat("────────────────────────────────────────────────────────\n")

target_districts <- c(
  "Norwich", "Breckland", "Broadland", "Great Yarmouth",
  "King's Lynn and West Norfolk", "North Norfolk", "South Norfolk",
  "Ipswich", "East Suffolk", "West Suffolk", "Mid Suffolk", "Babergh"
)

if (file.exists(POSTCODE_FILE)) {
  cat("  Reading postcode lookup (large file — may take a moment)...\n")
  raw_postcodes <- read_csv(POSTCODE_FILE,
                            col_select = c(pcds, ladnm, lsoa21cd, lsoa21nm),
                            show_col_types = FALSE) %>%
    filter(ladnm %in% target_districts)
  cat("  Rows for Norfolk/Suffolk:", format(nrow(raw_postcodes), big.mark = ","), "\n")
  saveRDS(raw_postcodes, file.path(cleaned_path, "raw_postcodes.rds"))
  cat("  ✓ raw_postcodes.rds saved\n")
} else {
  cat("  ⚠ Postcode file not found:", POSTCODE_FILE, "\n")
}

  raw_population <- read_csv(POPULATION_FILE, show_col_types = FALSE) 
if (file.exists(POPULATION_FILE)) {
  cat("  Population rows:", format(nrow(raw_population), big.mark = ","), "\n")
  saveRDS(raw_population, file.path(cleaned_path, "raw_population.rds"))
  cat("  ✓ raw_population.rds saved\n\n")
} else {
  cat("  ⚠ Population file not found:", POPULATION_FILE, "\n\n")
}

# ====================================================
cat("╔═══════════════════════════════════════════════════════╗\n")
cat("║       ✅ IMPORT DATA COMPLETE!                        ║\n")
cat("╚═══════════════════════════════════════════════════════╝\n\n")

cat("📁 RDS files saved to:", cleaned_path, "\n")
cat("  • raw_crime.rds\n")
cat("  • raw_house.rds\n")
cat("  • raw_broadband.rds\n")
cat("  • raw_school.rds\n")
cat("  • raw_postcodes.rds\n")
cat("  • raw_population.rds\n\n")
raw_population <- read_csv(POPULATION_FILE, show_col_types = FALSE)
cat("Next step: Run clean_data.R\n\n")
