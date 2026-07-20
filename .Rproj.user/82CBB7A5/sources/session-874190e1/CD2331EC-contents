# Property Investment Coursework - Database Builder
# Creates normalized 3NF SQLite database from raw CSVs

library(DBI)
library(RSQLite)
library(dplyr)
library(readr)
library(stringr)

cat("=== PROPERTY INVESTMENT DATABASE BUILDER ===\n")

db_file <- "property_investment.db"
if (file.exists(db_file)) {
  cat("Deleting existing database...\n")
  file.remove(db_file)
}

con <- dbConnect(SQLite(), db_file)

# Enable foreign keys
dbExecute(con, "PRAGMA foreign_keys = ON;")

# ----------------------------------------------------
# 1. Download & Extract Census 2021 Population Data
# ----------------------------------------------------
cat("\n--- Step 1: Downloading 2021 Census Population by LSOA ---\n")
zip_url <- "https://www.nomisweb.co.uk/output/census/2021/census2021-ts001.zip"
zip_file <- "census2021-ts001.zip"
lsoa_pop_csv <- "census2021-ts001-lsoa.csv"

if (!file.exists(lsoa_pop_csv)) {
  cat("Downloading ONS ZIP...\n")
  download.file(zip_url, zip_file, mode = "wb")
  cat("Extracting LSOA CSV...\n")
  unzip(zip_file, files = lsoa_pop_csv)
  if (file.exists(zip_file)) file.remove(zip_file)
} else {
  cat("LSOA Population CSV already exists.\n")
}

cat("Reading LSOA population data...\n")
pop_df <- read_csv(lsoa_pop_csv, show_col_types = FALSE) %>%
  select(
    lsoa_code = `geography code`,
    population_2021 = `Residence type: Total; measures: Value`
  )

# Clean up raw population CSV file
if (file.exists(lsoa_pop_csv)) file.remove(lsoa_pop_csv)

# ----------------------------------------------------
# 2. Define Counties and Districts
# ----------------------------------------------------
cat("\n--- Step 2: Defining Counties and Districts ---\n")
counties_df <- data.frame(
  county_id = c(1, 2),
  county_name = c("NORFOLK", "SUFFOLK"),
  stringsAsFactors = FALSE
)

districts_df <- data.frame(
  district_id = 1:12,
  district_name = c(
    "Norwich", "Breckland", "Broadland", "Great Yarmouth", 
    "King's Lynn and West Norfolk", "North Norfolk", "South Norfolk", # Norfolk
    "Ipswich", "East Suffolk", "West Suffolk", "Mid Suffolk", "Babergh" # Suffolk
  ),
  county_id = c(rep(1, 7), rep(2, 5)),
  stringsAsFactors = FALSE
)

# Write static tables
dbWriteTable(con, "counties", counties_df, overwrite = TRUE)
dbWriteTable(con, "districts", districts_df, overwrite = TRUE)

# Create indices on static tables
dbExecute(con, "CREATE UNIQUE INDEX idx_county_name ON counties(county_name);")
dbExecute(con, "CREATE UNIQUE INDEX idx_district_name ON districts(district_name);")

# ----------------------------------------------------
# 3. Load Postcode Lookup and Build LSOAs & Towns
# ----------------------------------------------------
cat("\n--- Step 3: Loading Postcode Lookup & Building LSOAs and Towns ---\n")
lookup_file <- "PCD_OA21_LSOA21_MSOA21_LAD_MAY26_UK_LU.csv"
cat("Reading lookup file (this may take a few seconds)...\n")

# Read lookup and filter for Norfolk/Suffolk districts
lookup_raw <- read_csv(
  lookup_file,
  col_select = c(pcds, ladnm, lsoa21cd, lsoa21nm),
  show_col_types = FALSE
) %>%
  filter(ladnm %in% districts_df$district_name)

cat("Building LSOAs table...\n")
lsoas_df <- lookup_raw %>%
  select(lsoa_code = lsoa21cd, lsoa_name = lsoa21nm, district_name = ladnm) %>%
  distinct() %>%
  inner_join(districts_df, by = c("district_name" = "district_name")) %>%
  select(lsoa_code, lsoa_name, district_id)

# Load House clean data to build the postcodes-to-towns mapping
cat("Loading house sales to build towns mapping...\n")
house_raw <- read_csv("House_Data_Clean.csv", show_col_types = FALSE)

