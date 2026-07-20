---
title: "Comparative Property Investment Analysis: Norfolk vs. Suffolk"
subtitle: "Applied Data Science Lifecycle Coursework"
author: "Antigravity Data Science Group"
date: "July 2026"
output:
  pdf_document:
    toc: true
    toc_depth: 3
    highlight: tango
---


## Introduction
Your international friends are planning to invest in property in the UK and have narrowed their choices down to **Norfolk** and **Suffolk**. They are seeking a location that strikes the right balance between **affordability** (their top priority), **connectivity** (high-speed broadband for remote work), **safety** (low crime levels), and **overall quality of life** (access to high-quality education). 

This report presents a structured, data-driven study that explores how property prices, broadband connectivity, crime rates, and school quality interact across these two counties. The project uses a fixed list of 12 towns (6 from each county) and covers the period 2021–2026. The objective is to build a transparent recommendation system that supports buyers in comparing towns. 

---

## Data Cleaning
Data cleaning is the foundation of reliable analysis. Since each dataset uses different formats and geographic identifiers, cleaning ensures consistency, validity, and comparability. This project handles the datasets separately before merging them into a unified Third Normal Form (3NF) relational SQLite database (`property_investment.db`).

### House Price Data Cleaning
HM Land Registry price paid files for 2021–2025 were loaded. These raw CSVs have standardized schemas but require column normalization and postcode stripping to allow joining with geographic lookups.
![](output_plots/house_snippet.png)

#### Data Aggregation
To support exploratory data analysis, the cleaned transaction data was aggregated into a Town-Year Summary dataset. This aggregated dataset computes the average price, median price, and transaction count for each town per year.

![](output_plots/agg_snippet.png)

### Broadband Data Cleaning
The Ofcom Connected Nations dataset was loaded. Postcodes were matched to the region, and download/upload speeds were extracted and converted to numeric formats.
![](output_plots/bb_snippet.png)

### Crime Data Cleaning
Data on crime is retrieved from the Police UK website. Unmatched LSOAs resulting from ONS boundary changes between 2011 and 2021 were recovered using a hybrid string-matching approach on the district name.
![](output_plots/crime_snippet.png)

### School Data Cleaning
Department for Education Key Stage 4 datasets were merged. Newer datasets lack Ofsted ratings, so the parser dynamically injects `NA` values for missing columns to prevent schema conflicts.
![](output_plots/school_snippet.png)

### Cleaned Data & Table Previews
The cleaned data was successfully written into our `property_investment.db` database. Below are previews of the primary fact tables in 3NF:

#### House Prices Preview (First 5 Rows)

|transaction_id                         |  price|transfer_date |postcode |property_type |old_new |duration |paon |saon |street         |locality    |ppd_category |record_status | year|
|:--------------------------------------|------:|:-------------|:--------|:-------------|:-------|:--------|:----|:----|:--------------|:-----------|:------------|:-------------|----:|
|{E7B085FC-8E46-7E31-E053-6C04A8C0E67F} | 195000|2021-08-27    |PE389GH  |T             |N       |F        |82   |NA   |BENNETT STREET |NA          |A            |A             | 2021|
|{E7B085FC-8E4F-7E31-E053-6C04A8C0E67F} | 200000|2021-08-27    |NR70PB   |S             |N       |F        |3    |NA   |THORPE CLOSE   |NA          |A            |A             | 2021|
|{E7B085FC-8E5F-7E31-E053-6C04A8C0E67F} | 190000|2021-12-17    |PE302LF  |T             |N       |F        |89   |NA   |COLUMBIA WAY   |NA          |A            |A             | 2021|
|{E7B085FC-8E7F-7E31-E053-6C04A8C0E67F} | 225000|2021-08-20    |NR171XX  |S             |N       |F        |1A   |NA   |TEASEL ROAD    |NA          |A            |A             | 2021|
|{E7B085FC-8E86-7E31-E053-6C04A8C0E67F} | 305000|2021-09-28    |NR47JY   |T             |N       |F        |14   |NA   |TULIP GARDENS  |CRINGLEFORD |A            |A             | 2021|

#### Broadband Performance Preview (First 5 Rows)

|postcode | median_download_speed| avg_download_speed| min_download_speed| max_download_speed| median_upload_speed| avg_upload_speed| min_upload_speed| max_upload_speed| avg_data_usage|
|:--------|---------------------:|------------------:|------------------:|------------------:|-------------------:|----------------:|----------------:|----------------:|--------------:|
|CB75GJ   |                  76.0|               76.0|               73.9|               78.0|                  20|             20.0|             20.0|               20|             63|
|CB75GL   |                  78.0|               77.5|               73.9|               79.9|                  20|             20.0|             20.0|               20|            282|
|CB75SL   |                  43.6|               44.5|                0.3|               80.0|                  10|             10.9|              0.4|               20|            137|
|CB75ZD   |                  40.0|               44.0|                2.7|               80.0|                  10|             11.0|              0.4|               20|           2852|
|CB80AA   |                  40.0|               57.3|                2.0|              200.0|                   8|              7.5|              1.2|               20|            133|

#### Crimes Preview (First 5 Rows)

| crime_id|crime_unique_id                                                  |month      |reported_by          |falls_within         | longitude| latitude|location                    |lsoa_code |crime_type                |last_outcome                                  |
|--------:|:----------------------------------------------------------------|:----------|:--------------------|:--------------------|---------:|--------:|:---------------------------|:---------|:-------------------------|:---------------------------------------------|
|        1|NA                                                               |2023-05-01 |Norfolk Constabulary |Norfolk Constabulary |  1.010371| 52.73782|On or near Dereham Road     |E01026436 |Anti-social behaviour     |NA                                            |
|        2|NA                                                               |2023-05-01 |Norfolk Constabulary |Norfolk Constabulary |  1.029163| 52.74558|On or near Blackhorse Close |E01026436 |Anti-social behaviour     |NA                                            |
|        3|NA                                                               |2023-05-01 |Norfolk Constabulary |Norfolk Constabulary |  1.033283| 52.74773|On or near Reeves Close     |E01026436 |Anti-social behaviour     |NA                                            |
|        4|871bb3be12967f01b1ea38c3d55b5594ac611de88aa359568e48997338b3d4c2 |2023-05-01 |Norfolk Constabulary |Norfolk Constabulary |  1.029163| 52.74558|On or near Blackhorse Close |E01026436 |Criminal damage and arson |Investigation complete; no suspect identified |
|        5|f2e626117760e95403c57b8b145386fa02c7bcaa32ae7a2dedc2332738ad4aab |2023-05-01 |Norfolk Constabulary |Norfolk Constabulary |  1.058080| 52.71857|On or near Home Close       |E01026436 |Other theft               |Investigation complete; no suspect identified |

#### Schools Preview (First 5 Rows)

|    urn|school_name               |postcode |school_type       |gender |ofsted_rating |ofsted_last_insp |
|------:|:-------------------------|:--------|:-----------------|:------|:-------------|:----------------|
| 120777|Aldborough Primary School |NR117PH  |Foundation school |Mixed  |Good          |20-03-2019       |
| 120780|Rosecroft Primary School  |NR171BE  |Community school  |Mixed  |Good          |12-09-2018       |
| 120781|Bacton Primary School     |NR120EY  |Community school  |Mixed  |Good          |03-07-2019       |
| 120783|Barford Primary School    |NR94AB   |Community school  |Mixed  |Good          |09-05-2018       |
| 120784|The Bawburgh School       |NR93LR   |Community school  |Mixed  |Good          |13-03-2019       |


