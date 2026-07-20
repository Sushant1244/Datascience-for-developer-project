# ============================================================
# Crime Rate EDA - District Level Analysis
# Comparative Property Investment: Norfolk vs Suffolk
# ============================================================
library(tidyverse)
library(DBI)
library(RSQLite)
library(fmsb)

BASE       <- "/Users/sumitshah/Developer/Assigment task"
chart_path <- file.path(BASE, "Charts", "crime")
dir.create(chart_path, showWarnings = FALSE, recursive = TRUE)

cat("\n╔═══════════════════════════════════════════════════════╗\n")
cat("║     CRIME RATE ANALYSIS - VISUALIZATION SUITE         ║\n")
cat("╚═══════════════════════════════════════════════════════╝\n\n")

# ============================================================
# CONFIGURATION
# ============================================================
color_norfolk <- "#1f78b4"
color_suffolk <- "#e66101"

district_colors <- c(
  "Norwich"                       = "#08306b",
  "Great Yarmouth"                = "#08519c",
  "King's Lynn and West Norfolk"  = "#2171b5",
  "North Norfolk"                 = "#4292c6",
  "Broadland"                     = "#6baed6",
  "South Norfolk"                 = "#9ecae1",
  "Breckland"                     = "#c6dbef",
  "Ipswich"                       = "#7f2704",
  "East Suffolk"                  = "#a63603",
  "West Suffolk"                  = "#d94801",
  "Babergh"                       = "#f16913",
  "Mid Suffolk"                   = "#fd8d3c"
)

cat("Settings: Blue (Norfolk) & Orange (Suffolk)\n\n")

# ============================================================
# DATABASE CONNECTION
# ============================================================
db_file <- file.path(BASE, "property_investment.db")
if (!file.exists(db_file)) { stop("Database not found. Run db_builder.R first.") }
con <- dbConnect(SQLite(), db_file)
cat("✓ Connected to database\n\n")

# ============================================================
# LOAD DATA
# ============================================================

# Step 1: Load raw crimes with district info
crime_raw_q <- "
  SELECT cr.crime_type, cr.month,
         d.district_name, c.county_name,
         lp.population_2021
  FROM crimes cr
  JOIN lsoas l        ON cr.lsoa_code    = l.lsoa_code
  JOIN lsoa_populations lp ON l.lsoa_code = lp.lsoa_code
  JOIN districts d    ON l.district_id   = d.district_id
  JOIN counties c     ON d.county_id     = c.county_id
"
crime_raw <- dbGetQuery(con, crime_raw_q)
cat("✓ Crime records loaded:", format(nrow(crime_raw), big.mark = ","), "rows\n")

# Step 2: Extract year from month column (format: YYYY-MM-DD or YYYY-MM)
crime_raw <- crime_raw %>%
  mutate(year = as.integer(substr(month, 1, 4)))