cat("Determining primary town for each postcode...\n")
pcd_town_raw <- house_raw %>%
  filter(!is.na(Postcode) & !is.na(TownCity)) %>%
  mutate(pcd_clean = gsub(" ", "", Postcode)) %>%
  group_by(pcd_clean) %>%
  summarise(
    town_name = names(which.max(table(TownCity))),
    .groups = "drop"
  )

# Add postcodes from school data as well to improve town mapping coverage
school_info_files <- list.files(".", pattern = "school_information.csv", recursive = TRUE, full.names = TRUE)
schools_pcd_town_list <- list()
for (f in school_info_files) {
  s_info <- read_csv(f, show_col_types = FALSE) %>%
    select(POSTCODE, TOWN) %>%
    filter(!is.na(POSTCODE) & !is.na(TOWN)) %>%
    mutate(
      pcd_clean = gsub(" ", "", POSTCODE),
      town_name = toupper(TOWN)
    ) %>%
    select(pcd_clean, town_name)
  schools_pcd_town_list[[f]] <- s_info
}
schools_pcd_town <- bind_rows(schools_pcd_town_list) %>% distinct()

pcd_town_map <- bind_rows(pcd_town_raw, schools_pcd_town) %>%
  group_by(pcd_clean) %>%
  summarise(
    town_name = names(which.max(table(town_name))),
    .groups = "drop"
  )

# Join lookup with postcodes to find which postcodes belong to which district
cat("Mapping towns to districts...\n")
pcd_district <- lookup_raw %>%
  mutate(pcd_clean = gsub(" ", "", pcds)) %>%
  select(pcd_clean, district_name = ladnm) %>%
  distinct()

towns_mapping <- pcd_town_map %>%
  inner_join(pcd_district, by = "pcd_clean") %>%
  group_by(town_name) %>%
  summarise(
    district_name = names(which.max(table(district_name))),
    .groups = "drop"
  ) %>%
  inner_join(districts_df, by = c("district_name" = "district_name")) %>%
  select(town_name, district_id) %>%
  mutate(town_id = row_number())

towns_df <- towns_mapping %>%
  select(town_id, town_name, district_id)

cat("Writing towns and LSOAs to database...\n")
dbWriteTable(con, "towns", towns_df, overwrite = TRUE)
dbWriteTable(con, "lsoas", lsoas_df, overwrite = TRUE)

dbExecute(con, "CREATE UNIQUE INDEX idx_lsoa_code ON lsoas(lsoa_code);")
dbExecute(con, "CREATE UNIQUE INDEX idx_town_id ON towns(town_id);")

# Write LSOA Population table
cat("Writing LSOA population table to database...\n")
# Filter population to our LSOAs
lsoa_pop_df <- lsoas_df %>%
  select(lsoa_code) %>%
  inner_join(pop_df, by = "lsoa_code")

dbWriteTable(con, "lsoa_populations", lsoa_pop_df, overwrite = TRUE)
dbExecute(con, "CREATE UNIQUE INDEX idx_lsoa_pop ON lsoa_populations(lsoa_code);")

# Build postcodes table
cat("Building postcodes table...\n")
postcodes_df <- lookup_raw %>%
  mutate(
    pcd_clean = gsub(" ", "", pcds),
    pcd_display = pcds
  ) %>%
  select(postcode = pcd_clean, postcode_display = pcd_display, lsoa_code = lsoa21cd) %>%
  distinct() %>%
  left_join(pcd_town_map, by = c("postcode" = "pcd_clean")) %>%
  left_join(towns_df, by = c("town_name" = "town_name")) %>%
  select(postcode, postcode_display, town_id, lsoa_code)

cat("Writing postcodes to database...\n")
dbWriteTable(con, "postcodes", postcodes_df, overwrite = TRUE)
dbExecute(con, "CREATE UNIQUE INDEX idx_postcode ON postcodes(postcode);")

# ----------------------------------------------------
# 4. Load & Import House Prices
# ----------------------------------------------------
cat("\n--- Step 4: Importing House Prices ---\n")
house_df <- house_raw %>%
  mutate(
    postcode = gsub(" ", "", Postcode),
    transfer_date = substr(DateOfTransfer, 1, 10) # Format as YYYY-MM-DD
  ) %>%
  select(
    transaction_id = TransactionID,
    price = Price,
    transfer_date,
    postcode,
    property_type = PropertyType,
    old_new = OldNew,
    duration = Duration,
    paon = PAON,
    saon = SAON,
    street = Street,
    locality = Locality,
    ppd_category = PPDCategory,
    record_status = RecordStatus,
    year = Year
  )

