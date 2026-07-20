# ============================================================
#  VIDEO NARRATION SCRIPT
#  "Property Investment Analysis — Norfolk vs Suffolk"
#  Duration: 10–15 minutes  |  Data Science Coursework
# ============================================================

# ┌──────────────────────────────────────────────────────────┐
# │  SECTION 1 — INTRODUCTION  (0:00 – 1:30)                │
# └──────────────────────────────────────────────────────────┘

# [ON SCREEN: Show the RStudio window with RUN_ALL.R open]

# NARRATION:
# "Hello and welcome. In this video I will walk you through
#  my Data Science coursework project — a comparative property
#  investment analysis of Norfolk and Suffolk.
#
#  The goal of this project is to help my international friends
#  decide which town in Norfolk or Suffolk is the best place
#  to invest in property — based on four key factors:
#
#  Number one — House prices and affordability.
#  Number two — Broadband internet speed.
#  Number three — Crime rate and safety.
#  And number four — School quality, measured by Attainment 8 scores.
#
#  The entire project is built using R programming language,
#  and all data is stored in a 3NF normalised SQLite database.
#  Everything runs from a single master script called RUN_ALL.R."

# ┌──────────────────────────────────────────────────────────┐
# │  SECTION 2 — PROJECT STRUCTURE  (1:30 – 2:30)           │
# └──────────────────────────────────────────────────────────┘

# [ON SCREEN: Show the file panel in RStudio — list all .R files]

# NARRATION:
# "Let me quickly show you the project structure.
#  We have five main R scripts:
#
#  db_builder.R       — builds our SQLite database from raw data
#  eda.R              — generates all 18 exploratory charts
#  regression.R       — runs 6 linear regression models
#  recommendation.R   — scores each town and picks the top 3
#  RUN_ALL.R          — the master script that runs everything
#
#  We also have separate EDA scripts for each topic:
#  EDA_House_Price.R, EDA_Broadband.R, EDA_Crime.R, EDA_School.R
#
#  And our cleaned data is stored in the Clean_code folder,
#  with CSVs for house prices, broadband, crime, school, and
#  a merged dataset combining everything together."

# ┌──────────────────────────────────────────────────────────┐
# │  SECTION 3 — DATA SOURCES  (2:30 – 3:30)                │
# └──────────────────────────────────────────────────────────┘

# [ON SCREEN: Show Clean_code/ folder contents]

# NARRATION:
# "All data comes from official UK Government sources.
#
#  House prices are from the Land Registry Price Paid dataset
#  — covering all property transactions from 2021 to 2025.
#
#  Broadband speed data comes from Ofcom's Connected Nations report,
#  giving us average and maximum download speeds per postcode.
#
#  Crime data is from the Police UK open data portal —
#  36 months of crime records across all LSOAs in Norfolk and Suffolk.
#
#  School quality data uses the Department for Education's
#  Attainment 8 scores — a standard measure of secondary school
#  performance — from academic years 2021-22 to 2024-25.
#
#  Population data comes from the ONS 2021 Census, which we use
#  to calculate crime rates per 10,000 people."

# ┌──────────────────────────────────────────────────────────┐
# │  SECTION 4 — DATABASE & DATA CLEANING  (3:30 – 5:00)    │
# └──────────────────────────────────────────────────────────┘

# [ON SCREEN: Open db_builder.R — show the districts definition around line 61]

# NARRATION:
# "The first script is db_builder.R — this builds our database.
#
#  At the top, we define our 12 target districts —
#  7 in Norfolk and 5 in Suffolk. These are the current
#  local authority districts after the 2019 boundary changes,
#  where Suffolk went from 7 districts down to 5.
#
#  We focus on the main towns in each district — places like
#  Norwich, Great Yarmouth, Ipswich and Felixstowe.
#  These were chosen because they are the largest population
#  centres and have the most complete data across all four
#  characteristics we are measuring."

# [ON SCREEN: Scroll to show the postcode lookup filtering — around line 84]

# NARRATION:
# "We load the ONS postcode lookup file — a large 400MB CSV
#  that maps every UK postcode to its LSOA, district, and county.
#  We filter this to keep only Norfolk and Suffolk postcodes.
#
#  The database is structured in Third Normal Form — meaning
#  every piece of data is stored in exactly one place,
#  and tables are linked together using foreign keys.
#  We have 13 tables: counties, districts, towns, postcodes,
#  LSOAs, populations, house prices, broadband performance,
#  broadband coverage, crimes, schools, school attainments,
#  and a sequence table."

