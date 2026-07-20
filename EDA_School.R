# ============================================================
# School Attainment EDA - District Level Analysis
# Comparative Property Investment: Norfolk vs Suffolk
# ============================================================
library(tidyverse)
library(DBI)
library(RSQLite)

BASE       <- "/Users/sumitshah/Developer/Assigment task"
chart_path <- file.path(BASE, "Charts", "school")
dir.create(chart_path, showWarnings = FALSE, recursive = TRUE)

cat("\n╔═══════════════════════════════════════════════════════╗\n")
cat("║   SCHOOL ATTAINMENT ANALYSIS - VISUALIZATION SUITE    ║\n")
cat("╚═══════════════════════════════════════════════════════╝\n\n")

# ============================================================
# CONFIGURATION
# ============================================================
color_norfolk  <- "#1f78b4"
color_suffolk  <- "#e66101"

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

selected_year <- "2024-2025"
cat("Settings: Blue (Norfolk) & Orange (Suffolk)\n")
cat("Selected Academic Year:", selected_year, "\n\n")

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
school_q <- "
  SELECT sa.attainment_8_score, sa.academic_year,
         d.district_name, c.county_name
  FROM school_attainments sa
  JOIN schools s   ON sa.urn = s.urn
  JOIN postcodes p ON s.postcode = p.postcode
  JOIN towns t     ON p.town_id  = t.town_id
  JOIN districts d ON t.district_id = d.district_id
  JOIN counties c  ON d.county_id   = c.county_id
  WHERE sa.attainment_8_score IS NOT NULL
"
school_data <- dbGetQuery(con, school_q)
school_curr  <- school_data %>% filter(academic_year == selected_year)

cat("✓ School records loaded:", format(nrow(school_data), big.mark = ","), "total rows\n")
cat("✓ Academic years:", paste(sort(unique(school_data$academic_year)), collapse = ", "), "\n")
cat("✓ Year", selected_year, "subset:", format(nrow(school_curr), big.mark = ","), "rows\n\n")

# ════════════════════════════════════════════════════════════
cat("[SECTION 1] Boxplots — Attainment 8 by District\n")
cat("────────────────────────────────────────────────────────\n")
# ════════════════════════════════════════════════════════════

# Plot 15 — Norfolk Boxplot
p15 <- ggplot(
  school_curr %>% filter(county_name == "NORFOLK"),
  aes(x = reorder(district_name, attainment_8_score, FUN = median),
      y = attainment_8_score, fill = district_name)
) +
  geom_boxplot(alpha = 0.85, outlier.size = 0.6, colour = "grey30") +
  scale_fill_manual(values = district_colors) +
  labs(
    title    = paste("Attainment 8 Score Distribution — Norfolk Districts (", selected_year, ")", sep = ""),
    subtitle = "Higher score = better school performance",
    x = "District", y = "Attainment 8 Score"
  ) +
  theme_minimal(base_size = 12) +
  theme(
    legend.position = "none",
    axis.text.x     = element_text(angle = 45, hjust = 1, face = "bold"),
    plot.title      = element_text(face = "bold", size = 14, colour = color_norfolk)
  )
ggsave(file.path(chart_path, "plot15_school_norfolk_boxplot.png"), p15, width = 9, height = 6, dpi = 300)
cat("  ✓ plot15_school_norfolk_boxplot.png\n")

print(p15)
# Plot 16 — Suffolk Boxplot
p16 <- ggplot(
  school_curr %>% filter(county_name == "SUFFOLK"),
  aes(x = reorder(district_name, attainment_8_score, FUN = median),
      y = attainment_8_score, fill = district_name)
) +
  geom_boxplot(alpha = 0.85, outlier.size = 0.6, colour = "grey30") +
  scale_fill_manual(values = district_colors) +
  labs(
    title    = paste("Attainment 8 Score Distribution — Suffolk Districts (", selected_year, ")", sep = ""),
    subtitle = "Higher score = better school performance",
    x = "District", y = "Attainment 8 Score"
  ) +
  theme_minimal(base_size = 12) +
  theme(
    legend.position = "none",
    axis.text.x     = element_text(angle = 45, hjust = 1, face = "bold"),
    plot.title      = element_text(face = "bold", size = 14, colour = color_suffolk)
  )
ggsave(file.path(chart_path, "plot16_school_suffolk_boxplot.png"), p16, width = 9, height = 6, dpi = 300)
cat("  ✓ plot16_school_suffolk_boxplot.png\n")

# ════════════════════════════════════════════════════════════
cat("\n[SECTION 2] Line Charts — Attainment Trends (2021-2025)\n")
cat("────────────────────────────────────────────────────────\n")
# ════════════════════════════════════════════════════════════

yearly_avg <- school_data %>%
  group_by(county_name, district_name, academic_year) %>%
  summarise(avg_att8 = mean(attainment_8_score, na.rm = TRUE), .groups = "drop")