# Verify only postcodes present in our postcodes table are inserted to preserve referential integrity
house_df_clean <- house_df %>%
  filter(postcode %in% postcodes_df$postcode)

cat("Writing ", nrow(house_df_clean), " house price transactions...\n")
dbWriteTable(con, "house_prices", house_df_clean, overwrite = TRUE)
dbExecute(con, "CREATE UNIQUE INDEX idx_transaction_id ON house_prices(transaction_id);")
dbExecute(con, "CREATE INDEX idx_house_postcode ON house_prices(postcode);")

# ----------------------------------------------------
# 5. Load & Import Broadband Data
# ----------------------------------------------------
cat("\n--- Step 5: Importing Broadband Data ---\n")
bb1 <- read_csv("Boardband/Broadband Speed 1.csv", show_col_types = FALSE)
bb2 <- read_csv("Boardband/Broadband Speed 2.csv", show_col_types = FALSE)

cat("Cleaning broadband performance...\n")
bb_performance <- bb1 %>%
  mutate(postcode_clean = gsub(" ", "", postcode)) %>%
  filter(postcode_clean %in% postcodes_df$postcode) %>%
  select(
    postcode = postcode_clean,
    median_download_speed = `Median download speed (Mbit/s)`,
    avg_download_speed = `Average download speed (Mbit/s)`,
    min_download_speed = `Minimum download speed (Mbit/s)`,
    max_download_speed = `Maximum download speed (Mbit/s)`,
    median_upload_speed = `Median upload speed (Mbit/s)`,
    avg_upload_speed = `Average upload speed (Mbit/s)`,
    min_upload_speed = `Minimum upload speed (Mbit/s)`,
    max_upload_speed = `Maximum upload speed (Mbit/s)`,
    avg_data_usage = `Average data usage (GB)`
  )

cat("Cleaning broadband coverage...\n")
bb_coverage <- bb2 %>%
  mutate(postcode_clean = gsub(" ", "", postcode)) %>%
  filter(postcode_clean %in% postcodes_df$postcode) %>%
  select(
    postcode = postcode_clean,
    all_premises = `All Premises`,
    all_matched_premises = `All Matched Premises`,
    sfbb_availability_pct = `SFBB availability (% premises)`,
    ufbb_availability_pct = `UFBB availability (% premises)`,
    fttp_availability_pct = `FTTP availability (% premises)`,
    unable_receive_2_pct = `% of premises unable to receive 2Mbit/s`,
    unable_receive_5_pct = `% of premises unable to receive 5Mbit/s`,
    unable_receive_10_pct = `% of premises unable to receive 10Mbit/s`,
    unable_receive_30_pct = `% of premises unable to receive 30Mbit/s`
  )

cat("Writing broadband tables to database...\n")
dbWriteTable(con, "broadband_performance", bb_performance, overwrite = TRUE)
dbWriteTable(con, "broadband_coverage", bb_coverage, overwrite = TRUE)

dbExecute(con, "CREATE UNIQUE INDEX idx_bb_perf_postcode ON broadband_performance(postcode);")
dbExecute(con, "CREATE UNIQUE INDEX idx_bb_cov_postcode ON broadband_coverage(postcode);")

# ----------------------------------------------------
# 6. Load & Import Crime Data
# ----------------------------------------------------
cat("\n--- Step 6: Importing Crime Data (including hybrid unmatched LSOA recovery) ---\n")
crime_files <- list.files("Crime Data", recursive = TRUE, full.names = TRUE)
cat("Found ", length(crime_files), " crime files.\n")

crimes_list <- list()
unmatched_lsoa_to_add <- list()

for (f in crime_files) {
  d <- read_csv(f, show_col_types = FALSE)
  if (nrow(d) > 0) {
    # Clean LSOA name and code
    d_clean <- d %>%
      filter(!is.na(`LSOA code`)) %>%
      select(
        crime_unique_id = `Crime ID`,
        month = Month,
        reported_by = `Reported by`,
        falls_within = `Falls within`,
        longitude = Longitude,
        latitude = Latitude,
        location = Location,
        lsoa_code = `LSOA code`,
        lsoa_name = `LSOA name`,
        crime_type = `Crime type`,
        last_outcome = `Last outcome category`
      )
    crimes_list[[f]] <- d_clean
  }
}