# ┌──────────────────────────────────────────────────────────┐
# │  SECTION 5 — EDA: HOUSE PRICES  (5:00 – 7:00)           │
# └──────────────────────────────────────────────────────────┘

# [ON SCREEN: Open eda.R. Run it or show the output plots folder]

# NARRATION:
# "Now let's look at the Exploratory Data Analysis.
#  The eda.R script produces 18 diagrams across our four topics.
#  Let me highlight the key ones."

# [ON SCREEN: Open plot01_house_norfolk_boxplot.png]

# NARRATION:
# "Plot 1 — the Norfolk house price boxplot for 2025.
#  Each box shows the distribution of prices across all
#  transactions in that district. South Norfolk has the
#  highest median prices, while Great Yarmouth and Breckland
#  are the most affordable.
#
#  Plot 2 shows the same for Suffolk. Babergh has the
#  highest prices, and Ipswich is the most competitive."

# [ON SCREEN: Open plot05_house_linechart.png]

# NARRATION:
# "Plot 5 shows the price trend from 2021 to 2025.
#  Both counties follow a similar pattern — prices peaked
#  around 2022-2023 and have slightly stabilised since.
#  Suffolk consistently sits above Norfolk on average price."

# ┌──────────────────────────────────────────────────────────┐
# │  SECTION 6 — EDA: BROADBAND & CRIME  (7:00 – 8:30)      │
# └──────────────────────────────────────────────────────────┘

# [ON SCREEN: Open plot08_broadband_norfolk_stackedbar.png]

# NARRATION:
# "Moving to broadband — plots 8 and 9 show the stacked bar
#  charts of average and maximum download speed by district.
#  The blue bars show average speed, and the lighter bars
#  show maximum. Norwich and Ipswich lead in both counties
#  for connectivity."

# [ON SCREEN: Open plot12_crime_norfolk_radar.png]

# NARRATION:
# "For crime, plots 12 and 13 are radar charts showing
#  vehicle crime rate per 10,000 people in each district.
#  The radar shape makes it easy to see which districts
#  have higher crime across multiple categories.
#  Great Yarmouth and Norwich show the largest areas on
#  the Norfolk radar — indicating higher crime rates."

# [ON SCREEN: Open plot14_crime_drugs_linechart.png]

# NARRATION:
# "Plot 14 shows the drug offence rate from May 2023
#  to April 2026 for both counties on a single chart.
#  This is a key trend line — we can see how drug-related
#  crime has changed over time and compare counties directly."

# ┌──────────────────────────────────────────────────────────┐
# │  SECTION 7 — LINEAR REGRESSION  (8:30 – 10:30)          │
# └──────────────────────────────────────────────────────────┘

# [ON SCREEN: Open regression.R — show the save_scatter function]

# NARRATION:
# "Now for the statistical modelling. We run 6 linear
#  regression models. Each model has three outputs:
#  a scatter plot with the regression line, a residual
#  diagnostic plot, and a text summary with R-squared
#  and p-values."

# [ON SCREEN: Open model1_scatter.png]

# NARRATION:
# "Model 1 tests: does download speed predict house price?
#  The blue dots are Norfolk towns, orange are Suffolk.
#  The dashed line is our fitted regression.
#  The R-squared value shown in the corner tells us how
#  well speed explains price variation."

# [ON SCREEN: Open model1_residual.png]

# NARRATION:
# "The residual plot checks our model assumptions.
#  We want the points scattered randomly around the red
#  dashed line at zero. If they show a pattern, it means
#  the relationship is not linear."

# [ON SCREEN: Open model_summary_chart.png]

# NARRATION:
# "This summary chart compares R-squared across all 6 models.
#  It helps us quickly see which relationships are strongest.
#  Models marked with three stars are statistically significant
#  at the 99.9% confidence level."

# ┌──────────────────────────────────────────────────────────┐
# │  SECTION 8 — RECOMMENDATION SYSTEM  (10:30 – 12:30)     │
# └──────────────────────────────────────────────────────────┘

# [ON SCREEN: Open recommendation.R — show the scoring section]

# NARRATION:
# "Finally — the recommendation system. This is the core
#  output of the project. Here is how it works:
#
#  For each of the 12 target towns, we calculate a score
#  from 0 to 10 for each characteristic.
#
#  House price scores are INVERTED — a cheaper town gets
#  a higher score, because affordability is what we want.
#
#  Broadband speed scores are DIRECT — faster internet
#  gets a higher score.
#
#  Crime scores are INVERTED — lower crime means higher score.
#
#  School scores are DIRECT — higher Attainment 8 means
#  a higher score.
#
#  These four scores are combined using weighted percentages:
#  40% affordability, 20% connectivity,
#  20% safety, and 20% schools."

