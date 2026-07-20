# Property Investment Coursework - Recommendation System
# Calculates suitability scores for the 12 main towns and ranks the top three

library(DBI)
library(RSQLite)
library(dplyr)
library(readr)
library(tidyr)

cat("=== RUNNING RECOMMENDATION SYSTEM ===\n")

con <- dbConnect(SQLite(), "property_investment.db")

# Define target towns (in uppercase)
target_towns <- c(
  "NORWICH", "GREAT YARMOUTH", "KING'S LYNN", "THETFORD", "DEREHAM", "WYMONDHAM", # Norfolk
  "IPSWICH", "LOWESTOFT", "BURY ST EDMUNDS", "FELIXSTOWE", "HAVERHILL", "SUDBURY"  # Suffolk
)

# 1. Fetch geographic mapping for target towns
cat("Fetching geographic mapping...\n")
geo_query <- "
  SELECT p.postcode, p.lsoa_code, t.town_name, d.district_name, d.district_id, c.county_name
  FROM postcodes p
  JOIN towns t ON p.town_id = t.town_id
  JOIN districts d ON t.district_id = d.district_id
  JOIN counties c ON d.county_id = c.county_id
  WHERE t.town_name IN ('NORWICH', 'GREAT YARMOUTH', 'KING''S LYNN', 'THETFORD', 'DEREHAM', 'WYMONDHAM',
                        'IPSWICH', 'LOWESTOFT', 'BURY ST EDMUNDS', 'FELIXSTOWE', 'HAVERHILL', 'SUDBURY');
"
geo_df <- dbGetQuery(con, geo_query) %>%
  mutate(sector = substr(postcode, 1, nchar(postcode) - 2))

# 2. Calculate Town Populations from LSOA populations
# Since LSOA populations are at the LSOA level, we map LSOAs to sectors,
# and sectors to towns (based on where most of the sector's postcodes reside)
cat("Calculating town populations...\n")
pop_df <- dbGetQuery(con, "SELECT lsoa_code, population_2021 FROM lsoa_populations;")

sector_pop <- geo_df %>%
  select(postcode, sector, lsoa_code) %>%
  distinct() %>%
  inner_join(pop_df, by = "lsoa_code") %>%
  group_by(sector) %>%
  summarise(population = sum(population_2021), .groups = "drop")

sector_town_map <- geo_df %>%
  group_by(sector) %>%
  summarise(town_name = names(which.max(table(town_name))), .groups = "drop")

town_pop <- sector_town_map %>%
  inner_join(sector_pop, by = "sector") %>%
  group_by(town_name) %>%
  summarise(population = sum(population), .groups = "drop")

# 3. Calculate Affordability (2025 House Prices)
cat("Calculating average house prices by town...\n")
house_query <- "
  SELECT hp.price, t.town_name
  FROM house_prices hp
  JOIN postcodes p ON hp.postcode = p.postcode
  JOIN towns t ON p.town_id = t.town_id
  WHERE hp.year = 2025 AND t.town_name IN ('NORWICH', 'GREAT YARMOUTH', 'KING''S LYNN', 'THETFORD', 'DEREHAM', 'WYMONDHAM',
                                           'IPSWICH', 'LOWESTOFT', 'BURY ST EDMUNDS', 'FELIXSTOWE', 'HAVERHILL', 'SUDBURY');
"
town_prices <- dbGetQuery(con, house_query) %>%
  group_by(town_name) %>%
  summarise(avg_price = mean(price), .groups = "drop")

# 4. Calculate Connectivity (Average Broadband Download Speed)
cat("Calculating average broadband speed by town...\n")
bb_query <- "
  SELECT bp.avg_download_speed, t.town_name
  FROM broadband_performance bp
  JOIN postcodes p ON bp.postcode = p.postcode
  JOIN towns t ON p.town_id = t.town_id
  WHERE t.town_name IN ('NORWICH', 'GREAT YARMOUTH', 'KING''S LYNN', 'THETFORD', 'DEREHAM', 'WYMONDHAM',
                        'IPSWICH', 'LOWESTOFT', 'BURY ST EDMUNDS', 'FELIXSTOWE', 'HAVERHILL', 'SUDBURY');
"
town_bb <- dbGetQuery(con, bb_query) %>%
  group_by(town_name) %>%
  summarise(avg_speed = mean(avg_download_speed, na.rm=TRUE), .groups = "drop")

# 5. Calculate Safety (Crime Rate per 10,000 people)
# Average annual crime rate: Total crimes in Norfolk/Suffolk from May 2023 to April 2026 (3 years)
# mapped to target towns via LSOAs
cat("Calculating annual crime rates by town...\n")
crimes_df <- dbGetQuery(con, "SELECT lsoa_code, crime_type FROM crimes;")
lsoa_town_map <- geo_df %>%
  select(lsoa_code, town_name) %>%
  distinct() %>%
  group_by(lsoa_code) %>%
  summarise(town_name = names(which.max(table(town_name))), .groups = "drop")