# Step 3: Calculate crime rate per 10,000 population per district per year
# Get total population per district (sum of LSOA populations)
district_pop <- crime_raw %>%
  distinct(district_name, lsoa_code = month, population_2021) %>%   # placeholder
  { dbGetQuery(con, "
      SELECT d.district_name, SUM(lp.population_2021) AS district_pop
      FROM lsoa_populations lp
      JOIN lsoas l ON lp.lsoa_code = l.lsoa_code
      JOIN districts d ON l.district_id = d.district_id
      GROUP BY d.district_name
    ") }

crime_data <- crime_raw %>%
  group_by(county_name, district_name, crime_type, year) %>%
  summarise(crime_count = n(), .groups = "drop") %>%
  left_join(district_pop, by = "district_name") %>%
  mutate(crime_rate = (crime_count / district_pop) * 10000)

cat("✓ Districts:", paste(sort(unique(crime_data$district_name)), collapse = ", "), "\n")
cat("✓ Years available:", paste(sort(unique(crime_data$year)), collapse = ", "), "\n")
cat("✓ Crime types:", paste(sort(unique(crime_data$crime_type)), collapse = ", "), "\n\n")

# ════════════════════════════════════════════════════════════
cat("[SECTION 1] Boxplots — Crime Rate by District\n")
cat("────────────────────────────────────────────────────────\n")
# ════════════════════════════════════════════════════════════

# Plot 10 — Norfolk Boxplot
p10 <- ggplot(
  crime_data %>% filter(county_name == "NORFOLK"),
  aes(x = reorder(district_name, crime_rate, FUN = median),
      y = crime_rate, fill = district_name)
) +
  geom_boxplot(alpha = 0.85, outlier.size = 0.6, colour = "grey30") +
  scale_fill_manual(values = district_colors) +
  labs(
    title    = "Crime Rate Distribution — Norfolk Districts",
    subtitle = "Monthly crime rate per 10,000 population",
    x = "District", y = "Crime Rate (per 10,000)"
  ) +
  theme_minimal(base_size = 12) +
  theme(
    legend.position = "none",
    axis.text.x     = element_text(angle = 45, hjust = 1, face = "bold"),
    plot.title      = element_text(face = "bold", size = 14, colour = color_norfolk)
  )
ggsave(file.path(chart_path, "plot10_crime_norfolk_boxplot.png"), p10, width = 9, height = 6, dpi = 300)
cat("  ✓ plot10_crime_norfolk_boxplot.png\n")
# Show the plot
print(p10)
# Plot 11 — Suffolk Boxplot
p11 <- ggplot(
  crime_data %>% filter(county_name == "SUFFOLK"),
  aes(x = reorder(district_name, crime_rate, FUN = median),
      y = crime_rate, fill = district_name)
) +
  geom_boxplot(alpha = 0.85, outlier.size = 0.6, colour = "grey30") +
  scale_fill_manual(values = district_colors) +
  labs(
    title    = "Crime Rate Distribution — Suffolk Districts",
    subtitle = "Monthly crime rate per 10,000 population",
    x = "District", y = "Crime Rate (per 10,000)"
  ) +
  theme_minimal(base_size = 12) +
  theme(
    legend.position = "none",
    axis.text.x     = element_text(angle = 45, hjust = 1, face = "bold"),
    plot.title      = element_text(face = "bold", size = 14, colour = color_suffolk)
  )
ggsave(file.path(chart_path, "plot11_crime_suffolk_boxplot.png"), p11, width = 9, height = 6, dpi = 300)
cat("  ✓ plot11_crime_suffolk_boxplot.png\n")

# Show the plot
print(p11)

# ════════════════════════════════════════════════════════════
cat("\n[SECTION 2] Radar Charts — Crime Types by District\n")
cat("────────────────────────────────────────────────────────\n")
# ════════════════════════════════════════════════════════════

make_radar_chart <- function(county, col_fill, col_line, fname) {
  
  d <- radar_data %>%
    filter(county_name == county) %>%
    pivot_wider(names_from = crime_type,
                values_from = avg_rate,
                values_fill = 0) %>%
    select(-county_name)
  
  rownames_col <- d$district_name
  d <- d %>% select(-district_name)
  
  max_val <- max(d, na.rm = TRUE) * 1.1
  radar_df <- as.data.frame(rbind(rep(max_val, ncol(d)),
                                  rep(0, ncol(d)),
                                  d))
  rownames(radar_df) <- c("max", "min", rownames_col)
  
  ## Show in RStudio Plots pane
  radarchart(
    radar_df,
    axistype = 1,
    pcol = col_line,
    pfcol = adjustcolor(col_fill, alpha.f = 0.25),
    plwd = 2,
    cglcol = "grey70",
    cglty = 1,
    axislabcol = "grey40",
    vlcex = 0.85,
    title = paste("Crime Type Profile —", county, "Districts")
  )
  
  ## Save to PNG
  png(file.path(chart_path, fname), width = 700, height = 700)
  
  radarchart(
    radar_df,
    axistype = 1,
    pcol = col_line,
    pfcol = adjustcolor(col_fill, alpha.f = 0.25),
    plwd = 2,
    cglcol = "grey70",
    cglty = 1,
    axislabcol = "grey40",
    vlcex = 0.85,
    title = paste("Crime Type Profile —", county, "Districts")
  )
  
  dev.off()
  
  cat("✓", fname, "\n")
}

make_radar_chart("NORFOLK", color_norfolk, color_norfolk,
                 "plot12_crime_norfolk_radar.png")

make_radar_chart("SUFFOLK", color_suffolk, color_suffolk,
                 "plot13_crime_suffolk_radar.png")
# ════════════════════════════════════════════════════════════
cat("\n[SECTION 3] Line Chart — Drugs Crime Trend Over Time\n")
cat("────────────────────────────────────────────────────────\n")
# ════════════════════════════════════════════════════════════

drugs_trend <- crime_data %>%
  filter(crime_type == "Drugs") %>%
  group_by(county_name, year) %>%
  summarise(avg_rate = mean(crime_rate, na.rm = TRUE), .groups = "drop")

p14 <- ggplot(drugs_trend, aes(x = year, y = avg_rate, colour = county_name, group = county_name)) +
  geom_line(linewidth = 1.6) +
  geom_point(size = 4) +
  scale_colour_manual(values = c("NORFOLK" = color_norfolk, "SUFFOLK" = color_suffolk)) +
  scale_x_continuous(breaks = sort(unique(drugs_trend$year))) +
  labs(
    title    = "Drugs Crime Rate Trend: Norfolk vs Suffolk",
    subtitle = "Annual average rate per 10,000 population",
    x = "Year", y = "Drugs Crime Rate (per 10,000)", colour = "County"
  ) +
  theme_minimal(base_size = 12) +
  theme(
    plot.title      = element_text(face = "bold", size = 14),
    legend.position = "bottom",
    panel.grid.minor = element_blank()
  )
ggsave(file.path(chart_path, "plot14_crime_drugs_linechart.png"), p14, width = 10, height = 6, dpi = 300)
cat("  ✓ plot14_crime_drugs_linechart.png\n")
# Show the plot
print(p14)

# ════════════════════════════════════════════════════════════
dbDisconnect(con)
cat("\n╔═══════════════════════════════════════════════════════╗\n")
cat("║       ✅ CRIME EDA COMPLETE!                          ║\n")
cat("╚═══════════════════════════════════════════════════════╝\n\n")

cat("📊 Analysis Summary:\n")
cat("  • Colour Scheme: Blue (Norfolk) & Orange (Suffolk)\n\n")
cat("📁 Charts Generated:\n")
cat("  1. plot10_crime_norfolk_boxplot.png   (crime rate distribution)\n")
cat("  2. plot11_crime_suffolk_boxplot.png   (crime rate distribution)\n")
cat("  3. plot12_crime_norfolk_radar.png     (crime type radar)\n")
cat("  4. plot13_crime_suffolk_radar.png     (crime type radar)\n")
cat("  5. plot14_crime_drugs_linechart.png   (drugs trend over time)\n\n")
cat("💾 Location:", chart_path, "\n\n")