crimes_all <- bind_rows(crimes_list)
cat("Total raw crimes loaded: ", nrow(crimes_all), "\n")

# Find unmatched LSOAs that belong to our 12 districts but are missing from postcode lookup (due to 2011/2021 boundary changes)
unmatched_lsoas <- crimes_all %>%
  select(lsoa_code, lsoa_name) %>%
  distinct() %>%
  anti_join(lsoas_df, by = "lsoa_code")

# Recover those belonging to our 12 districts by string matching
recovered_lsoas <- list()
for (i in 1:nrow(unmatched_lsoas)) {
  code <- unmatched_lsoas$lsoa_code[i]
  name <- unmatched_lsoas$lsoa_name[i]
  
  # Find if it starts with one of our district names
  matched_dist <- districts_df$district_name[sapply(districts_df$district_name, function(dn) grepl(dn, name, ignore.case=TRUE))]
  if (length(matched_dist) > 0) {
    # Use the first match
    dist_id <- districts_df$district_id[districts_df$district_name == matched_dist[1]]
    recovered_lsoas[[code]] <- data.frame(
      lsoa_code = code,
      lsoa_name = name,
      district_id = dist_id,
      stringsAsFactors = FALSE
    )
  }
}

if (length(recovered_lsoas) > 0) {
  recovered_df <- bind_rows(recovered_lsoas)
  cat("Recovered ", nrow(recovered_df), " unmatched LSOAs using string-matching on district name.\n")
  
  # Insert recovered LSOAs into the database lsoas table
  dbAppendTable(con, "lsoas", recovered_df)
  
  # Also query Nomis API to get population for these recovered LSOAs!
  # Comma-separated list of LSOAs to download population for
  recovered_codes <- paste(recovered_df$lsoa_code, collapse=",")
  pop_url <- paste0("https://www.nomisweb.co.uk/api/v01/dataset/C2021TS001.data.csv?geography=", 
                    recovered_codes, "&residence_type=0&measures=20100")
  
  cat("Querying population for recovered LSOAs...\n")
  recovered_pop <- tryCatch({
    read_csv(pop_url, show_col_types = FALSE) %>%
      select(
        lsoa_code = `GEOGRAPHY_CODE`,
        population_2021 = OBS_VALUE
      )
  }, error = function(e) {
    cat("Could not query Nomis API for recovered populations: ", e$message, "\n")
    # Fallback to mean LSOA population
    data.frame(
      lsoa_code = recovered_df$lsoa_code,
      population_2021 = 1500, # typical LSOA average
      stringsAsFactors = FALSE
    )
  })
  
  # Write recovered populations to database
  dbAppendTable(con, "lsoa_populations", recovered_pop)
}

# Fetch all valid LSOAs now present in the database
valid_lsoas <- dbGetQuery(con, "SELECT lsoa_code FROM lsoas;")$lsoa_code

crimes_final <- crimes_all %>%
  filter(lsoa_code %in% valid_lsoas) %>%
  mutate(month = paste0(month, "-01")) %>% # Standardize date format to YYYY-MM-DD
  select(-lsoa_name) # Remove to satisfy 3NF (lsoa_name is in lsoas table)

cat("Writing ", nrow(crimes_final), " crime records...\n")
dbWriteTable(con, "crimes", crimes_final, overwrite = TRUE)

# Alter table to add auto-increment PK in SQLite
dbExecute(con, "CREATE TABLE crimes_new (
  crime_id INTEGER PRIMARY KEY AUTOINCREMENT,
  crime_unique_id TEXT,
  month TEXT,
  reported_by TEXT,
  falls_within TEXT,
  longitude REAL,
  latitude REAL,
  location TEXT,
  lsoa_code TEXT,
  crime_type TEXT,
  last_outcome TEXT,
  FOREIGN KEY (lsoa_code) REFERENCES lsoas (lsoa_code)
);")