town_crimes <- crimes_df %>%
  inner_join(lsoa_town_map, by = "lsoa_code") %>%
  group_by(town_name) %>%
  summarise(
    total_drug = sum(crime_type == 'Drugs', na.rm = TRUE),
    total_robbery = sum(crime_type == 'Robbery', na.rm = TRUE),
    total_vehicle = sum(crime_type == 'Vehicle crime', na.rm = TRUE),
    total_crimes = n(), 
    .groups = "drop"
  ) %>%
  mutate(
    # Annual average crimes over 3 years (May 2023 - Apr 2026)
    annual_crimes = total_crimes / 3.0
  ) %>%
  inner_join(town_pop, by = "town_name") %>%
  mutate(
    crime_rate = (annual_crimes / population) * 10000
  )

# 6. Calculate School Quality (Attainment 8 Score for 2024-2025)
cat("Calculating average school attainment by town...\n")
schools_df <- dbGetQuery(con, "
  SELECT s.postcode, sa.attainment_8_score, t.town_name, d.district_name
  FROM school_attainments sa
  JOIN schools s ON sa.urn = s.urn
  JOIN postcodes p ON s.postcode = p.postcode
  JOIN towns t ON p.town_id = t.town_id
  JOIN districts d ON t.district_id = d.district_id
  WHERE sa.academic_year = '2024-2025';
")

# If a town has no schools, we use the average of the district it belongs to
district_avg_att8 <- schools_df %>%
  group_by(district_name) %>%
  summarise(district_att8 = mean(attainment_8_score, na.rm = TRUE), .groups = "drop")

town_schools_raw <- schools_df %>%
  filter(town_name %in% target_towns) %>%
  group_by(town_name) %>%
  summarise(town_att8 = mean(attainment_8_score, na.rm = TRUE), .groups = "drop")

# Join towns metadata to get their districts and apply fallback
towns_meta <- geo_df %>%
  select(town_name, district_name, county_name) %>%
  distinct()

town_schools <- towns_meta %>%
  left_join(town_schools_raw, by = "town_name") %>%
  left_join(district_avg_att8, by = "district_name") %>%
  mutate(
    avg_attainment = coalesce(town_att8, district_att8)
  ) %>%
  select(town_name, avg_attainment)

# 7. Merge all metrics and Normalise (0 - 10)
cat("Merging metrics and computing scores...\n")
metrics_df <- data.frame(town_name = target_towns, stringsAsFactors = FALSE) %>%
  left_join(towns_meta, by = "town_name") %>%
  left_join(town_prices, by = "town_name") %>%
  left_join(town_bb, by = "town_name") %>%
  left_join(town_crimes %>% select(town_name, crime_rate, total_drug, total_robbery, total_vehicle, total_crimes), by = "town_name") %>%
  left_join(town_schools, by = "town_name")



# Normalise helper: min-max scale to [0, 10]
normalise_positive <- function(x) {
  10 * (x - min(x, na.rm=TRUE)) / (max(x, na.rm=TRUE) - min(x, na.rm=TRUE))
}
normalise_negative <- function(x) {
  10 * (max(x, na.rm=TRUE) - x) / (max(x, na.rm=TRUE) - min(x, na.rm=TRUE))
}

scored_df <- metrics_df %>%
  mutate(
    # Affordability: Lower house price is better (closer to 10)
    affordability_score = normalise_negative(avg_price),
    # Connectivity: Higher download speed is better
    connectivity_score = normalise_positive(avg_speed),
    # Safety: Lower crime rate is better
    safety_score = normalise_negative(crime_rate),
    # School Quality: Higher attainment is better
    school_score = normalise_positive(avg_attainment)
  )

# 8. Calculate Overall Score with Weights
# Weights: Affordability 40% (top priority), Connectivity 20%, Safety 20%, School 20%
w_affordability <- 0.40
w_connectivity <- 0.20
w_safety <- 0.20
w_school <- 0.20

final_scores <- scored_df %>%
  mutate(
    overall_score = (affordability_score * w_affordability) +
                    (connectivity_score * w_connectivity) +
                    (safety_score * w_safety) +
                    (school_score * w_school)
  ) %>%
  arrange(desc(overall_score))

# Write scores to CSV for report
write_csv(final_scores, file.path("output_plots", "recommendation_results.csv"))

cat("\n--- RECOMMENDATION SYSTEM RANKINGS ---\n")
print(final_scores %>% select(town_name, county_name, overall_score, affordability_score, connectivity_score, safety_score, school_score))

cat("\n--- TOP THREE TOWNS FOR PROPERTY INVESTMENT ---\n")
top_three <- head(final_scores, 3)
for (i in 1:nrow(top_three)) {
  cat(i, ". ", top_three$town_name[i], " (", top_three$county_name[i], ") - Score: ", round(top_three$overall_score[i], 2), "\n", sep="")
}

dbDisconnect(con)
cat("\nRecommendation system executed successfully!\n")
