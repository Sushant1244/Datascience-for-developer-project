# ============================================================
#  RUN_ALL.R  —  MASTER SCRIPT
#  Comparative Property Investment: Norfolk vs Suffolk
#  Data Science Lifecycle Coursework
# ============================================================
#
#  HOW TO RUN THIS PROJECT (Step-by-step):
#  ─────────────────────────────────────────
#  OPTION A — Run everything at once (recommended):
#    1. Open RStudio
#    2. Open this file (RUN_ALL.R)
#    3. Click the "Source" button at the top right of the editor
#       OR press Ctrl+Shift+S (Windows) / Cmd+Shift+S (Mac)
#
#  OPTION B — Run section by section in the console:
#    Type:  source("RUN_ALL.R")
#
#  REQUIREMENTS:
#    - R version 4.0 or higher
#    - Internet connection (for first run — downloads census data)
#    - All raw data files in the project folder (House Pricing, Crime Data, etc.)
#
# ============================================================

# ── STEP 0: Install all required packages automatically ──────
# This checks if each package is installed. If not, it installs it.
# You only need internet for this step on the first run.

required_packages <- c(
  "DBI",        # Database interface — connects R to SQLite
  "RSQLite",    # SQLite driver — our local database engine
  "dplyr",      # Data manipulation — filter, group, join
  "tidyr",      # Data reshaping — pivot_longer, pivot_wider
  "readr",      # Fast CSV reading
  "stringr",    # String cleaning — remove spaces, upper case
  "ggplot2",    # All charts and visualisations
  "lubridate",  # Date handling — extract year/month
  "fmsb",       # Radar/spider charts for crime analysis
  "broom",      # Tidy model summaries
  "knitr",      # Table formatting for report
  "rmarkdown",  # Report generation (PDF/HTML)
  "kableExtra", # Styled tables in PDF report
  "scales"      # Number formatting (£ symbols, commas)
)

# Loop through each package — install if missing, then load it
for (pkg in required_packages) {
  if (!requireNamespace(pkg, quietly = TRUE)) {
    message("Installing missing package: ", pkg, " ...")
    install.packages(pkg, repos = "https://cloud.r-project.org/")
  }
  library(pkg, character.only = TRUE)
}

cat("\n")
cat("╔════════════════════════════════════════════════════════╗\n")
cat("║    PROPERTY INVESTMENT COURSEWORK PIPELINE             ║\n")
cat("║    Norfolk vs Suffolk — Data Science Analysis          ║\n")
cat("╚════════════════════════════════════════════════════════╝\n\n")

# Record start time so we can show total run time at the end
start_time <- Sys.time()

# ── STEP 1: Build the Database ───────────────────────────────
# This script:
#   - Downloads 2021 Census population data from ONS
#   - Reads your raw house price, broadband, crime, school CSVs
#   - Cleans and normalises everything into a 3NF SQLite database
#   - Creates the file: property_investment.db
#
# NOTE: This step takes ~2-3 minutes on first run because it
#       downloads census data and processes large CSV files.
#       On re-runs it is much faster.

cat("[1/5] Building Database (property_investment.db)...\n")
cat("      This may take 2-3 minutes on first run.\n\n")
source("db_builder.R")
cat("\n✓ Database ready: property_investment.db\n\n")

# ── STEP 2: Exploratory Data Analysis (18 Plots) ────────────
# This script queries the database and produces 18 charts:
#   House Prices (5):  2 boxplots, 2 bar charts, 1 line chart
#   Broadband (4):     2 boxplots, 2 stacked bar charts
#   Crime (5):         2 boxplots, 2 radar charts, 1 drug line chart
#   School (4):        2 boxplots, 2 trend line charts
#
# All plots are saved as PNG files in the output_plots/ folder.

cat("[2/5] Running EDA — Generating 18 Plots...\n\n")
source("eda.R")
cat("\n✓ All 18 EDA plots saved to: output_plots/\n\n")

# ── STEP 3: Linear Regression Models (6 Models) ─────────────
# This script builds 6 linear models to find statistical
# relationships between our 4 key variables:
#   Model 1: House Price        ~ Download Speed
#   Model 2: House Price        ~ Drug Offence Rate
#   Model 3: Attainment 8 Score ~ House Price
#   Model 4: Attainment 8 Score ~ Drug Offence Rate
#   Model 5: Download Speed     ~ Drug Offence Rate
#   Model 6: Attainment 8 Score ~ Download Speed
#
# For each model it produces:
#   - Scatter plot with regression line
#   - Residual vs Fitted diagnostic plot
#   - Model summary table (R², p-value, coefficients)