print(p16)
# Plot 17 — Norfolk Line Chart
p17 <- ggplot(
  yearly_avg %>% filter(county_name == "NORFOLK"),
  aes(x = academic_year, y = avg_att8, colour = district_name,
      group = district_name)
) +
  geom_line(linewidth = 1.3, alpha = 0.85) +
  geom_point(size = 3.5, alpha = 0.9) +
  scale_colour_manual(values = district_colors) +
  labs(
    title    = "Attainment 8 Trend — Norfolk Districts (2021-2025)",
    subtitle = "Average score per academic year",
    x = "Academic Year", y = "Average Attainment 8 Score", colour = "District"
  ) +
  theme_minimal(base_size = 12) +
  theme(
    legend.position  = "right",
    axis.text.x      = element_text(angle = 30, hjust = 1, face = "bold"),
    plot.title       = element_text(face = "bold", size = 14, colour = color_norfolk),
    panel.grid.minor = element_blank()
  )
ggsave(file.path(chart_path, "plot17_school_norfolk_linechart.png"), p17, width = 11, height = 6, dpi = 300)
cat("  ✓ plot17_school_norfolk_linechart.png\n")

print(p17)

# Plot 18 — Suffolk Line Chart
p18 <- ggplot(
  yearly_avg %>% filter(county_name == "SUFFOLK"),
  aes(x = academic_year, y = avg_att8, colour = district_name,
      group = district_name)
) +
  geom_line(linewidth = 1.3, alpha = 0.85) +
  geom_point(size = 3.5, alpha = 0.9) +
  scale_colour_manual(values = district_colors) +
  labs(
    title    = "Attainment 8 Trend — Suffolk Districts (2021-2025)",
    subtitle = "Average score per academic year",
    x = "Academic Year", y = "Average Attainment 8 Score", colour = "District"
  ) +
  theme_minimal(base_size = 12) +
  theme(
    legend.position  = "right",
    axis.text.x      = element_text(angle = 30, hjust = 1, face = "bold"),
    plot.title       = element_text(face = "bold", size = 14, colour = color_suffolk),
    panel.grid.minor = element_blank()
  )
ggsave(file.path(chart_path, "plot18_school_suffolk_linechart.png"), p18, width = 11, height = 6, dpi = 300)
cat("  ✓ plot18_school_suffolk_linechart.png\n")

print(p18)

# ════════════════════════════════════════════════════════════
cat("\n[SECTION 3] Bar Chart — Top Towns by School Score\n")
cat("────────────────────────────────────────────────────────\n")
# ════════════════════════════════════════════════════════════

school_scores_q <- "
  SELECT sa.attainment_8_score, t.town_name, d.district_name, c.county_name
  FROM school_attainments sa
  JOIN schools s   ON sa.urn = s.urn
  JOIN postcodes p ON s.postcode = p.postcode
  JOIN towns t     ON p.town_id  = t.town_id
  JOIN districts d ON t.district_id = d.district_id
  JOIN counties c  ON d.county_id   = c.county_id
  WHERE sa.academic_year = '2024-2025' AND sa.attainment_8_score IS NOT NULL
"
school_towns <- dbGetQuery(con, school_scores_q) %>%
  group_by(town_name, county_name) %>%
  summarise(avg_att8 = mean(attainment_8_score, na.rm = TRUE), .groups = "drop") %>%
  mutate(
    att_min = min(avg_att8),
    att_max = max(avg_att8),
    school_score = round(1 + ((avg_att8 - att_min) / (att_max - att_min) * 9), 2)
  ) %>%
  arrange(desc(school_score))

p19 <- ggplot(school_towns %>% head(15),
              aes(x = reorder(town_name, school_score), y = school_score, fill = county_name)) +
  geom_col(alpha = 0.9, width = 0.7) +
  geom_text(aes(label = paste0(round(avg_att8, 1), " pts")),
            hjust = -0.1, size = 3.5, fontface = "bold") +
  coord_flip() +
  scale_fill_manual(values = c("NORFOLK" = color_norfolk, "SUFFOLK" = color_suffolk)) +
  labs(
    title    = "Top Towns by School Score (2024-2025)",
    subtitle = "Score 1-10 normalised from Attainment 8 average",
    x = NULL, y = "School Score (1-10)", fill = "County"
  ) +
  theme_minimal(base_size = 12) +
  theme(
    legend.position = "bottom",
    plot.title      = element_text(face = "bold", size = 14)
  )
ggsave(file.path(chart_path, "plot19_school_top_towns_score.png"), p19, width = 10, height = 7, dpi = 300)
cat("  ✓ plot19_school_top_towns_score.png\n")

print(p19)

# ════════════════════════════════════════════════════════════
dbDisconnect(con)
cat("\n╔═══════════════════════════════════════════════════════╗\n")
cat("║       ✅ SCHOOL EDA COMPLETE!                         ║\n")
cat("╚═══════════════════════════════════════════════════════╝\n\n")

cat("📊 Analysis Summary:\n")
cat("  • Selected Year:", selected_year, "\n")
cat("  • Trend Period:  2021-2025\n")
cat("  • Colour Scheme: Blue (Norfolk) & Orange (Suffolk)\n\n")
cat("📁 Charts Generated:\n")
cat("  1. plot15_school_norfolk_boxplot.png    (Attainment 8 distribution)\n")
cat("  2. plot16_school_suffolk_boxplot.png    (Attainment 8 distribution)\n")
cat("  3. plot17_school_norfolk_linechart.png  (Attainment 8 trend)\n")
cat("  4. plot18_school_suffolk_linechart.png  (Attainment 8 trend)\n")
cat("  5. plot19_school_top_towns_score.png    (Top towns by school score)\n\n")
cat("💾 Location:", chart_path, "\n\n")