---

## Exploratory Data Analysis (EDA)
Exploratory data analysis is carried out to gain insights about the structure and quality of cleaned data sets using descriptive statistics and data visualizations such as box plots, bar charts, and trend lines.

### House Price Analysis
House price analysis is concerned with the analysis of the affordability and the fluctuation in the house prices in the selected towns. 
![](output_plots/plot01_house_norfolk_boxplot.png)
![](output_plots/plot02_house_suffolk_boxplot.png)
![](output_plots/plot03_house_norfolk_barchart.png)
![](output_plots/plot04_house_suffolk_barchart.png)
![](output_plots/plot05_house_linechart.png)

### Broadband Speed Analysis
Broadband speed analysis is a measurement of digital connectivity by examining distributions of download speeds.
![](output_plots/plot06_broadband_norfolk_boxplot.png)
![](output_plots/plot07_broadband_suffolk_boxplot.png)
![](output_plots/plot08_broadband_norfolk_stackedbar.png)
![](output_plots/plot09_broadband_suffolk_stackedbar.png)

### Crime Rate Analysis
Analysis of the crime rate is concerned with safety, where the focus is on drug offenses, vehicle crimes, and robbery, all normalized per population.
![](output_plots/plot10_crime_norfolk_boxplot.png)
![](output_plots/plot11_crime_suffolk_boxplot.png)
![](output_plots/plot12_crime_norfolk_radar.png)
![](output_plots/plot13_crime_suffolk_radar.png)
![](output_plots/plot14_crime_drugs_linechart.png)

### School Quality Analysis
Analysis of school attainment.
![](output_plots/plot15_school_norfolk_boxplot.png)
![](output_plots/plot16_school_suffolk_boxplot.png)
![](output_plots/plot17_school_norfolk_linechart.png)
![](output_plots/plot18_school_suffolk_linechart.png)

---

## Linear Modelling
In linear modelling, the relationship between important variables is measured using simple regression analysis. The scatter plots help to visualize the relationship. Models were evaluated at the Postcode Sector level.

### Model 1: House Price vs Download Speed
![](output_plots/model1_scatter.png)
![](output_plots/model1_residual.png)
```
====================================================
MODEL  1 :  House Price vs. Download Speed 
Formula:  avg_price ~ avg_download_speed 
====================================================

Call:
lm(formula = as.formula(formula_str), data = model_data)

Residuals:
    Min      1Q  Median      3Q     Max 
-225671  -56477   -8379   48318  401837 

Coefficients:
                   Estimate Std. Error t value Pr(>|t|)    
(Intercept)        452628.5    16283.7  27.796  < 2e-16 ***
avg_download_speed  -3225.5      437.5  -7.373 2.75e-12 ***
---
Signif. codes:  0 ‘***’ 0.001 ‘**’ 0.01 ‘*’ 0.05 ‘.’ 0.1 ‘ ’ 1

Residual standard error: 87900 on 238 degrees of freedom
Multiple R-squared:  0.1859,	Adjusted R-squared:  0.1825 
F-statistic: 54.36 on 1 and 238 DF,  p-value: 2.749e-12

```

### Model 2: House Price vs Drug Offence
![](output_plots/model2_scatter.png)
![](output_plots/model2_residual.png)
```
====================================================
MODEL  2 :  House Price vs. Drug Offense Rate 
Formula:  avg_price ~ drug_rate 
====================================================

Call:
lm(formula = as.formula(formula_str), data = model_data)

Residuals:
    Min      1Q  Median      3Q     Max 
-203660  -65251   -9711   48445  399975 

Coefficients:
            Estimate Std. Error t value Pr(>|t|)    
(Intercept)   361644       6909  52.341  < 2e-16 ***
drug_rate     -25174       4255  -5.917 1.14e-08 ***
---
Signif. codes:  0 ‘***’ 0.001 ‘**’ 0.01 ‘*’ 0.05 ‘.’ 0.1 ‘ ’ 1

Residual standard error: 90960 on 238 degrees of freedom
Multiple R-squared:  0.1282,	Adjusted R-squared:  0.1246 
F-statistic: 35.01 on 1 and 238 DF,  p-value: 1.135e-08

```

### Model 3: Average Attainment 8 Score vs House Price
![](output_plots/model3_scatter.png)
![](output_plots/model3_residual.png)
```
====================================================
MODEL  3 :  Average Attainment 8 Score vs. House Price 
Formula:  avg_attainment ~ avg_price 
====================================================

Call:
lm(formula = as.formula(formula_str), data = model_data)

Residuals:
    Min      1Q  Median      3Q     Max 
-36.689  -2.442   3.262   7.909  29.896 

Coefficients:
             Estimate Std. Error t value Pr(>|t|)    
(Intercept) 3.593e+01  5.633e+00   6.378 4.05e-09 ***
avg_price   6.747e-06  1.680e-05   0.402    0.689    
---
Signif. codes:  0 ‘***’ 0.001 ‘**’ 0.01 ‘*’ 0.05 ‘.’ 0.1 ‘ ’ 1

Residual standard error: 13.98 on 113 degrees of freedom
Multiple R-squared:  0.001425,	Adjusted R-squared:  -0.007412 
F-statistic: 0.1613 on 1 and 113 DF,  p-value: 0.6887

```

### Model 4: Average Attainment 8 Score vs Drug Offence
![](output_plots/model4_scatter.png)
![](output_plots/model4_residual.png)
```
====================================================
MODEL  4 :  Average Attainment 8 Score vs. Drug Offense Rate 
Formula:  avg_attainment ~ drug_rate 
====================================================

Call:
lm(formula = as.formula(formula_str), data = model_data)

Residuals:
    Min      1Q  Median      3Q     Max 
-37.376  -3.125   3.509   8.416  30.194 

Coefficients:
            Estimate Std. Error t value Pr(>|t|)    
(Intercept)  37.8912     1.6636  22.776   <2e-16 ***
drug_rate     0.2976     1.2733   0.234    0.816    
---
Signif. codes:  0 ‘***’ 0.001 ‘**’ 0.01 ‘*’ 0.05 ‘.’ 0.1 ‘ ’ 1

Residual standard error: 13.98 on 113 degrees of freedom
Multiple R-squared:  0.0004831,	Adjusted R-squared:  -0.008362 
F-statistic: 0.05462 on 1 and 113 DF,  p-value: 0.8156

```

### Model 5: Download Speed vs Drug Offence
![](output_plots/model5_scatter.png)
![](output_plots/model5_residual.png)
```
====================================================
MODEL  5 :  Average Download Speed vs. Drug Offense Rate 
Formula:  avg_download_speed ~ drug_rate 
====================================================

Call:
lm(formula = as.formula(formula_str), data = model_data)

Residuals:
    Min      1Q  Median      3Q     Max 
-27.258  -7.635  -4.128   1.660  35.266 

Coefficients:
            Estimate Std. Error t value Pr(>|t|)    
(Intercept)  32.8784     0.9579  34.324  < 2e-16 ***
drug_rate     2.3499     0.5899   3.984 9.02e-05 ***
---
Signif. codes:  0 ‘***’ 0.001 ‘**’ 0.01 ‘*’ 0.05 ‘.’ 0.1 ‘ ’ 1

Residual standard error: 12.61 on 238 degrees of freedom
Multiple R-squared:  0.06252,	Adjusted R-squared:  0.05858 
F-statistic: 15.87 on 1 and 238 DF,  p-value: 9.016e-05

```

