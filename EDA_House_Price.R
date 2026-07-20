# ============================================================
# House Price EDA - District & Town Level Analysis
# Comparative Property Investment: Norfolk vs Suffolk
# ============================================================
library(tidyverse)
library(DBI)
library(RSQLite)

BASE        <- "/Users/sumitshah/Developer/Assigment task"   # Project root
chart_path  <- file.path(BASE, "Charts", "house_price")
dir.create(chart_path, showWarnings = FALSE, recursive = TRUE)

cat("\n╔═══════════════════════════════════════════════════════╗\n")
cat("║     HOUSE PRICE ANALYSIS - VISUALIZATION SUITE        ║\n")
cat("╚═══════════════════════════════════════════════════════╝\n\n")

# ============================================================
# CONFIGURATION
# ============================================================
color_norfolk  <- "#1f78b4"   # Blue
color_suffolk  <- "#e66101"   # Orange

district_colors <- c(
  # Norfolk districts (blues)
  "Norwich"                  = "#08306b",
  "Great Yarmouth"           = "#08519c",
  "King's Lynn and West Norfolk" = "#2171b5",
  "North Norfolk"            = "#4292c6",
  "Broadland"                = "#6baed6",
  "South Norfolk"            = "#9ecae1",
  "Breckland"                = "#c6dbef",
  # Suffolk districts (oranges)
  "Ipswich"                  = "#7f2704",
  "East Suffolk"             = "#a63603",
  "West Suffolk"             = "#d94801",
  "Babergh"                  = "#f16913",
  "Mid Suffolk"              = "#fd8d3c"
)

selected_year <- 2025
cat("Settings: Blue (Norfolk) & Orange (Suffolk)\n")
cat("Selected Year:", selected_year, "\n\n")

# ============================================================
# DATABASE CONNECTION
# ============================================================
db_file <- file.path(BASE, "property_investment.db")
if (!file.exists(db_file)) { stop("Database not found. Run db_builder.R first.") }
con <- dbConnect(SQLite(), db_file)
cat("✓ Connected to database:", db_file, "\n\n")

# ============================================================
# LOAD DATA
# ============================================================
house_q <- "
  SELECT hp.price, hp.year, d.district_name, c.county_name
  FROM house_prices hp
  JOIN postcodes p ON hp.postcode = p.postcode
  JOIN towns t     ON p.town_id   = t.town_id
  JOIN districts d ON t.district_id = d.district_id
  JOIN counties c  ON d.county_id   = c.county_id
"
house_all  <- dbGetQuery(con, house_q)
house_2025 <- house_all %>% filter(year == selected_year)
cat("✓ House price records loaded:", format(nrow(house_all), big.mark = ","), "total rows\n")
cat("✓ Year", selected_year, "subset:", format(nrow(house_2025), big.mark = ","), "rows\n\n")

# ════════════════════════════════════════════════════════════
cat("[SECTION 1] Boxplots — Price Distribution by District\n")
cat("────────────────────────────────────────────────────────\n")
# ════════════════════════════════════════════════════════════

# Plot 1 — Norfolk Boxplot
p1 <- ggplot(
  house_2025 %>% filter(county_name == "NORFOLK"),
  aes(x = reorder(district_name, price, FUN = median), y = price / 1000, fill = district_name)
) +
  geom_boxplot(alpha = 0.8, outlier.size = 0.6, colour = "grey30") +
  scale_fill_manual(values = district_colors) +
  labs(
    title    = paste("House Price Distribution — Norfolk Districts (", selected_year, ")", sep = ""),
    subtitle = "Median-ordered; prices in £ thousands",
    x = "District", y = "House Price (£ thousands)"
  ) +
  theme_minimal(base_size = 12) +
  theme(
    legend.position = "none",
    axis.text.x     = element_text(angle = 45, hjust = 1, face = "bold"),
    plot.title      = element_text(face = "bold", size = 14, colour = color_norfolk)
  )
ggsave(file.path(chart_path, "plot01_house_norfolk_boxplot.png"), p1, width = 9, height = 6, dpi = 300)
cat("  ✓ plot01_house_norfolk_boxplot.png\n")

# Show the plot
print(p1)

# Plot 2 — Suffolk Boxplot
p2 <- ggplot(
  house_2025 %>% filter(county_name == "SUFFOLK"),
  aes(x = reorder(district_name, price, FUN = median), y = price / 1000, fill = district_name)
) +
  geom_boxplot(alpha = 0.8, outlier.size = 0.6, colour = "grey30") +
  scale_fill_manual(values = district_colors) +
  labs(
    title    = paste("House Price Distribution — Suffolk Districts (", selected_year, ")", sep = ""),
    subtitle = "Median-ordered; prices in £ thousands",
    x = "District", y = "House Price (£ thousands)"
  ) +
  theme_minimal(base_size = 12) +
  theme(
    legend.position = "none",
    axis.text.x     = element_text(angle = 45, hjust = 1, face = "bold"),
    plot.title      = element_text(face = "bold", size = 14, colour = color_suffolk)
  )
ggsave(file.path(chart_path, "plot02_house_suffolk_boxplot.png"), p2, width = 9, height = 6, dpi = 300)
cat("  ✓ plot02_house_suffolk_boxplot.png\n")

# Show the plot
print(p2)