cat("[3/5] Running Regression Analysis — 6 Linear Models...\n\n")
source("regression.R")
cat("\n✓ All 6 model plots saved to: output_plots/\n\n")

# ── STEP 4: Recommendation System ───────────────────────────
# This script:
#   - Takes the 12 main towns across Norfolk and Suffolk
#   - Scores each town 0-10 on 4 characteristics:
#       Affordability (house price)   — weight: 40%
#       Connectivity  (broadband)     — weight: 20%
#       Safety        (crime rate)    — weight: 20%
#       School Quality (Attainment 8) — weight: 20%
#   - Calculates an overall weighted score
#   - Outputs the TOP 3 towns for property investment
#   - Saves results to: output_plots/recommendation_results.csv

cat("[4/5] Running Recommendation System...\n\n")
source("recommendation.R")
cat("\n✓ Recommendation results saved to: output_plots/recommendation_results.csv\n\n")

# ── STEP 5: Compile PDF Report ──────────────────────────────
# This step knits report.Rmd into a professional PDF document.
# It includes all 18 EDA plots, 6 regression models,
# the recommendation tables, and the full analysis write-up.
#
# If PDF fails (needs LaTeX), it falls back to HTML.

cat("[5/5] Compiling Final Report...\n\n")

# Find RStudio's built-in Pandoc (needed for PDF/HTML rendering)
pandoc_path <- tryCatch({
  pandoc_candidates <- c(
    Sys.getenv("RSTUDIO_PANDOC"),
    "/usr/local/bin",
    "/usr/bin"
  )
  # Also search inside RStudio app bundle on Mac
  rstudio_pandoc <- system(
    "find /Applications/RStudio.app -name pandoc -type f 2>/dev/null | head -1",
    intern = TRUE
  )
  if (length(rstudio_pandoc) > 0 && nchar(rstudio_pandoc[1]) > 0) {
    dirname(rstudio_pandoc[1])
  } else {
    ""
  }
}, error = function(e) "")

if (nchar(pandoc_path) > 0) {
  Sys.setenv(RSTUDIO_PANDOC = pandoc_path)
}

if (file.exists("report.Rmd")) {
  tryCatch({
    # Try PDF first (requires TinyTeX/LaTeX)
    rmarkdown::render("report.Rmd",
                      output_format = "pdf_document",
                      output_file   = "report.pdf")
    cat("✓ PDF Report generated: report.pdf\n\n")
  }, error = function(e1) {
    message("PDF generation failed (LaTeX not found). Trying HTML...\n")
    tryCatch({
      rmarkdown::render("report.Rmd",
                        output_format = "html_document",
                        output_file   = "report.html")
      cat("✓ HTML Report generated: report.html\n")
      cat("  (Open report.html in your browser to view it)\n\n")
    }, error = function(e2) {
      cat("⚠ Could not auto-render report.\n")
      cat("  → Open report.Rmd in RStudio and click the 'Knit' button.\n\n")
    })
  })
} else {
  cat("⚠ report.Rmd not found — skipping report generation.\n\n")
}

# ── DONE — Show summary ──────────────────────────────────────
end_time  <- Sys.time()
elapsed   <- round(difftime(end_time, start_time, units = "mins"), 1)

cat("╔════════════════════════════════════════════════════════╗\n")
cat("║   ✅  PIPELINE COMPLETE!                               ║\n")
cat(sprintf("║   Total runtime: %.1f minutes                           ║\n", as.numeric(elapsed)))
cat("╚════════════════════════════════════════════════════════╝\n\n")

cat("📁 Output files:\n")
cat("   output_plots/plot01-18_*.png   — 18 EDA charts\n")
cat("   output_plots/model1-6_*.png    — 6 regression charts\n")
cat("   output_plots/recommendation_results.csv\n")
cat("   report.pdf  (or report.html)   — Final report\n\n")

cat("📌 Top 3 Towns for Property Investment:\n")
tryCatch({
  res <- readr::read_csv("output_plots/recommendation_results.csv",
                          show_col_types = FALSE)
  top3 <- head(res[order(-res$overall_score), ], 3)
  for (i in 1:nrow(top3)) {
    cat(sprintf("   %d. %-18s (%s)  — Overall Score: %.2f\n",
                i, top3$town_name[i], top3$county_name[i],
                top3$overall_score[i]))
  }
}, error = function(e) cat("   (Run recommendation.R to see results)\n"))
cat("\n")