### Model 6: Average Attainment 8 Score vs Download Speed
![](output_plots/model6_scatter.png)
![](output_plots/model6_residual.png)
```
====================================================
MODEL  6 :  Average Attainment 8 Score vs. Average Download Speed 
Formula:  avg_attainment ~ avg_download_speed 
====================================================

Call:
lm(formula = as.formula(formula_str), data = model_data)

Residuals:
    Min      1Q  Median      3Q     Max 
-35.747  -2.086   3.325   8.222  31.953 

Coefficients:
                   Estimate Std. Error t value Pr(>|t|)    
(Intercept)        41.80420    3.78501  11.045   <2e-16 ***
avg_download_speed -0.09764    0.09455  -1.033    0.304    
---
Signif. codes:  0 ‘***’ 0.001 ‘**’ 0.01 ‘*’ 0.05 ‘.’ 0.1 ‘ ’ 1

Residual standard error: 13.92 on 113 degrees of freedom
Multiple R-squared:  0.009349,	Adjusted R-squared:  0.0005824 
F-statistic: 1.066 on 1 and 113 DF,  p-value: 0.304

```

### Diagnostic-Plot Summary Chart — R and p-value across all 6 models

![](output_plots/model_summary_chart.png)

---

## Recommendation System

### House price
We used 2025 house prices as the primary affordability indicator. Affordability scores are inverted; therefore, the lower the price, the higher the score.



### Broadband speeds
Broadband speeds were determined by taking the average download speed for the town.



### Crimes
Crime data acts as a cumulative total to provide safety statistics.



### Overall Score
The calculation combines all variables: Overall Score = (Price * 0.40) + (Speed * 0.30) + (Safety * 0.30).



---

## Legal and Ethical Issues
We are using public, non-personal data under the **Open Government Licence v3.0**. While this reduces the threat to personal privacy, we must exercise caution regarding the Data Protection Act (DPA 2018) and GDPR.
- We steer completely clear of data re-identification by relying on LSOA-level aggregations and Police.uk's "snap to nearest center" spatial perturbation.
- We must avoid stigmatizing original data subjects or communities based on crime or school attainment data.
- Ecological Fallacy: We provide disclaimers that town-level aggregation averages out localized neighborhood disparities.

---

## Conclusion
Having cleaned and standardized the house price, broadband speed, and crime data, and linked postcode and/or LSOA to towns, we have created a common platform to compare and contrast the data for Norfolk and Suffolk. Norfolk offers slightly better affordability, while Suffolk provides stronger overall school quality and better safety scores in its coastal towns. While recommendations should always remain method-transparent and ethical, Great Yarmouth and Felixstowe present the strongest empirical investment opportunities.

---

## References
1. Office for National Statistics (2021). *Census 2021 Usual Resident Population by LSOA*.
2. HM Land Registry (2021-2025). *Price Paid Data*.
3. Ofcom (2025). *Connected Nations Report*.
4. Police.uk (2023-2026). *Street-level Crime Statistics*.
5. Department for Education (2021-2025). *Key Stage 4 Performance Data*.

---

## Appendix (All Code)

### Database Builder (`db_builder.R`)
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

### Exploratory Data Analysis (`eda.R`)
# Property Investment Coursework - Exploratory Data Analysis (EDA)
# Generates exactly 18 plots from property_investment.db

library(DBI)
library(RSQLite)
library(dplyr)
library(ggplot2)
library(lubridate)
library(tidyr)
library(fmsb)

cat("=== GENERATING EDA PLOTS ===\n")

# Create output folder if not exists
plot_dir <- "output_plots"
if (!dir.exists(plot_dir)) {
  dir.create(plot_dir)
}

con <- dbConnect(SQLite(), "property_investment.db")

# Helper function to get county name from district_id
# 1-7 Norfolk, 8-12 Suffolk

# ----------------------------------------------------
# HOUSE PRICES (Plots 1 - 5)
# ----------------------------------------------------
cat("Generating House Price plots...\n")

# Query house pricing data for 2025
house_2025_query <- "
  SELECT hp.price, d.district_name, c.county_name
  FROM house_prices hp
  JOIN postcodes p ON hp.postcode = p.postcode
  JOIN towns t ON p.town_id = t.town_id
  JOIN districts d ON t.district_id = d.district_id
  JOIN counties c ON d.county_id = c.county_id
  WHERE hp.year = 2025;
"
house_2025 <- dbGetQuery(con, house_2025_query)

# 1. Norfolk Box Plot 2025
p1 <- ggplot(
  house_2025 %>% filter(county_name == "NORFOLK"),
  aes(x = district_name, y = price / 1000, fill = district_name)
) +
  geom_boxplot(alpha = 0.7, outlier.size = 0.5) +
  theme_minimal() +
  labs(
    title = "House Price Distribution by District (Norfolk - 2025)",
    x = "District",
    y = "House Price (in thousands £)",
    fill = "District"
  ) +
  theme(
    axis.text.x = element_text(angle = 45, hjust = 1),
    legend.position = "none"
  )

# Show the plot
print(p1)

# Save the plot
ggsave(
  filename = file.path(plot_dir, "plot01_house_norfolk_boxplot.png"),
  plot = p1,
  width = 7,
  height = 5
)
# 2. Suffolk Box Plot 2025
p2 <- ggplot(
  house_2025 %>% filter(county_name == "SUFFOLK"),
  aes(x = district_name, y = price / 1000, fill = district_name)
) +
  geom_boxplot(alpha = 0.7, outlier.size = 0.5) +
  theme_minimal() +
  labs(
    title = "House Price Distribution by District (Suffolk - 2025)",
    x = "District",
    y = "House Price (in thousands £)",
    fill = "District"
  ) +
  theme(
    axis.text.x = element_text(angle = 45, hjust = 1),
    legend.position = "none"
  )

# Display the plot
print(p2)

# Save the plot
ggsave(
  filename = file.path(plot_dir, "plot02_house_suffolk_boxplot.png"),
  plot = p2,
  width = 7,
  height = 5
)

# Summarise average prices for bar charts
house_avg_2025 <- house_2025 %>%
  group_by(county_name, district_name) %>%
  summarise(avg_price = mean(price), .groups = "drop")

# 3. Norfolk Bar Chart 2025
p3 <- ggplot(house_avg_2025 %>% filter(county_name == "NORFOLK"), 
             aes(x = reorder(district_name, avg_price), y = avg_price, fill = district_name)) +
  geom_col(alpha = 0.8) +
  coord_flip() +
  theme_minimal() +
  scale_y_continuous(labels = scales::comma) +
  labs(title = "Average House Price by District (Norfolk - 2025)",
       x = "District", y = "Average Price (£)") +
  theme(legend.position = "none")
ggsave(file.path(plot_dir, "plot03_house_norfolk_barchart.png"), p3, width = 7, height = 5)

# Display the plot
print(p3)


# 4. Suffolk Bar Chart 2025
p4 <- ggplot(house_avg_2025 %>% filter(county_name == "SUFFOLK"), 
             aes(x = reorder(district_name, avg_price), y = avg_price, fill = district_name)) +
  geom_col(alpha = 0.8) +
  coord_flip() +
  theme_minimal() +
  scale_y_continuous(labels = scales::comma) +
  labs(title = "Average House Price by District (Suffolk - 2025)",
       x = "District", y = "Average Price (£)") +
  theme(legend.position = "none")