# [ON SCREEN: Show the recommendation_results.csv in Clean_code/]

# NARRATION:
# "Here are the results. Looking at the overall score column,
#  sorted from highest to lowest, we can see our top three
#  recommended towns for property investment are:
#
#  Number 1: Great Yarmouth in Norfolk
#  Number 2: Felixstowe in Suffolk
#  Number 3: Ipswich in Suffolk
#
#  Great Yarmouth wins primarily because of its exceptional
#  affordability — house prices are the lowest of all
#  12 towns — combined with good broadband connectivity."

# ┌──────────────────────────────────────────────────────────┐
# │  SECTION 9 — HOW TO RUN  (12:30 – 13:30)                │
# └──────────────────────────────────────────────────────────┘

# [ON SCREEN: Show RUN_ALL.R open in RStudio]

# NARRATION:
# "So how do you run this project yourself?
#  It is very simple — just three steps.
#
#  Step 1: Open RStudio and open the file called RUN_ALL.R.
#
#  Step 2: Make sure all your raw data files are in the
#  same project folder — the House Pricing CSVs,
#  Boardband folder, Crime Data folder, and school folders.
#
#  Step 3: Click the SOURCE button at the top right of
#  the editor — or press Cmd+Shift+S on Mac.
#
#  The script will automatically install any missing R packages,
#  build the database, generate all 18 EDA charts, run the
#  6 regression models, calculate the recommendation scores,
#  and compile the final PDF report — all in one go.
#
#  The total runtime is approximately 3 to 5 minutes
#  on first run."

# ┌──────────────────────────────────────────────────────────┐
# │  SECTION 10 — CONCLUSION  (13:30 – 15:00)               │
# └──────────────────────────────────────────────────────────┘

# [ON SCREEN: Show the final report.pdf or the output_plots folder]

# NARRATION:
# "To summarise what we have built:
#
#  We collected data from four UK government sources,
#  cleaned and stored it in a normalised SQLite database,
#  explored it with 18 professional visualisations,
#  investigated statistical relationships using 6 linear
#  regression models, and designed a scoring system that
#  gives a clear, evidence-based recommendation.
#
#  The key finding is that Great Yarmouth offers the best
#  balance of affordability and connectivity for our investors.
#  If they prioritise safety and school quality, Felixstowe
#  in Suffolk is a strong alternative.
#
#  All code, data, and output charts are fully reproducible —
#  anyone can run RUN_ALL.R and get the same results.
#
#  Thank you for watching. The full source code and report
#  are available in the project folder."

# ┌──────────────────────────────────────────────────────────┐
# │  FILMING TIPS                                            │
# └──────────────────────────────────────────────────────────┘
#
#  SOFTWARE TO RECORD:
#    Mac:   QuickTime Player → File → New Screen Recording
#    Free:  OBS Studio (obs-project.com)
#
#  BEFORE YOU RECORD:
#    ✓ Increase RStudio font size: Tools → Global Options → Appearance
#      (set Editor Font Size to 16 or 18 for visibility)
#    ✓ Use RStudio dark theme: Tools → Global Options → Appearance
#      (pick "Dracula" or "Tomorrow Night" for a clean look)
#    ✓ Close all other apps and browser tabs
#    ✓ Set your screen resolution to 1920×1080
#    ✓ Do a 30-second test recording first to check audio
#
#  RECOMMENDED ORDER OF SCREENS TO SHOW:
#    0:00  — RUN_ALL.R open in RStudio
#    1:30  — Files panel showing project structure
#    2:30  — Clean_code/ folder with all CSV files
#    3:30  — db_builder.R at line 61 (districts definition)
#    5:00  — eda.R source + output_plots/ folder
#    5:30  — plot01 Norfolk boxplot
#    6:00  — plot02 Suffolk boxplot
#    6:30  — plot05 line chart
#    7:00  — plot08 stacked bar
#    7:30  — plot12 radar chart
#    8:00  — plot14 drug line chart
#    8:30  — regression.R save_scatter function
#    9:00  — model1_scatter.png
#    9:30  — model1_residual.png
#    10:00 — model_summary_chart.png
#    10:30 — recommendation.R scoring section
#    11:30 — recommendation_full_scores.csv
#    12:30 — RUN_ALL.R source button
#    13:30 — report.pdf final output