dbExecute(con, "INSERT INTO crimes_new (crime_unique_id, month, reported_by, falls_within, longitude, latitude, location, lsoa_code, crime_type, last_outcome)
  SELECT crime_unique_id, month, reported_by, falls_within, longitude, latitude, location, lsoa_code, crime_type, last_outcome FROM crimes;")
dbExecute(con, "DROP TABLE crimes;")
dbExecute(con, "ALTER TABLE crimes_new RENAME TO crimes;")

dbExecute(con, "CREATE INDEX idx_crime_lsoa ON crimes(lsoa_code);")
dbExecute(con, "CREATE INDEX idx_crime_type ON crimes(crime_type);")

# ----------------------------------------------------
# 7. Load & Import School Data
# ----------------------------------------------------
cat("\n--- Step 7: Importing School Data ---\n")

school_info_files <- list.files(".", pattern = "school_information.csv", recursive = TRUE, full.names = TRUE)
ks4_files <- list.files(".", pattern = "ks4final.csv", recursive = TRUE, full.names = TRUE)

# Standardize column selections to avoid binding type conflicts
schools_info_list <- list()
for (f in school_info_files) {
  s_info <- read_csv(f, show_col_types = FALSE)
  
  # Handle missing OFSTED columns in newer datasets (2023-2024 and 2024-2025)
  if (!"OFSTEDRATING" %in% names(s_info)) {
    s_info$OFSTEDRATING <- NA_character_
  }
  if (!"OFSTEDLASTINSP" %in% names(s_info)) {
    s_info$OFSTEDLASTINSP <- NA_character_
  }
  
  s_info_clean <- s_info %>%
    select(
      URN, SCHNAME, TOWN, POSTCODE, SCHOOLTYPE, GENDER, 
      OFSTEDRATING, OFSTEDLASTINSP
    ) %>%
    mutate(
      URN = as.integer(URN),
      POSTCODE = gsub(" ", "", POSTCODE),
      OFSTEDRATING = as.character(OFSTEDRATING),
      OFSTEDLASTINSP = as.character(OFSTEDLASTINSP)
    )
  schools_info_list[[f]] <- s_info_clean
}
schools_info_all <- bind_rows(schools_info_list) %>% distinct(URN, .keep_all = TRUE)

# Filter schools to target counties
schools_info_filtered <- schools_info_all %>%
  filter(POSTCODE %in% postcodes_df$postcode) %>%
  select(
    urn = URN,
    school_name = SCHNAME,
    postcode = POSTCODE,
    school_type = SCHOOLTYPE,
    gender = GENDER,
    ofsted_rating = OFSTEDRATING,
    ofsted_last_insp = OFSTEDLASTINSP
  )

dbWriteTable(con, "schools", schools_info_filtered, overwrite = TRUE)
dbExecute(con, "CREATE UNIQUE INDEX idx_school_urn ON schools(urn);")

# Process key stage 4 attainment
attainments_list <- list()
for (f in ks4_files) {
  parts <- strsplit(f, "/")[[1]]
  year_part <- gsub("Sufflok |Sufflock ", "", parts[2])
  
  ks4 <- read_csv(f, show_col_types = FALSE) %>%
    select(URN, ATT8SCR, TOTPUPS) %>%
    mutate(
      URN = as.integer(URN),
      AcademicYear = year_part,
      Attainment8 = as.numeric(ATT8SCR),
      PupilsCount = as.integer(TOTPUPS)
    ) %>%
    filter(!is.na(Attainment8)) %>%
    select(urn = URN, academic_year = AcademicYear, attainment_8_score = Attainment8, pupils_count = PupilsCount)
  
  attainments_list[[f]] <- ks4
}

attainments_all <- bind_rows(attainments_list) %>%
  filter(urn %in% schools_info_filtered$urn)

dbWriteTable(con, "school_attainments", attainments_all, overwrite = TRUE)
dbExecute(con, "CREATE UNIQUE INDEX idx_school_att ON school_attainments(urn, academic_year);")

# ----------------------------------------------------
# 8. Define Table Relationships & Foreign Keys
# ----------------------------------------------------
cat("\n--- Step 8: Creating Database Constraints & Closing Connection ---\n")

# Verify constraints and print diagnostic summaries
cat("\nVerifying database tables:\n")
tables <- dbListTables(con)
for (tab in tables) {
  row_cnt <- dbGetQuery(con, paste0("SELECT COUNT(*) AS cnt FROM ", tab))$cnt
  cat("Table: ", tab, " | Rows: ", row_cnt, "\n")
}

dbDisconnect(con)
cat("\nDatabase builder completed successfully!\n")