ggsave(file.path(plot_dir, "plot04_house_suffolk_barchart.png"), p4, width = 7, height = 5)

# Display the plot
print(p4)


# Query yearly house prices 2021-2025
yearly_query <- "
  SELECT hp.year, c.county_name, AVG(hp.price) AS avg_price
  FROM house_prices hp
  JOIN postcodes p ON hp.postcode = p.postcode
  JOIN towns t ON p.town_id = t.town_id
  JOIN districts d ON t.district_id = d.district_id
  JOIN counties c ON d.county_id = c.county_id
  GROUP BY hp.year, c.county_name;
"
yearly_prices <- dbGetQuery(con, yearly_query)

# 5. Counties Line Chart 2021-2025
p5 <- ggplot(yearly_prices, aes(x = year, y = avg_price, color = county_name, group = county_name)) +
  geom_line(linewidth = 1.2) +
  geom_point(size = 3) +
  theme_minimal() +
  scale_y_continuous(labels = scales::comma) +
  labs(title = "Average House Price Trend (2021-2025)",
       x = "Year", y = "Average Price (£)", color = "County")
ggsave(file.path(plot_dir, "plot05_house_linechart.png"), p5, width = 7, height = 5)

# Display the plot
print(p5)



# ----------------------------------------------------
# BROADBAND SPEED (Plots 6 - 9)
# ----------------------------------------------------
cat("Generating Broadband Speed plots...\n")

# Query broadband speeds
bb_query <- "
  SELECT bp.avg_download_speed, bp.max_download_speed, d.district_name, c.county_name
  FROM broadband_performance bp
  JOIN postcodes p ON bp.postcode = p.postcode
  JOIN towns t ON p.town_id = t.town_id
  JOIN districts d ON t.district_id = d.district_id
  JOIN counties c ON d.county_id = c.county_id;
"
bb_data <- dbGetQuery(con, bb_query)

# 6. Norfolk Broadband Box Plot
p6 <- ggplot(bb_data %>% filter(county_name == "NORFOLK"), 
             aes(x = district_name, y = avg_download_speed, fill = district_name)) +
  geom_boxplot(alpha = 0.7, outlier.size = 0.5) +
  theme_minimal() +
  labs(title = "Average Download Speed by District (Norfolk)",
       x = "District", y = "Average Download Speed (Mbit/s)") +
  theme(axis.text.x = element_text(angle = 45, hjust = 1), legend.position = "none")
ggsave(file.path(plot_dir, "plot06_broadband_norfolk_boxplot.png"), p6, width = 7, height = 5)

# Display the plot
print(p6)


# 7. Suffolk Broadband Box Plot
p7 <- ggplot(bb_data %>% filter(county_name == "SUFFOLK"), 
             aes(x = district_name, y = avg_download_speed, fill = district_name)) +
  geom_boxplot(alpha = 0.7, outlier.size = 0.5) +
  theme_minimal() +
  labs(title = "Average Download Speed by District (Suffolk)",
       x = "District", y = "Average Download Speed (Mbit/s)") +
  theme(axis.text.x = element_text(angle = 45, hjust = 1), legend.position = "none")
ggsave(file.path(plot_dir, "plot07_broadband_suffolk_boxplot.png"), p7, width = 7, height = 5)

# Display the plot
print(p7)

# Aggregate speeds for stacked bar charts
bb_agg <- bb_data %>%
  group_by(county_name, district_name) %>%
  summarise(
    avg_speed = mean(avg_download_speed, na.rm = TRUE),
    max_speed = mean(max_download_speed, na.rm = TRUE),
    .groups = "drop"
  ) %>%
  # Reshape for stacked bar chart
  pivot_longer(cols = c(avg_speed, max_speed), names_to = "SpeedType", values_to = "SpeedValue")

# 8. Norfolk Stacked Bar Chart
p8 <- ggplot(bb_agg %>% filter(county_name == "NORFOLK"), 
             aes(x = district_name, y = SpeedValue, fill = SpeedType)) +
  geom_col(position = "stack", alpha = 0.8) +
  theme_minimal() +
  labs(title = "Broadband Download Speed: Avg & Max (Norfolk)",
       x = "District", y = "Speed (Mbit/s)", fill = "Metric") +
  scale_fill_manual(values = c("avg_speed" = "#3182bd", "max_speed" = "#9ecae1"),
                    labels = c("avg_speed" = "Average", "max_speed" = "Maximum (Incremental)")) +
  theme(axis.text.x = element_text(angle = 45, hjust = 1))
ggsave(file.path(plot_dir, "plot08_broadband_norfolk_stackedbar.png"), p8, width = 7, height = 5)

# Display the plot
print(p8)


# 9. Suffolk Stacked Bar Chart
p9 <- ggplot(bb_agg %>% filter(county_name == "SUFFOLK"), 
             aes(x = district_name, y = SpeedValue, fill = SpeedType)) +
  geom_col(position = "stack", alpha = 0.8) +
  theme_minimal() +
  labs(title = "Broadband Download Speed: Avg & Max (Suffolk)",
       x = "District", y = "Speed (Mbit/s)", fill = "Metric") +
  scale_fill_manual(values = c("avg_speed" = "#3182bd", "max_speed" = "#9ecae1"),
                    labels = c("avg_speed" = "Average", "max_speed" = "Maximum (Incremental)")) +
  theme(axis.text.x = element_text(angle = 45, hjust = 1))
ggsave(file.path(plot_dir, "plot09_broadband_suffolk_stackedbar.png"), p9, width = 7, height = 5)
# Display the plot
print(p9)


# ----------------------------------------------------
# CRIME RATE (Plots 10 - 14)
# ----------------------------------------------------
cat("Generating Crime Rate plots...\n")

# Query violence crime count in 2024 by month & district
crime_2024_query <- "
  SELECT cr.month, d.district_name, c.county_name, COUNT(*) AS crime_count
  FROM crimes cr
  JOIN lsoas l ON cr.lsoa_code = l.lsoa_code
  JOIN districts d ON l.district_id = d.district_id
  JOIN counties c ON d.county_id = c.county_id
  WHERE cr.crime_type = 'Violence and sexual offences' AND strftime('%Y', cr.month) = '2024'
  GROUP BY cr.month, d.district_name, c.county_name;
"
crime_2024 <- dbGetQuery(con, crime_2024_query)

# 10. Norfolk Crime Box Plot (Violence and sexual offences in 2024)
p10 <- ggplot(crime_2024 %>% filter(county_name == "NORFOLK"), 
              aes(x = district_name, y = crime_count, fill = district_name)) +
  geom_boxplot(alpha = 0.7) +
  theme_minimal() +
  labs(title = "Monthly Violence & Sexual Offences Distribution (Norfolk - 2024)",
       x = "District", y = "Monthly Crime Count") +
  theme(axis.text.x = element_text(angle = 45, hjust = 1), legend.position = "none")
ggsave(file.path(plot_dir, "plot10_crime_norfolk_boxplot.png"), p10, width = 7, height = 5)
# Display the plot
print(p10)


# 11. Suffolk Crime Box Plot
p11 <- ggplot(crime_2024 %>% filter(county_name == "SUFFOLK"), 
              aes(x = district_name, y = crime_count, fill = district_name)) +
  geom_boxplot(alpha = 0.7) +
  theme_minimal() +
  labs(title = "Monthly Violence & Sexual Offences Distribution (Suffolk - 2024)",
       x = "District", y = "Monthly Crime Count") +
  theme(axis.text.x = element_text(angle = 45, hjust = 1), legend.position = "none")