# ════════════════════════════════════════════════════════════
cat("\n[SECTION 2] Bar Charts — Average Price by District\n")
cat("────────────────────────────────────────────────────────\n")
# ════════════════════════════════════════════════════════════

avg_prices <- house_2025 %>%
  group_by(county_name, district_name) %>%
  summarise(avg_price = mean(price, na.rm = TRUE), .groups = "drop")

# Plot 3 — Norfolk Bar Chart
p3 <- avg_prices %>% filter(county_name == "NORFOLK") %>%
  ggplot(aes(x = reorder(district_name, avg_price), y = avg_price / 1000, fill = district_name)) +
  geom_col(alpha = 0.9, width = 0.7) +
  geom_text(aes(label = paste0("£", round(avg_price / 1000, 0), "k")),
            hjust = -0.1, size = 3.5, fontface = "bold") +
  coord_flip() +
  scale_fill_manual(values = district_colors) +
  labs(
    title    = paste("Average House Price — Norfolk Districts (", selected_year, ")", sep = ""),
    subtitle = "Sorted by average price",
    x = NULL, y = "Average Price (£ thousands)"
  ) +
  theme_minimal(base_size = 12) +
  theme(
    legend.position = "none",
    plot.title      = element_text(face = "bold", size = 14, colour = color_norfolk)
  )
ggsave(file.path(chart_path, "plot03_house_norfolk_barchart.png"), p3, width = 9, height = 5, dpi = 300)
cat("  ✓ plot03_house_norfolk_barchart.png\n")
# Show the plot
print(p3)
# Plot 4 — Suffolk Bar Chart
p4 <- avg_prices %>% filter(county_name == "SUFFOLK") %>%
  ggplot(aes(x = reorder(district_name, avg_price), y = avg_price / 1000, fill = district_name)) +
  geom_col(alpha = 0.9, width = 0.7) +
  geom_text(aes(label = paste0("£", round(avg_price / 1000, 0), "k")),
            hjust = -0.1, size = 3.5, fontface = "bold") +
  coord_flip() +
  scale_fill_manual(values = district_colors) +
  labs(
    title    = paste("Average House Price — Suffolk Districts (", selected_year, ")", sep = ""),
    subtitle = "Sorted by average price",
    x = NULL, y = "Average Price (£ thousands)"
  ) +
  theme_minimal(base_size = 12) +
  theme(
    legend.position = "none",
    plot.title      = element_text(face = "bold", size = 14, colour = color_suffolk)
  )
ggsave(file.path(chart_path, "plot04_house_suffolk_barchart.png"), p4, width = 9, height = 5, dpi = 300)
cat("  ✓ plot04_house_suffolk_barchart.png\n")

# Show the plot
print(p4)

# ════════════════════════════════════════════════════════════
cat("\n[SECTION 3] Line Chart — Annual Price Trends (2021-2025)\n")
cat("────────────────────────────────────────────────────────\n")
# ════════════════════════════════════════════════════════════

yearly_avg <- house_all %>%
  group_by(county_name, year) %>%
  summarise(avg_price = mean(price, na.rm = TRUE), .groups = "drop")

p5 <- ggplot(yearly_avg, aes(x = year, y = avg_price / 1000, colour = county_name, group = county_name)) +
  geom_line(linewidth = 1.6, alpha = 0.9) +
  geom_point(size = 4, alpha = 0.95) +
  geom_label(aes(label = paste0("£", round(avg_price / 1000, 0), "k")),
             size = 3, fontface = "bold", show.legend = FALSE, nudge_y = 2) +
  scale_colour_manual(values = c("NORFOLK" = color_norfolk, "SUFFOLK" = color_suffolk)) +
  scale_x_continuous(breaks = 2021:2025) +
  labs(
    title    = "Average House Price Trend (2021-2025): Norfolk vs Suffolk",
    subtitle = "Annual average transaction prices",
    x = "Year", y = "Average Price (£ thousands)", colour = "County"
  ) +
  theme_minimal(base_size = 12) +
  theme(
    plot.title      = element_text(face = "bold", size = 14),
    legend.position = "bottom",
    panel.grid.minor = element_blank()
  )
ggsave(file.path(chart_path, "plot05_house_linechart.png"), p5, width = 10, height = 6, dpi = 300)
cat("  ✓ plot05_house_linechart.png\n")

# Show the plot
print(p5)
# ════════════════════════════════════════════════════════════
dbDisconnect(con)
cat("\n╔═══════════════════════════════════════════════════════╗\n")
cat("║       ✅ HOUSE PRICE EDA COMPLETE!                    ║\n")
cat("╚═══════════════════════════════════════════════════════╝\n\n")

cat("📊 Analysis Summary:\n")
cat("  • Selected Year:", selected_year, "\n")
cat("  • Trend Period:  2021-2025\n")
cat("  • Colour Scheme: Blue (Norfolk) & Orange (Suffolk)\n\n")

cat("📁 Charts Generated:\n")
cat("  1. plot01_house_norfolk_boxplot.png  (price distribution)\n")
cat("  2. plot02_house_suffolk_boxplot.png  (price distribution)\n")
cat("  3. plot03_house_norfolk_barchart.png (average by district)\n")
cat("  4. plot04_house_suffolk_barchart.png (average by district)\n")
cat("  5. plot05_house_linechart.png        (annual trend)\n\n")
cat("💾 Location:", chart_path, "\n\n")
