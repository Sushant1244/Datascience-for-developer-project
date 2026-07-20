# ============================================================
# Broadband Speed EDA - District & Town Level Analysis
# Comparative Property Investment: Norfolk vs Suffolk
# ============================================================
library(tidyverse)
library(DBI)
library(RSQLite)

BASE       <- "/Users/sumitshah/Developer/Assigment task"
chart_path <- file.path(BASE, "Charts", "broadband")
dir.create(chart_path, showWarnings = FALSE, recursive = TRUE)

cat("\n╔═══════════════════════════════════════════════════════╗\n")
cat("║   BROADBAND SPEED ANALYSIS - VISUALIZATION SUITE      ║\n")
cat("╚═══════════════════════════════════════════════════════╝\n\n")

# ============================================================
# CONFIGURATION
# ============================================================
color_norfolk  <- "#1f78b4"
color_suffolk  <- "#e66101"

district_colors <- c(
  # Norfolk (blues)
  "Norwich"                       = "#08306b",
  "Great Yarmouth"                = "#08519c",
  "King's Lynn and West Norfolk"  = "#2171b5",
  "North Norfolk"                 = "#4292c6",
  "Broadland"                     = "#6baed6",
  "South Norfolk"                 = "#9ecae1",
  "Breckland"                     = "#c6dbef",
  # Suffolk (oranges)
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
bb_q <- "
  SELECT bp.avg_download_speed, bp.max_download_speed,
         bc.sfbb_availability_pct AS sfbb_pct,
         bc.ufbb_availability_pct AS ufbb_pct,
         bc.fttp_availability_pct AS gigabit_pct,
         d.district_name, c.county_name
  FROM broadband_performance bp
  LEFT JOIN broadband_coverage bc ON bp.postcode = bc.postcode
  JOIN postcodes p ON bp.postcode   = p.postcode
  JOIN towns t     ON p.town_id     = t.town_id
  JOIN districts d ON t.district_id = d.district_id
  JOIN counties c  ON d.county_id   = c.county_id
  WHERE bp.avg_download_speed IS NOT NULL
"
bb_data <- dbGetQuery(con, bb_q)
cat("✓ Broadband records loaded:", format(nrow(bb_data), big.mark = ","), "rows\n")
cat("✓ Districts:", paste(unique(bb_data$district_name), collapse = ", "), "\n\n")

# ════════════════════════════════════════════════════════════
cat("[SECTION 1] Boxplots — Speed Distribution by District\n")
cat("────────────────────────────────────────────────────────\n")
# ════════════════════════════════════════════════════════════

# Plot 6 — Norfolk Boxplot
p6 <- ggplot(
  bb_data %>% filter(county_name == "NORFOLK"),
  aes(x = reorder(district_name, avg_download_speed, FUN = median),
      y = avg_download_speed, fill = district_name)
) +
  geom_boxplot(alpha = 0.85, outlier.size = 0.6, colour = "grey30") +
  scale_fill_manual(values = district_colors) +
  labs(
    title    = "Download Speed Distribution — Norfolk Districts",
    subtitle = "Distribution across postcodes (Mbps)",
    x = "District", y = "Average Download Speed (Mbps)"
  ) +
  theme_minimal(base_size = 12) +
  theme(
    legend.position = "none",
    axis.text.x     = element_text(angle = 45, hjust = 1, face = "bold"),
    plot.title      = element_text(face = "bold", size = 14, colour = color_norfolk)
  )
ggsave(file.path(chart_path, "plot06_broadband_norfolk_boxplot.png"), p6, width = 9, height = 6, dpi = 300)
cat("  ✓ plot06_broadband_norfolk_boxplot.png\n")
# Show the plot
print(p6)
# Plot 7 — Suffolk Boxplot
p7 <- ggplot(
  bb_data %>% filter(county_name == "SUFFOLK"),
  aes(x = reorder(district_name, avg_download_speed, FUN = median),
      y = avg_download_speed, fill = district_name)
) +
  geom_boxplot(alpha = 0.85, outlier.size = 0.6, colour = "grey30") +
  scale_fill_manual(values = district_colors) +
  labs(
    title    = "Download Speed Distribution — Suffolk Districts",
    subtitle = "Distribution across postcodes (Mbps)",
    x = "District", y = "Average Download Speed (Mbps)"
  ) +
  theme_minimal(base_size = 12) +
  theme(
    legend.position = "none",
    axis.text.x     = element_text(angle = 45, hjust = 1, face = "bold"),
    plot.title      = element_text(face = "bold", size = 14, colour = color_suffolk)
  )
ggsave(file.path(chart_path, "plot07_broadband_suffolk_boxplot.png"), p7, width = 9, height = 6, dpi = 300)
cat("  ✓ plot07_broadband_suffolk_boxplot.png\n")

# Show the plot
print(p7)

# ════════════════════════════════════════════════════════════
cat("\n[SECTION 2] Stacked Bar — Avg vs Max Speed by District\n")
cat("────────────────────────────────────────────────────────\n")
# ════════════════════════════════════════════════════════════

bb_avg <- bb_data %>%
  group_by(county_name, district_name) %>%
  summarise(
    avg_download_speed = mean(avg_download_speed, na.rm = TRUE),
    max_download_speed = mean(max_download_speed, na.rm = TRUE),
    .groups = "drop"
  ) %>%
  pivot_longer(cols = c(avg_download_speed, max_download_speed),
               names_to = "speed_type", values_to = "speed") %>%
  mutate(speed_type = factor(case_when(
    speed_type == "avg_download_speed" ~ "Average Speed",
    speed_type == "max_download_speed" ~ "Max Speed"
  ), levels = c("Max Speed", "Average Speed")))

# Plot 8 — Norfolk Stacked Bar
p8 <- bb_avg %>% filter(county_name == "NORFOLK") %>%
  ggplot(aes(x = reorder(district_name, speed), y = speed, fill = speed_type)) +
  geom_col(position = "stack", width = 0.7, alpha = 0.9) +
  scale_fill_manual(values = c("Average Speed" = color_norfolk, "Max Speed" = "#a6cee3")) +
  labs(
    title    = "Download Speed by District — Norfolk",
    subtitle = "Stacked: Average (bottom) + Maximum (top) speeds",
    x = "District", y = "Download Speed (Mbps)", fill = "Speed Type"
  ) +
  theme_minimal(base_size = 12) +
  theme(
    legend.position  = "bottom",
    axis.text.x      = element_text(angle = 45, hjust = 1, face = "bold"),
    plot.title       = element_text(face = "bold", size = 14, colour = color_norfolk),
    panel.grid.major.x = element_blank()
  )
ggsave(file.path(chart_path, "plot08_broadband_norfolk_stackedbar.png"), p8, width = 9, height = 6, dpi = 300)
cat("  ✓ plot08_broadband_norfolk_stackedbar.png\n")

# Show the plot
print(p8)

# Plot 9 — Suffolk Stacked Bar
p9 <- bb_avg %>% filter(county_name == "SUFFOLK") %>%
  ggplot(aes(x = reorder(district_name, speed), y = speed, fill = speed_type)) +
  geom_col(position = "stack", width = 0.7, alpha = 0.9) +
  scale_fill_manual(values = c("Average Speed" = color_suffolk, "Max Speed" = "#fdbf6f")) +
  labs(
    title    = "Download Speed by District — Suffolk",
    subtitle = "Stacked: Average (bottom) + Maximum (top) speeds",
    x = "District", y = "Download Speed (Mbps)", fill = "Speed Type"
  ) +
  theme_minimal(base_size = 12) +
  theme(
    legend.position  = "bottom",
    axis.text.x      = element_text(angle = 45, hjust = 1, face = "bold"),
    plot.title       = element_text(face = "bold", size = 14, colour = color_suffolk),
    panel.grid.major.x = element_blank()
  )
ggsave(file.path(chart_path, "plot09_broadband_suffolk_stackedbar.png"), p9, width = 9, height = 6, dpi = 300)
cat("  ✓ plot09_broadband_suffolk_stackedbar.png\n")

# Show the plot
print(p9)

# ════════════════════════════════════════════════════════════
cat("\n[SECTION 3] Coverage Comparison — SFBB / UFBB / Gigabit\n")
cat("────────────────────────────────────────────────────────\n")
# ════════════════════════════════════════════════════════════

coverage_data <- bb_data %>%
  group_by(county_name, district_name) %>%
  summarise(
    `SFBB (30+ Mbps)`       = mean(sfbb_pct,    na.rm = TRUE),
    `UFBB (100+ Mbps)`      = mean(ufbb_pct,    na.rm = TRUE),
    `Gigabit (1000+ Mbps)`  = mean(gigabit_pct, na.rm = TRUE),
    .groups = "drop"
  ) %>%
  pivot_longer(cols = c(`SFBB (30+ Mbps)`, `UFBB (100+ Mbps)`, `Gigabit (1000+ Mbps)`),
               names_to = "coverage_type", values_to = "coverage")

p10 <- ggplot(coverage_data, aes(x = reorder(district_name, coverage),
                                  y = coverage, fill = coverage_type)) +
  geom_col(position = "dodge", width = 0.75, alpha = 0.9) +
  facet_wrap(~county_name, scales = "free_x") +
  scale_fill_manual(values = c(
    "SFBB (30+ Mbps)"      = "#c6dbef",
    "UFBB (100+ Mbps)"     = "#4292c6",
    "Gigabit (1000+ Mbps)" = "#08306b"
  )) +
  labs(
    title    = "Broadband Coverage by District — Norfolk & Suffolk",
    subtitle = "Percentage of premises with access to each technology",
    x = NULL, y = "Coverage (%)", fill = "Coverage Type"
  ) +
  theme_minimal(base_size = 12) +
  theme(
    legend.position = "bottom",
    axis.text.x     = element_text(angle = 45, hjust = 1, face = "bold"),
    plot.title      = element_text(face = "bold", size = 14),
    strip.text      = element_text(face = "bold", size = 12)
  )
ggsave(file.path(chart_path, "plot10_broadband_coverage_grouped.png"), p10, width = 12, height = 7, dpi = 300)
cat("  ✓ plot10_broadband_coverage_grouped.png\n")

# Show the plot
print(p10)

# ════════════════════════════════════════════════════════════
dbDisconnect(con)
cat("\n╔═══════════════════════════════════════════════════════╗\n")
cat("║       ✅ BROADBAND EDA COMPLETE!                      ║\n")
cat("╚═══════════════════════════════════════════════════════╝\n\n")

cat("📊 Analysis Summary:\n")
cat("  • Colour Scheme: Blue (Norfolk) & Orange (Suffolk)\n\n")
cat("📁 Charts Generated:\n")
cat("  1. plot06_broadband_norfolk_boxplot.png    (speed distribution)\n")
cat("  2. plot07_broadband_suffolk_boxplot.png    (speed distribution)\n")
cat("  3. plot08_broadband_norfolk_stackedbar.png (avg vs max speed)\n")
cat("  4. plot09_broadband_suffolk_stackedbar.png (avg vs max speed)\n")
cat("  5. plot10_broadband_coverage_grouped.png   (coverage technology)\n\n")
cat("💾 Location:", chart_path, "\n\n")