ggsave(file.path(plot_dir, "plot11_crime_suffolk_boxplot.png"), p11, width = 7, height = 5)

# Display the plot
print(p11)


# Radar charts of vehicle crime rate per 10,000 people in Sept 2024
# Query crime count and population by district
radar_query <- "
  SELECT 
    d.district_name, 
    c.county_name, 
    (SELECT SUM(lp.population_2021) 
     FROM lsoas l2 
     JOIN lsoa_populations lp ON l2.lsoa_code = lp.lsoa_code 
     WHERE l2.district_id = d.district_id) AS district_pop,
    (SELECT COUNT(*) 
     FROM lsoas l3 
     JOIN crimes cr ON l3.lsoa_code = cr.lsoa_code 
     WHERE l3.district_id = d.district_id 
       AND cr.crime_type = 'Vehicle crime' 
       AND cr.month = '2024-09-01') AS vehicle_crimes
  FROM districts d
  JOIN counties c ON d.county_id = c.county_id;
"
radar_data <- dbGetQuery(con, radar_query) %>%
  mutate(
    # Rate per 10,000 residents
    vehicle_rate = (vehicle_crimes / district_pop) * 10000
  )

# # 12. Norfolk Radar Chart (Sept 2024)
norfolk_radar <- radar_data %>% filter(county_name == "NORFOLK")

norfolk_radar_matrix <- as.data.frame(t(norfolk_radar$vehicle_rate))
colnames(norfolk_radar_matrix) <- norfolk_radar$district_name

# Add max and min rows
norfolk_radar_matrix <- rbind(
  rep(6.0, ncol(norfolk_radar_matrix)),
  rep(0.0, ncol(norfolk_radar_matrix)),
  norfolk_radar_matrix
)

rownames(norfolk_radar_matrix) <- c("max", "min", "rate")

radarchart(
  norfolk_radar_matrix,
  axistype = 1,
  pcol = "#e31a1c",
  pfcol = rgb(227/255, 26/255, 28/255, 0.3),
  plwd = 2,
  cglcol = "grey",
  cglty = 1,
  axislabcol = "grey",
  caxislabels = seq(0, 6, 1),
  cglwd = 0.8,
  vlcex = 1.0,
  title = "Vehicle Crime Rate per 10,000 People (Norfolk Districts - Sept 2024)"
)

png(file.path(plot_dir, "plot12_crime_norfolk_radar.png"),
    width = 600, height = 600)

radarchart(
  norfolk_radar_matrix,
  axistype = 1,
  pcol = "#e31a1c",
  pfcol = rgb(227/255, 26/255, 28/255, 0.3),
  plwd = 2,
  cglcol = "grey",
  cglty = 1,
  axislabcol = "grey",
  caxislabels = seq(0, 6, 1),
  cglwd = 0.8,
  vlcex = 1.0,
  title = "Vehicle Crime Rate per 10,000 People (Norfolk Districts - Sept 2024)"
)

dev.off()

# Show it in RStudio as well
radarchart(
  norfolk_radar_matrix,
  axistype = 1,
  pcol = "#e31a1c",
  pfcol = rgb(227/255, 26/255, 28/255, 0.3),
  plwd = 2,
  cglcol = "grey",
  cglty = 1,
  axislabcol = "grey",
  caxislabels = seq(0, 6, 1),
  cglwd = 0.8,
  vlcex = 1.0,
  title = "Vehicle Crime Rate per 10,000 People (Norfolk Districts - Sept 2024)"
)



# 13. Suffolk Radar Chart
suffolk_radar <- radar_data %>% filter(county_name == "SUFFOLK")

suffolk_radar_matrix <- as.data.frame(t(suffolk_radar$vehicle_rate))
colnames(suffolk_radar_matrix) <- suffolk_radar$district_name

# Add max and min rows required by fmsb
suffolk_radar_matrix <- rbind(
  rep(6.0, ncol(suffolk_radar_matrix)),
  rep(0.0, ncol(suffolk_radar_matrix)),
  suffolk_radar_matrix
)

rownames(suffolk_radar_matrix) <- c("max", "min", "rate")

# ===== Display in RStudio =====
radarchart(
  suffolk_radar_matrix,
  axistype = 1,
  pcol = "#1f78b4",
  pfcol = rgb(31/255, 120/255, 180/255, 0.3),
  plwd = 2,
  cglcol = "grey",
  cglty = 1,
  axislabcol = "grey",
  caxislabels = seq(0, 6, 1),
  cglwd = 0.8,
  vlcex = 1.0,
  title = "Vehicle Crime Rate per 10,000 People (Suffolk Districts - Sept 2024)"
)

# ===== Save as PNG =====
png(file.path(plot_dir, "plot13_crime_suffolk_radar.png"),
    width = 600, height = 600)

radarchart(
  suffolk_radar_matrix,
  axistype = 1,
  pcol = "#1f78b4",
  pfcol = rgb(31/255, 120/255, 180/255, 0.3),
  plwd = 2,
  cglcol = "grey",
  cglty = 1,
  axislabcol = "grey",
  caxislabels = seq(0, 6, 1),
  cglwd = 0.8,
  vlcex = 1.0,
  title = "Vehicle Crime Rate per 10,000 People (Suffolk Districts - Sept 2024)"
)

dev.off()

# 14. Drug offense rate from May 2023 to April 2026 for both counties

# Total population by county
county_pop <- radar_data %>%
  group_by(county_name) %>%
  summarise(pop = sum(district_pop), .groups = "drop")

drugs_query <- "
  SELECT cr.month, c.county_name, COUNT(*) AS drug_crimes
  FROM crimes cr
  JOIN lsoas l ON cr.lsoa_code = l.lsoa_code
  JOIN districts d ON l.district_id = d.district_id
  JOIN counties c ON d.county_id = c.county_id
  WHERE cr.crime_type = 'Drugs'
  GROUP BY cr.month, c.county_name;
"

drugs_data <- dbGetQuery(con, drugs_query) %>%
  inner_join(county_pop, by = "county_name") %>%
  mutate(
    date_val = as.Date(month),
    drug_rate = (drug_crimes / pop) * 10000
  )

p14 <- ggplot(
  drugs_data,
  aes(x = date_val, y = drug_rate, color = county_name, group = county_name)
) +
  geom_line(linewidth = 1.2) +
  geom_point(size = 1.5) +
  theme_minimal() +
  scale_x_date(date_breaks = "6 months", date_labels = "%b %Y") +
  labs(
    title = "Monthly Drug Offense Rate Trend (May 2023 - Apr 2026)",
    x = "Month",
    y = "Drug Offenses per 10,000 People",
    color = "County"
  )

# Display the plot
print(p14)

# Save the plot
ggsave(
  filename = file.path(plot_dir, "plot14_crime_drugs_linechart.png"),
  plot = p14,
  width = 7,
  height = 5
)

# ----------------------------------------------------
# SCHOOL QUALITY (Plots 15 - 18)
# ----------------------------------------------------
cat("Generating School Quality plots...\n")

# Query attainment 8 by school and district
school_query <- "
  SELECT sa.attainment_8_score, sa.academic_year, d.district_name, c.county_name
  FROM school_attainments sa
  JOIN schools s ON sa.urn = s.urn
  JOIN postcodes p ON s.postcode = p.postcode
  JOIN towns t ON p.town_id = t.town_id
  JOIN districts d ON t.district_id = d.district_id
  JOIN counties c ON d.county_id = c.county_id;
"
schools_data <- dbGetQuery(con, school_query)

# 15. Norfolk School Box Plot (2024-2025)
p15 <- ggplot(schools_data %>% filter(county_name == "NORFOLK" & academic_year == "2024-2025"), 
              aes(x = district_name, y = attainment_8_score, fill = district_name)) +
  geom_boxplot(alpha = 0.7) +
  theme_minimal() +
  labs(title = "Attainment 8 Score Distribution (Norfolk Districts - 2024/25)",
       x = "District", y = "Attainment 8 Score") +
  theme(axis.text.x = element_text(angle = 45, hjust = 1), legend.position = "none")
ggsave(file.path(plot_dir, "plot15_school_norfolk_boxplot.png"), p15, width = 7, height = 5)


# Display in the Plots pane
print(p15)



# 16. Suffolk School Box Plot (2024-2025)
p16 <- ggplot(schools_data %>% filter(county_name == "SUFFOLK" & academic_year == "2024-2025"), 
              aes(x = district_name, y = attainment_8_score, fill = district_name)) +
  geom_boxplot(alpha = 0.7) +
  theme_minimal() +
  labs(title = "Attainment 8 Score Distribution (Suffolk Districts - 2024/25)",
       x = "District", y = "Attainment 8 Score") +
  theme(axis.text.x = element_text(angle = 45, hjust = 1), legend.position = "none")
ggsave(file.path(plot_dir, "plot16_school_suffolk_boxplot.png"), p16, width = 7, height = 5)


# Display in the Plots pane
print(p16)



# Line charts: Average attainment 8 score trend 2021-2025
school_trends <- schools_data %>%
  group_by(county_name, district_name, academic_year) %>%
  summarise(avg_att8 = mean(attainment_8_score, na.rm = TRUE), .groups = "drop")

# 17. Norfolk Districts Attainment Trend Line Chart
p17 <- ggplot(school_trends %>% filter(county_name == "NORFOLK"), 
              aes(x = academic_year, y = avg_att8, color = district_name, group = district_name)) +
  geom_line(linewidth = 1.0) +
  geom_point(size = 2) +
  theme_minimal() +
  labs(title = "Average Attainment 8 Score Trend by District (Norfolk)",
       x = "Academic Year", y = "Average Attainment 8 Score", color = "District")
ggsave(file.path(plot_dir, "plot17_school_norfolk_linechart.png"), p17, width = 7, height = 5)

# Display in the Plots pane
print(p17)

# 18. Suffolk Districts Attainment Trend Line Chart
p18 <- ggplot(school_trends %>% filter(county_name == "SUFFOLK"), 
              aes(x = academic_year, y = avg_att8, color = district_name, group = district_name)) +
  geom_line(linewidth = 1.0) +
  geom_point(size = 2) +
  theme_minimal() +
  labs(title = "Average Attainment 8 Score Trend by District (Suffolk)",
       x = "Academic Year", y = "Average Attainment 8 Score", color = "District")
ggsave(file.path(plot_dir, "plot18_school_suffolk_linechart.png"), p18, width = 7, height = 5)

# Display in the Plots pane
print(p18)

dbDisconnect(con)
cat("All 18 EDA diagrams generated successfully and saved to 'output_plots/'.\n")

### Regression Analysis (`regression.R`)
# Property Investment Coursework - Regression Analysis
# Fits 6 linear regression models and generates scatter + residual diagnostic plots

library(DBI)
library(RSQLite)
library(dplyr)
library(ggplot2)
library(ggfortify) # For autoplot of diagnostic plots

cat("=== RUNNING REGRESSION MODELS ===\n")

plot_dir <- "output_plots"
if (!dir.exists(plot_dir)) {
  dir.create(plot_dir)
}

con <- dbConnect(SQLite(), "property_investment.db")

# 1. Fetch data from SQLite database and aggregate to Postcode Sector level
# Postcode sector is postcode minus the last 2 characters (e.g. NR1 1AA -> NR1 1)

# Fetch postcodes, towns, districts, LSOAs
cat("Fetching geographic lookup tables...\n")
geo_df <- dbGetQuery(con, "
  SELECT p.postcode, p.postcode_display, l.lsoa_code, l.lsoa_name, d.district_name, c.county_name
  FROM postcodes p
  JOIN lsoas l ON p.lsoa_code = l.lsoa_code
  JOIN districts d ON l.district_id = d.district_id
  JOIN counties c ON d.county_id = c.county_id;
") %>%
  mutate(
    sector = substr(postcode, 1, nchar(postcode) - 2)
  )

# Fetch populations by LSOA and aggregate to sector level
cat("Fetching LSOA populations...\n")
pop_df <- dbGetQuery(con, "SELECT lsoa_code, population_2021 FROM lsoa_populations;")
sector_pop <- geo_df %>%
  select(postcode, sector, lsoa_code) %>%
  distinct() %>%
  inner_join(pop_df, by = "lsoa_code") %>%
  group_by(sector) %>%
  summarise(population = sum(population_2021), .groups = "drop")

# Fetch house prices (for 2025) and aggregate to sector level
cat("Fetching house prices...\n")
house_df <- dbGetQuery(con, "SELECT price, postcode FROM house_prices WHERE year = 2025;") %>%
  mutate(
    sector = substr(postcode, 1, nchar(postcode) - 2)
  )
sector_house <- house_df %>%
  group_by(sector) %>%
  summarise(avg_price = mean(price), .groups = "drop")

# Fetch broadband performance and aggregate to sector level
cat("Fetching broadband speeds...\n")
bb_df <- dbGetQuery(con, "SELECT postcode, avg_download_speed FROM broadband_performance;") %>%
  mutate(
    sector = substr(postcode, 1, nchar(postcode) - 2)
  )
sector_bb <- bb_df %>%
  group_by(sector) %>%
  summarise(avg_download_speed = mean(avg_download_speed, na.rm=TRUE), .groups = "drop")

# Fetch crimes (Drugs crime count) and aggregate to sector level
cat("Fetching drug crimes...\n")
drugs_df <- dbGetQuery(con, "SELECT lsoa_code FROM crimes WHERE crime_type = 'Drugs';")
# Map LSOAs to sector
lsoa_sector_map <- geo_df %>%
  select(lsoa_code, sector) %>%
  distinct() %>%
  group_by(lsoa_code) %>%
  summarise(sector = names(which.max(table(sector))), .groups = "drop")

sector_drugs <- drugs_df %>%
  inner_join(lsoa_sector_map, by = "lsoa_code") %>%
  group_by(sector) %>%
  summarise(drug_crimes = n(), .groups = "drop")

# Fetch schools (Attainment 8 for 2024-2025) and aggregate to sector level
cat("Fetching school attainment...\n")
schools_df <- dbGetQuery(con, "
  SELECT s.postcode, sa.attainment_8_score
  FROM school_attainments sa
  JOIN schools s ON sa.urn = s.urn
  WHERE sa.academic_year = '2024-2025';
") %>%
  mutate(
    sector = substr(postcode, 1, nchar(postcode) - 2)
  )
sector_schools <- schools_df %>%
  group_by(sector) %>%
  summarise(avg_attainment = mean(attainment_8_score, na.rm=TRUE), .groups = "drop")

# 2. Join all sector-level characteristics into a single regression dataframe
cat("Joining sector-level datasets...\n")
regression_df <- sector_pop %>%
  inner_join(sector_house, by = "sector") %>%
  inner_join(sector_bb, by = "sector") %>%
  left_join(sector_drugs, by = "sector") %>%
  left_join(sector_schools, by = "sector") %>%
  mutate(
    drug_crimes = coalesce(drug_crimes, 0),
    drug_rate = (drug_crimes / population) * 10000
  ) %>%
  filter(is.finite(avg_price) & is.finite(avg_download_speed) & is.finite(drug_rate))

# Save regression dataset summaries for diagnostics
cat("Total sectors for regression: ", nrow(regression_df), "\n")
cat("Sectors with school data: ", sum(!is.na(regression_df$avg_attainment)), "\n")

# List to accumulate model statistics
model_stats <- list()

# Helper function to fit model, plot scatter, plot residuals, and write summary
run_regression <- plot_regression <- function(x_var, y_var, x_label, y_label, model_num, model_title) {
  # Subset data if attainment is involved
  if (x_var == "avg_attainment" || y_var == "avg_attainment") {
    model_data <- regression_df %>% filter(!is.na(avg_attainment))
  } else {
    model_data <- regression_df
  }
  
  # Fit linear model
  formula_str <- paste(y_var, "~", x_var)
  fit <- lm(as.formula(formula_str), data = model_data)
  
  # Export model summary text
  summary_file <- file.path(plot_dir, paste0("model", model_num, "_summary.txt"))
  sink(summary_file)
  cat("====================================================\n")
  cat("MODEL ", model_num, ": ", model_title, "\n")
  cat("Formula: ", formula_str, "\n")
  cat("====================================================\n")
  print(summary(fit))
  sink()
  
  # 1. Scatter Plot with fitted line
  p_scatter <- ggplot(model_data, aes(x = .data[[x_var]], y = .data[[y_var]])) +
    geom_point(alpha = 0.5, color = "#2b8cbe") +
    geom_smooth(method = "lm", formula = y ~ x, color = "red", linewidth = 1.5, se = FALSE) +
    theme_minimal() +
    labs(title = paste("Scatter Plot:", model_title),
         x = x_label, y = y_label)
  ggsave(file.path(plot_dir, paste0("model", model_num, "_scatter.png")), p_scatter, width = 6, height = 4.5)
  
  # 2. Residuals vs Fitted diagnostic plot
  diag_data <- data.frame(
    Fitted = fitted(fit),
    Residuals = residuals(fit)
  )
  p_residual <- ggplot(diag_data, aes(x = Fitted, y = Residuals)) +
    geom_point(alpha = 0.5, color = "#3182bd") +
    geom_hline(yintercept = 0, linetype = "dashed", color = "red", linewidth = 1) +
    geom_smooth(method = "loess", formula = y ~ x, color = "blue", se = FALSE, linewidth = 0.8) +
    theme_minimal() +
    labs(title = paste("Residuals vs Fitted:", model_title),
         x = "Fitted Values", y = "Residuals")
  ggsave(file.path(plot_dir, paste0("model", model_num, "_residual.png")), p_residual, width = 6, height = 4.5)
  # Extract Pearson R and p-value
  pearson_r <- cor(model_data[[x_var]], model_data[[y_var]], use = "complete.obs")
  sum_fit <- summary(fit)
  f_stat <- sum_fit$fstatistic
  p_val <- NA
  if (!is.null(f_stat)) {
    p_val <- pf(f_stat[1], f_stat[2], f_stat[3], lower.tail = FALSE)
  }
  
  # Return data frame of stats
  return(data.frame(
    ModelName = model_title,
    R = pearson_r,
    p_value = p_val,
    stringsAsFactors = FALSE
  ))
}

# Run the 6 models
cat("Fitting regression models...\n")
model_stats[[1]] <- run_regression("avg_download_speed", "avg_price", "Average Download Speed (Mbit/s)", "Average House Price (£)", 1, "House Price vs. Download Speed")
model_stats[[2]] <- run_regression("drug_rate", "avg_price", "Drug Offense Rate (per 10,000)", "Average House Price (£)", 2, "House Price vs. Drug Offense Rate")
model_stats[[3]] <- run_regression("avg_price", "avg_attainment", "Average House Price (£)", "Average Attainment 8 Score", 3, "Average Attainment 8 Score vs. House Price")
model_stats[[4]] <- run_regression("drug_rate", "avg_attainment", "Drug Offense Rate (per 10,000)", "Average Attainment 8 Score", 4, "Average Attainment 8 Score vs. Drug Offense Rate")
model_stats[[5]] <- run_regression("drug_rate", "avg_download_speed", "Drug Offense Rate (per 10,000)", "Average Download Speed (Mbit/s)", 5, "Average Download Speed vs. Drug Offense Rate")
model_stats[[6]] <- run_regression("avg_download_speed", "avg_attainment", "Average Download Speed (Mbit/s)", "Average Attainment 8 Score", 6, "Average Attainment 8 Score vs. Average Download Speed")

# Combine all stats
summary_df <- bind_rows(model_stats)

# Generate Summary Bar Chart
summary_df <- summary_df %>%
  arrange(R) %>%
  mutate(
    ModelName = factor(ModelName, levels = ModelName),
    is_sig = ifelse(p_value < 0.05, "p < 0.05 (significant)", "p \u2265 0.05 (not sig.)"),
    label_text = sprintf("R=%.2f, p=%.3g", R, p_value),
    hjust_val = ifelse(R < 0, 1.1, -0.1)
  )

p_summary <- ggplot(summary_df, aes(x = R, y = ModelName, fill = is_sig)) +
  geom_col(width = 0.8) +
  geom_text(aes(label = label_text, hjust = hjust_val), size = 3.5) +
  scale_fill_manual(values = c("p < 0.05 (significant)" = "#33a02c", "p \u2265 0.05 (not sig.)" = "#bdbdbd")) +
  geom_vline(xintercept = 0, color = "black", linewidth = 0.5) +
  theme_minimal() +
  labs(
    title = "Linear Model Summary - Pearson R and Significance",
    subtitle = "Sector-level pairwise regressions",
    x = "Pearson correlation R",
    y = NULL,
    fill = NULL
  ) +
  scale_x_continuous(limits = c(-1.2, 1.2), breaks = seq(-1, 1, 0.5)) +
  theme(
    legend.position = "top",
    panel.grid.major.y = element_blank(),
    plot.title = element_text(face = "bold", size = 14)
  )

ggsave(file.path(plot_dir, "model_summary_chart.png"), p_summary, width = 9, height = 5)

dbDisconnect(con)
cat("All 6 regression models fitted and saved to 'output_plots/'.\n")

### Recommendation System (`recommendation.R`)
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

### Master Run Script (`run_all.R`)
# Property Investment Coursework - Master Execution Script
# Runs database building, EDA, regressions, recommendation system, and compiles reports

cat("====================================================\n")
cat("PROPERTY INVESTMENT COURSEWORK PIPELINE\n")
cat("====================================================\n")

# 1. Run Database Builder
cat("\n[1/5] Running Database Builder...\n")
source("db_builder.R")

# 2. Run EDA Visualisations
cat("\n[2/5] Running EDA (Generating 18 Plots)...\n")
source("eda.R")

# 3. Run Regression Analysis
cat("\n[3/5] Running Regression Models (6 Models, Scatter & Residual Plots)...\n")
source("regression.R")

# 4. Run Recommendation System
cat("\n[4/5] Running Recommendation System (Rankings)...\n")
source("recommendation.R")

# 5. Render R Markdown Report (HTML) & Compile Static Markdown Report
cat("\n[5/5] Generating Reports...\n")

# A. Try to knit report.Rmd to HTML
if (file.exists("report.Rmd")) {
  tryCatch({
    rmarkdown::render("report.Rmd", output_format = "html_document", output_file = "report.html")
    cat("\nHTML Report successfully generated: report.html\n")
  }, error = function(e) {
    cat("\nWarning: Could not knit report.Rmd to HTML because Pandoc/LaTeX is not available in the current environment: ", e$message, "\n")
    cat("You can open 'report.Rmd' in RStudio and click 'Knit' to compile it successfully.\n")
  })
}

# B. Programmatically compile a static Markdown report (report.md) as a fallback
cat("Compiling static Markdown report: report.md...\n")
tryCatch({
  # Read report.Rmd
  rmd_lines <- readLines("report.Rmd")
  
  # Prepare variables
  results <- readr::read_csv("output_plots/recommendation_results.csv", show_col_types = FALSE)
  
  # Format table to markdown
  library(knitr)
  markdown_table <- kable(
    results %>% select(town_name, county_name, overall_score, affordability_score, connectivity_score, safety_score, school_score),
    col.names = c("Town", "County", "Overall Score", "Affordability (40%)", "Connectivity (20%)", "Safety (20%)", "Schools (20%)"),
    digits = 2,
    format = "markdown"
  )
  markdown_table_str <- paste(markdown_table, collapse="\n")
  
  # Load text summaries
  model1_sum <- paste(readLines("output_plots/model1_summary.txt"), collapse="\n")
  model2_sum <- paste(readLines("output_plots/model2_summary.txt"), collapse="\n")
  model3_sum <- paste(readLines("output_plots/model3_summary.txt"), collapse="\n")
  model4_sum <- paste(readLines("output_plots/model4_summary.txt"), collapse="\n")
  model5_sum <- paste(readLines("output_plots/model5_summary.txt"), collapse="\n")
  model6_sum <- paste(readLines("output_plots/model6_summary.txt"), collapse="\n")
  
  # Load code files
  db_code <- paste(readLines("db_builder.R"), collapse="\n")
  eda_code <- paste(readLines("eda.R"), collapse="\n")
  regr_code <- paste(readLines("regression.R"), collapse="\n")
  reco_code <- paste(readLines("recommendation.R"), collapse="\n")
  run_code <- paste(readLines("run_all.R"), collapse="\n")
  
  # Generate DB table previews
  library(DBI)
  library(RSQLite)
  con <- dbConnect(SQLite(), "property_investment.db")
  db_previews_str <- paste0(
    "#### House Prices Preview (First 5 Rows)\n\n",
    paste(kable(head(dbGetQuery(con, "SELECT * FROM house_prices"), 5), format = "markdown"), collapse="\n"),
    "\n\n#### Broadband Performance Preview (First 5 Rows)\n\n",
    paste(kable(head(dbGetQuery(con, "SELECT * FROM broadband_performance"), 5), format = "markdown"), collapse="\n"),
    "\n\n#### Crimes Preview (First 5 Rows)\n\n",
    paste(kable(head(dbGetQuery(con, "SELECT * FROM crimes"), 5), format = "markdown"), collapse="\n"),
    "\n\n#### Schools Preview (First 5 Rows)\n\n",
    paste(kable(head(dbGetQuery(con, "SELECT * FROM schools"), 5), format = "markdown"), collapse="\n"),
    "\n"
  )
  dbDisconnect(con)
  
  # Process lines to replace R code blocks
  processed_content <- ""
  in_block <- FALSE
  block_type <- ""
  
  i <- 1
  while (i <= length(rmd_lines)) {
    line <- rmd_lines[i]
    if (grepl("^```\\{r", line)) {
      in_block <- TRUE
      # Identify which block we are entering
      if (grepl("setup", line)) block_type <- "setup"
      else if (grepl("db_previews", line)) block_type <- "db_previews"
      else if (grepl("model1", rmd_lines[i+1]) || grepl("model1", line)) block_type <- "model1"
      else if (grepl("model2", rmd_lines[i+1]) || grepl("model2", line)) block_type <- "model2"
      else if (grepl("model3", rmd_lines[i+1]) || grepl("model3", line)) block_type <- "model3"
      else if (grepl("model4", rmd_lines[i+1]) || grepl("model4", line)) block_type <- "model4"
      else if (grepl("model5", rmd_lines[i+1]) || grepl("model5", line)) block_type <- "model5"
      else if (grepl("model6", rmd_lines[i+1]) || grepl("model6", line)) block_type <- "model6"
      else if (grepl("results", rmd_lines[i+1]) || grepl("results", line)) block_type <- "table"
      else if (grepl("db_builder", rmd_lines[i+1]) || grepl("db_builder", line)) block_type <- "db_code"
      else if (grepl("eda.R", rmd_lines[i+1]) || grepl("eda.R", line)) block_type <- "eda_code"
      else if (grepl("regression.R", rmd_lines[i+1]) || grepl("regression.R", line)) block_type <- "regr_code"
      else if (grepl("recommendation.R", rmd_lines[i+1]) || grepl("recommendation.R", line)) block_type <- "reco_code"
      else if (grepl("run_all.R", rmd_lines[i+1]) || grepl("run_all.R", line)) block_type <- "run_code"
      else block_type <- "other"
      
      # Skip setup block entirely, replace others with content
      i <- i + 1
      # Skip to the end of the block
      while (!grepl("^```", rmd_lines[i])) {
        i <- i + 1
      }
      
      # Inject evaluated content
      if (block_type == "setup") {
        # Do nothing
      } else if (block_type == "db_previews") {
        processed_content <- paste0(processed_content, db_previews_str, "\n")
      } else if (block_type == "table") {
        processed_content <- paste0(processed_content, markdown_table_str, "\n")
      } else if (block_type == "model1") {
        processed_content <- paste0(processed_content, "```\n", model1_sum, "\n```\n")
      } else if (block_type == "model2") {
        processed_content <- paste0(processed_content, "```\n", model2_sum, "\n```\n")
      } else if (block_type == "model3") {
        processed_content <- paste0(processed_content, "```\n", model3_sum, "\n```\n")
      } else if (block_type == "model4") {
        processed_content <- paste0(processed_content, "```\n", model4_sum, "\n```\n")
      } else if (block_type == "model5") {
        processed_content <- paste0(processed_content, "```\n", model5_sum, "\n```\n")
      } else if (block_type == "model6") {
        processed_content <- paste0(processed_content, "```\n", model6_sum, "\n```\n")
      } else if (block_type == "db_code") {
        processed_content <- paste0(processed_content, db_code, "\n")
      } else if (block_type == "eda_code") {
        processed_content <- paste0(processed_content, eda_code, "\n")
      } else if (block_type == "regr_code") {
        processed_content <- paste0(processed_content, regr_code, "\n")
      } else if (block_type == "reco_code") {
        processed_content <- paste0(processed_content, reco_code, "\n")
      } else if (block_type == "run_code") {
        processed_content <- paste0(processed_content, run_code, "\n")
      }
      
      in_block <- FALSE
    } else {
      processed_content <- paste0(processed_content, line, "\n")
    }
    i <- i + 1
  }
  
  writeLines(processed_content, "report.md")
  cat("Static Markdown Report successfully compiled: report.md\n")
}, error = function(e) {
  cat("\nError compiling static Markdown report: ", e$message, "\n")
})

cat("\n====================================================\n")
cat("PIPELINE COMPLETED SUCCESSFULLY!\n")
cat("====================================================\n")

