# ============================================================
# EDA.R — Exploratory Data Analysis
# 18 Diagrams: House Prices (5) | Broadband (4) |
#              Crime (5) | School (4)
# Comparative Property Investment: Norfolk vs Suffolk
# ============================================================
library(DBI); library(RSQLite)
library(dplyr); library(tidyr); library(ggplot2)
library(fmsb); library(lubridate)

BASE     <- "/Users/sumitshah/Developer/Assigment task"
plot_dir <- file.path(BASE, "output_plots")
dir.create(plot_dir, showWarnings = FALSE)

con <- dbConnect(SQLite(), file.path(BASE, "property_investment.db"))

cat("\n╔═══════════════════════════════════════════════════════╗\n")
cat("║   EDA — GENERATING ALL 18 DIAGRAMS                    ║\n")
cat("╚═══════════════════════════════════════════════════════╝\n\n")

# ─── Colour constants ────────────────────────────────────────
COL_NFK  <- "#1f78b4"   # Blue  — Norfolk
COL_SFK  <- "#e66101"   # Orange — Suffolk

NFK_COLS <- c("Norwich"="#08306b","Great Yarmouth"="#08519c",
              "King's Lynn and West Norfolk"="#2171b5",
              "North Norfolk"="#4292c6","Broadland"="#6baed6",
              "South Norfolk"="#9ecae1","Breckland"="#c6dbef")
SFK_COLS <- c("Ipswich"="#7f2704","East Suffolk"="#a63603",
              "West Suffolk"="#d94801","Babergh"="#f16913",
              "Mid Suffolk"="#fd8d3c")
ALL_COLS <- c(NFK_COLS, SFK_COLS)

# ════════════════════════════════════════════════════════════
#  SECTION 1 — HOUSE PRICES  (Plots 01 – 05)
# ════════════════════════════════════════════════════════════
cat("── HOUSE PRICES ───────────────────────────────────────\n")

hp_q <- "
  SELECT hp.price, hp.year,
         d.district_name, c.county_name
  FROM house_prices hp
  JOIN postcodes p ON hp.postcode   = p.postcode
  JOIN towns t     ON p.town_id     = t.town_id
  JOIN districts d ON t.district_id = d.district_id
  JOIN counties c  ON d.county_id   = c.county_id
"
hp_all  <- dbGetQuery(con, hp_q)
hp_2025 <- hp_all %>% filter(year == 2025)

# ── Plot 01: Box plot — Norfolk districts 2025 ───────────────
p01 <- ggplot(
  hp_2025 %>% filter(county_name == "NORFOLK"),
  aes(x = reorder(district_name, price, FUN = median),
      y = price / 1000, fill = district_name)
) +
  geom_boxplot(alpha = 0.82, outlier.size = 0.5, colour = "grey25") +
  scale_fill_manual(values = NFK_COLS) +
  labs(title    = "House Price Distribution — Norfolk Districts (2025)",
       subtitle = "Median-ordered; prices in £ thousands",
       x = "District", y = "House Price (£ thousands)") +
  theme_minimal(base_size = 12) +
  theme(legend.position = "none",
        axis.text.x  = element_text(angle = 45, hjust = 1, face = "bold"),
        plot.title   = element_text(face = "bold", size = 14, colour = COL_NFK))
ggsave(file.path(plot_dir,"plot01_house_norfolk_boxplot.png"), p01, width=9, height=6, dpi=300)
cat("  ✓ Plot 01 — Norfolk house price boxplot\n")

# ── Plot 02: Box plot — Suffolk districts 2025 ───────────────
p02 <- ggplot(
  hp_2025 %>% filter(county_name == "SUFFOLK"),
  aes(x = reorder(district_name, price, FUN = median),
      y = price / 1000, fill = district_name)
) +
  geom_boxplot(alpha = 0.82, outlier.size = 0.5, colour = "grey25") +
  scale_fill_manual(values = SFK_COLS) +
  labs(title    = "House Price Distribution — Suffolk Districts (2025)",
       subtitle = "Median-ordered; prices in £ thousands",
       x = "District", y = "House Price (£ thousands)") +
  theme_minimal(base_size = 12) +
  theme(legend.position = "none",
        axis.text.x  = element_text(angle = 45, hjust = 1, face = "bold"),
        plot.title   = element_text(face = "bold", size = 14, colour = COL_SFK))
ggsave(file.path(plot_dir,"plot02_house_suffolk_boxplot.png"), p02, width=9, height=6, dpi=300)
cat("  ✓ Plot 02 — Suffolk house price boxplot\n")

# ── Plot 03: Bar chart — Norfolk avg price by district 2025 ──
avg_hp <- hp_2025 %>%
  group_by(county_name, district_name) %>%
  summarise(avg_price = mean(price, na.rm=TRUE), .groups="drop")

p03 <- avg_hp %>% filter(county_name == "NORFOLK") %>%
  ggplot(aes(x = reorder(district_name, avg_price),
             y = avg_price / 1000, fill = district_name)) +
  geom_col(alpha = 0.9, width = 0.7) +
  geom_text(aes(label = paste0("£", round(avg_price/1000,0),"k")),
            hjust = -0.1, size = 3.5, fontface = "bold") +
  coord_flip() +
  scale_fill_manual(values = NFK_COLS) +
  labs(title    = "Average House Price — Norfolk Districts (2025)",
       x = NULL, y = "Average Price (£ thousands)") +
  theme_minimal(base_size = 12) +
  theme(legend.position = "none",
        plot.title = element_text(face="bold", size=14, colour=COL_NFK))
ggsave(file.path(plot_dir,"plot03_house_norfolk_barchart.png"), p03, width=9, height=5, dpi=300)
cat("  ✓ Plot 03 — Norfolk house price bar chart\n")

# ── Plot 04: Bar chart — Suffolk avg price by district 2025 ──
p04 <- avg_hp %>% filter(county_name == "SUFFOLK") %>%
  ggplot(aes(x = reorder(district_name, avg_price),
             y = avg_price / 1000, fill = district_name)) +
  geom_col(alpha = 0.9, width = 0.7) +
  geom_text(aes(label = paste0("£", round(avg_price/1000,0),"k")),
            hjust = -0.1, size = 3.5, fontface = "bold") +
  coord_flip() +
  scale_fill_manual(values = SFK_COLS) +
  labs(title    = "Average House Price — Suffolk Districts (2025)",
       x = NULL, y = "Average Price (£ thousands)") +
  theme_minimal(base_size = 12) +
  theme(legend.position = "none",
        plot.title = element_text(face="bold", size=14, colour=COL_SFK))
ggsave(file.path(plot_dir,"plot04_house_suffolk_barchart.png"), p04, width=9, height=5, dpi=300)
cat("  ✓ Plot 04 — Suffolk house price bar chart\n")

# ── Plot 05: Line chart — both counties 2021-2025 ────────────
yearly_hp <- hp_all %>%
  group_by(county_name, year) %>%
  summarise(avg_price = mean(price, na.rm=TRUE), .groups="drop")

p05 <- ggplot(yearly_hp, aes(x=year, y=avg_price/1000,
                              colour=county_name, group=county_name)) +
  geom_line(linewidth=1.8) +
  geom_point(size=4.5) +
  geom_label(aes(label=paste0("£",round(avg_price/1000,0),"k")),
             size=3.2, fontface="bold", show.legend=FALSE, nudge_y=2.5) +
  scale_colour_manual(values=c("NORFOLK"=COL_NFK,"SUFFOLK"=COL_SFK)) +
  scale_x_continuous(breaks=2021:2025) +
  labs(title    = "Average House Price Trend 2021–2025: Norfolk vs Suffolk",
       subtitle = "Annual average transaction price",
       x="Year", y="Average Price (£ thousands)", colour="County") +
  theme_minimal(base_size=12) +
  theme(plot.title=element_text(face="bold",size=14),
        legend.position="bottom", panel.grid.minor=element_blank())
ggsave(file.path(plot_dir,"plot05_house_linechart.png"), p05, width=10, height=6, dpi=300)
cat("  ✓ Plot 05 — House price trend line chart\n\n")

# ════════════════════════════════════════════════════════════
#  SECTION 2 — BROADBAND SPEED  (Plots 06 – 09)
# ════════════════════════════════════════════════════════════
cat("── BROADBAND SPEED ─────────────────────────────────────\n")

bb_q <- "
  SELECT bp.avg_download_speed, bp.max_download_speed,
         d.district_name, c.county_name
  FROM broadband_performance bp
  JOIN postcodes p ON bp.postcode   = p.postcode
  JOIN towns t     ON p.town_id     = t.town_id
  JOIN districts d ON t.district_id = d.district_id
  JOIN counties c  ON d.county_id   = c.county_id
  WHERE bp.avg_download_speed IS NOT NULL
"
bb_data <- dbGetQuery(con, bb_q)

# ── Plot 06: Box plot — Norfolk download speed ───────────────
p06 <- ggplot(
  bb_data %>% filter(county_name=="NORFOLK"),
  aes(x=reorder(district_name, avg_download_speed, FUN=median),
      y=avg_download_speed, fill=district_name)
) +
  geom_boxplot(alpha=0.85, outlier.size=0.5, colour="grey25") +
  scale_fill_manual(values=NFK_COLS) +
  labs(title    = "Average Download Speed Distribution — Norfolk Districts",
       subtitle = "Distribution across postcodes (Mbps)",
       x="District", y="Avg Download Speed (Mbps)") +
  theme_minimal(base_size=12) +
  theme(legend.position="none",
        axis.text.x=element_text(angle=45,hjust=1,face="bold"),
        plot.title=element_text(face="bold",size=14,colour=COL_NFK))
ggsave(file.path(plot_dir,"plot06_broadband_norfolk_boxplot.png"), p06, width=9, height=6, dpi=300)
cat("  ✓ Plot 06 — Norfolk broadband boxplot\n")

# ── Plot 07: Box plot — Suffolk download speed ───────────────
p07 <- ggplot(
  bb_data %>% filter(county_name=="SUFFOLK"),
  aes(x=reorder(district_name, avg_download_speed, FUN=median),
      y=avg_download_speed, fill=district_name)
) +
  geom_boxplot(alpha=0.85, outlier.size=0.5, colour="grey25") +
  scale_fill_manual(values=SFK_COLS) +
  labs(title    = "Average Download Speed Distribution — Suffolk Districts",
       subtitle = "Distribution across postcodes (Mbps)",
       x="District", y="Avg Download Speed (Mbps)") +
  theme_minimal(base_size=12) +
  theme(legend.position="none",
        axis.text.x=element_text(angle=45,hjust=1,face="bold"),
        plot.title=element_text(face="bold",size=14,colour=COL_SFK))
ggsave(file.path(plot_dir,"plot07_broadband_suffolk_boxplot.png"), p07, width=9, height=6, dpi=300)
cat("  ✓ Plot 07 — Suffolk broadband boxplot\n")

# ── Plot 08: Stacked bar — Norfolk avg + max speed ───────────
bb_avg_dist <- bb_data %>%
  group_by(county_name, district_name) %>%
  summarise(avg_speed = mean(avg_download_speed, na.rm=TRUE),
            max_speed = mean(max_download_speed, na.rm=TRUE),
            .groups="drop") %>%
  pivot_longer(c(avg_speed, max_speed),
               names_to="speed_type", values_to="speed") %>%
  mutate(speed_type = factor(
    ifelse(speed_type=="avg_speed","Average Speed","Max Speed"),
    levels=c("Max Speed","Average Speed")))

p08 <- bb_avg_dist %>% filter(county_name=="NORFOLK") %>%
  ggplot(aes(x=reorder(district_name,speed), y=speed, fill=speed_type)) +
  geom_col(position="stack", width=0.72, alpha=0.9) +
  scale_fill_manual(values=c("Average Speed"=COL_NFK,"Max Speed"="#a6cee3")) +
  labs(title    = "Download Speed by District — Norfolk",
       subtitle = "Stacked: Average (bottom) + Maximum (top) speeds",
       x="District", y="Download Speed (Mbps)", fill="Speed Type") +
  theme_minimal(base_size=12) +
  theme(legend.position="bottom",
        axis.text.x=element_text(angle=45,hjust=1,face="bold"),
        plot.title=element_text(face="bold",size=14,colour=COL_NFK),
        panel.grid.major.x=element_blank())
ggsave(file.path(plot_dir,"plot08_broadband_norfolk_stackedbar.png"), p08, width=9, height=6, dpi=300)
cat("  ✓ Plot 08 — Norfolk broadband stacked bar\n")

# ── Plot 09: Stacked bar — Suffolk avg + max speed ───────────
p09 <- bb_avg_dist %>% filter(county_name=="SUFFOLK") %>%
  ggplot(aes(x=reorder(district_name,speed), y=speed, fill=speed_type)) +
  geom_col(position="stack", width=0.72, alpha=0.9) +
  scale_fill_manual(values=c("Average Speed"=COL_SFK,"Max Speed"="#fdbf6f")) +
  labs(title    = "Download Speed by District — Suffolk",
       subtitle = "Stacked: Average (bottom) + Maximum (top) speeds",
       x="District", y="Download Speed (Mbps)", fill="Speed Type") +
  theme_minimal(base_size=12) +
  theme(legend.position="bottom",
        axis.text.x=element_text(angle=45,hjust=1,face="bold"),
        plot.title=element_text(face="bold",size=14,colour=COL_SFK),
        panel.grid.major.x=element_blank())
ggsave(file.path(plot_dir,"plot09_broadband_suffolk_stackedbar.png"), p09, width=9, height=6, dpi=300)
cat("  ✓ Plot 09 — Suffolk broadband stacked bar\n\n")

# ════════════════════════════════════════════════════════════
#  SECTION 3 — CRIME RATE  (Plots 10 – 14)
# ════════════════════════════════════════════════════════════
cat("── CRIME RATE ──────────────────────────────────────────\n")

# Load all crimes with population for rate calculation
crime_raw <- dbGetQuery(con, "
  SELECT cr.crime_type, cr.month,
         d.district_name, c.county_name,
         lp.population_2021
  FROM crimes cr
  JOIN lsoas l           ON cr.lsoa_code  = l.lsoa_code
  JOIN lsoa_populations lp ON l.lsoa_code = lp.lsoa_code
  JOIN districts d       ON l.district_id = d.district_id
  JOIN counties c        ON d.county_id   = c.county_id
") %>% mutate(year  = as.integer(substr(month, 1, 4)),
              month_num = as.integer(substr(month, 6, 7)))

# District population totals
dist_pop <- dbGetQuery(con, "
  SELECT d.district_name, SUM(lp.population_2021) AS dist_pop
  FROM lsoa_populations lp
  JOIN lsoas l     ON lp.lsoa_code  = l.lsoa_code
  JOIN districts d ON l.district_id = d.district_id
  GROUP BY d.district_name
")

# ── Plot 10: Box plot — Crime by district 2024 (Norfolk) ─────
crime_2024 <- crime_raw %>% filter(year == 2024) %>%
  group_by(county_name, district_name, crime_type) %>%
  summarise(crime_count = n(), .groups="drop") %>%
  left_join(dist_pop, by="district_name") %>%
  mutate(crime_rate = (crime_count / dist_pop) * 10000)

p10 <- ggplot(
  crime_2024 %>% filter(county_name=="NORFOLK"),
  aes(x=reorder(district_name, crime_rate, FUN=median),
      y=crime_rate, fill=district_name)
) +
  geom_boxplot(alpha=0.85, outlier.size=0.6, colour="grey25") +
  scale_fill_manual(values=NFK_COLS) +
  labs(title    = "Crime Rate Distribution — Norfolk Districts (2024)",
       subtitle = "Crime rate per 10,000 population across crime types",
       x="District", y="Crime Rate (per 10,000)") +
  theme_minimal(base_size=12) +
  theme(legend.position="none",
        axis.text.x=element_text(angle=45,hjust=1,face="bold"),
        plot.title=element_text(face="bold",size=14,colour=COL_NFK))
ggsave(file.path(plot_dir,"plot10_crime_norfolk_boxplot.png"), p10, width=9, height=6, dpi=300)
cat("  ✓ Plot 10 — Norfolk crime boxplot (2024)\n")

# ── Plot 11: Box plot — Crime by district 2024 (Suffolk) ─────
p11 <- ggplot(
  crime_2024 %>% filter(county_name=="SUFFOLK"),
  aes(x=reorder(district_name, crime_rate, FUN=median),
      y=crime_rate, fill=district_name)
) +
  geom_boxplot(alpha=0.85, outlier.size=0.6, colour="grey25") +
  scale_fill_manual(values=SFK_COLS) +
  labs(title    = "Crime Rate Distribution — Suffolk Districts (2024)",
       subtitle = "Crime rate per 10,000 population across crime types",
       x="District", y="Crime Rate (per 10,000)") +
  theme_minimal(base_size=12) +
  theme(legend.position="none",
        axis.text.x=element_text(angle=45,hjust=1,face="bold"),
        plot.title=element_text(face="bold",size=14,colour=COL_SFK))
ggsave(file.path(plot_dir,"plot11_crime_suffolk_boxplot.png"), p11, width=9, height=6, dpi=300)
cat("  ✓ Plot 11 — Suffolk crime boxplot (2024)\n")

# ── Plot 12 & 13: Radar — vehicle crime rate per 10,000 ──────
# Use Sept 2024 (month = "2024-09")
vehicle_radar <- crime_raw %>%
  filter(crime_type == "Vehicle crime",
         year == 2024, month_num == 9) %>%
  group_by(county_name, district_name) %>%
  summarise(veh_count = n(), .groups="drop") %>%
  left_join(dist_pop, by="district_name") %>%
  mutate(vehicle_rate = round((veh_count / dist_pop) * 10000, 2))

make_radar <- function(county, col_line, fname, subtitle_txt) {
  d <- vehicle_radar %>% filter(county_name == county) %>%
    select(district_name, vehicle_rate)
  # Need at least 3 districts for radar; use bar if fewer
  if (nrow(d) < 3) {
    p <- ggplot(d, aes(x=reorder(district_name,vehicle_rate),
                       y=vehicle_rate, fill=district_name)) +
      geom_col(alpha=0.9) + coord_flip() +
      labs(title=paste("Vehicle Crime Rate —",county,"(Sept 2024)"),
           x=NULL, y="Rate per 10,000") +
      theme_minimal() + theme(legend.position="none")
    ggsave(fname, p, width=8, height=5, dpi=300)
    return()
  }
  mat        <- as.data.frame(t(d$vehicle_rate))
  colnames(mat) <- d$district_name
  max_val    <- ceiling(max(d$vehicle_rate, na.rm=TRUE) * 1.15)
  radar_df   <- as.data.frame(rbind(rep(max_val, ncol(mat)), rep(0, ncol(mat)), mat))
  rownames(radar_df) <- c("max","min","rate")
  png(fname, width=700, height=700)
  par(mar=c(1,1,3,1))
  radarchart(as.data.frame(radar_df),
             axistype=1, pcol=col_line,
             pfcol=adjustcolor(col_line, alpha.f=0.28),
             plwd=2.5, cglcol="grey70", cglty=1,
             axislabcol="grey40",
             caxislabels=seq(0, max_val, length.out=5),
             vlcex=0.88,
             title=paste0("Vehicle Crime Rate per 10,000 — ",
                          county," Districts\n(September 2024)"))
  dev.off()
}

make_radar("NORFOLK", COL_NFK,
           file.path(plot_dir,"plot12_crime_norfolk_radar.png"),
           "Norfolk")
cat("  ✓ Plot 12 — Norfolk vehicle crime radar\n")

make_radar("SUFFOLK", COL_SFK,
           file.path(plot_dir,"plot13_crime_suffolk_radar.png"),
           "Suffolk")
cat("  ✓ Plot 13 — Suffolk vehicle crime radar\n")

# ── Plot 14: Line — drug offence rate May 2023 – Apr 2026 ────
drugs_monthly <- crime_raw %>%
  filter(crime_type == "Drugs") %>%
  mutate(month_date = as.Date(paste0(substr(month,1,7), "-01"))) %>%
  filter(month_date >= as.Date("2023-05-01"),
         month_date <= as.Date("2026-04-01")) %>%
  group_by(county_name, district_name, month_date) %>%
  summarise(drug_count = n(), .groups="drop") %>%
  left_join(dist_pop, by="district_name") %>%
  mutate(drug_rate = (drug_count / dist_pop) * 10000) %>%
  group_by(county_name, month_date) %>%
  summarise(avg_drug_rate = mean(drug_rate, na.rm=TRUE), .groups="drop")

p14 <- ggplot(drugs_monthly,
              aes(x=month_date, y=avg_drug_rate,
                  colour=county_name, group=county_name)) +
  geom_line(linewidth=1.5, alpha=0.9) +
  geom_point(size=2.5, alpha=0.85) +
  scale_colour_manual(values=c("NORFOLK"=COL_NFK,"SUFFOLK"=COL_SFK)) +
  scale_x_date(date_breaks="3 months", date_labels="%b %Y") +
  labs(title    = "Drug Offence Rate: Norfolk vs Suffolk (May 2023 – Apr 2026)",
       subtitle = "Monthly average drug offence rate per 10,000 population",
       x="Month", y="Drug Offence Rate (per 10,000)", colour="County") +
  theme_minimal(base_size=12) +
  theme(plot.title=element_text(face="bold",size=13),
        axis.text.x=element_text(angle=45,hjust=1),
        legend.position="bottom", panel.grid.minor=element_blank())
ggsave(file.path(plot_dir,"plot14_crime_drugs_linechart.png"), p14, width=12, height=6, dpi=300)
cat("  ✓ Plot 14 — Drug offence rate line chart (May 2023 – Apr 2026)\n\n")

# ════════════════════════════════════════════════════════════
#  SECTION 4 — SCHOOL ATTAINMENT  (Plots 15 – 18)
# ════════════════════════════════════════════════════════════
cat("── SCHOOL ATTAINMENT ───────────────────────────────────\n")

school_q <- "
  SELECT sa.attainment_8_score, sa.academic_year,
         d.district_name, c.county_name
  FROM school_attainments sa
  JOIN schools s   ON sa.urn        = s.urn
  JOIN postcodes p ON s.postcode    = p.postcode
  JOIN towns t     ON p.town_id     = t.town_id
  JOIN districts d ON t.district_id = d.district_id
  JOIN counties c  ON d.county_id   = c.county_id
  WHERE sa.attainment_8_score IS NOT NULL
"
school_all  <- dbGetQuery(con, school_q)
school_curr <- school_all %>% filter(academic_year == "2024-2025")

# ── Plot 15: Box plot — Norfolk Attainment 8 2024-25 ─────────
p15 <- ggplot(
  school_curr %>% filter(county_name=="NORFOLK"),
  aes(x=reorder(district_name, attainment_8_score, FUN=median),
      y=attainment_8_score, fill=district_name)
) +
  geom_boxplot(alpha=0.85, outlier.size=0.5, colour="grey25") +
  scale_fill_manual(values=NFK_COLS) +
  labs(title    = "Attainment 8 Score — Norfolk Districts (2024-2025)",
       subtitle = "Distribution of school Attainment 8 scores per district",
       x="District", y="Attainment 8 Score") +
  theme_minimal(base_size=12) +
  theme(legend.position="none",
        axis.text.x=element_text(angle=45,hjust=1,face="bold"),
        plot.title=element_text(face="bold",size=14,colour=COL_NFK))
ggsave(file.path(plot_dir,"plot15_school_norfolk_boxplot.png"), p15, width=9, height=6, dpi=300)
cat("  ✓ Plot 15 — Norfolk school Attainment 8 boxplot\n")

# ── Plot 16: Box plot — Suffolk Attainment 8 2024-25 ─────────
p16 <- ggplot(
  school_curr %>% filter(county_name=="SUFFOLK"),
  aes(x=reorder(district_name, attainment_8_score, FUN=median),
      y=attainment_8_score, fill=district_name)
) +
  geom_boxplot(alpha=0.85, outlier.size=0.5, colour="grey25") +
  scale_fill_manual(values=SFK_COLS) +
  labs(title    = "Attainment 8 Score — Suffolk Districts (2024-2025)",
       subtitle = "Distribution of school Attainment 8 scores per district",
       x="District", y="Attainment 8 Score") +
  theme_minimal(base_size=12) +
  theme(legend.position="none",
        axis.text.x=element_text(angle=45,hjust=1,face="bold"),
        plot.title=element_text(face="bold",size=14,colour=COL_SFK))
ggsave(file.path(plot_dir,"plot16_school_suffolk_boxplot.png"), p16, width=9, height=6, dpi=300)
cat("  ✓ Plot 16 — Suffolk school Attainment 8 boxplot\n")

# ── Plot 17 & 18: Line charts — Attainment 8 trend 2021-25 ───
yearly_school <- school_all %>%
  group_by(county_name, district_name, academic_year) %>%
  summarise(avg_att8 = mean(attainment_8_score, na.rm=TRUE), .groups="drop")

p17 <- ggplot(
  yearly_school %>% filter(county_name=="NORFOLK"),
  aes(x=academic_year, y=avg_att8,
      colour=district_name, group=district_name)
) +
  geom_line(linewidth=1.4, alpha=0.9) +
  geom_point(size=3.5, alpha=0.9) +
  scale_colour_manual(values=NFK_COLS) +
  labs(title    = "Average Attainment 8 Score Trend — Norfolk Districts (2021–2025)",
       subtitle = "Average score per academic year by district",
       x="Academic Year", y="Average Attainment 8 Score", colour="District") +
  theme_minimal(base_size=12) +
  theme(axis.text.x=element_text(angle=30,hjust=1,face="bold"),
        plot.title=element_text(face="bold",size=13,colour=COL_NFK),
        legend.position="right", panel.grid.minor=element_blank())
ggsave(file.path(plot_dir,"plot17_school_norfolk_linechart.png"), p17, width=11, height=6, dpi=300)
cat("  ✓ Plot 17 — Norfolk school trend line chart\n")

p18 <- ggplot(
  yearly_school %>% filter(county_name=="SUFFOLK"),
  aes(x=academic_year, y=avg_att8,
      colour=district_name, group=district_name)
) +
  geom_line(linewidth=1.4, alpha=0.9) +
  geom_point(size=3.5, alpha=0.9) +
  scale_colour_manual(values=SFK_COLS) +
  labs(title    = "Average Attainment 8 Score Trend — Suffolk Districts (2021–2025)",
       subtitle = "Average score per academic year by district",
       x="Academic Year", y="Average Attainment 8 Score", colour="District") +
  theme_minimal(base_size=12) +
  theme(axis.text.x=element_text(angle=30,hjust=1,face="bold"),
        plot.title=element_text(face="bold",size=13,colour=COL_SFK),
        legend.position="right", panel.grid.minor=element_blank())
ggsave(file.path(plot_dir,"plot18_school_suffolk_linechart.png"), p18, width=11, height=6, dpi=300)
cat("  ✓ Plot 18 — Suffolk school trend line chart\n\n")

# ════════════════════════════════════════════════════════════
dbDisconnect(con)
cat("╔═══════════════════════════════════════════════════════╗\n")
cat("║   ✅ ALL 18 EDA DIAGRAMS GENERATED SUCCESSFULLY       ║\n")
cat("╚═══════════════════════════════════════════════════════╝\n\n")
cat("House Prices   : plots 01–05  (boxplot×2, bar×2, line)\n")
cat("Broadband      : plots 06–09  (boxplot×2, stacked bar×2)\n")
cat("Crime          : plots 10–14  (boxplot×2, radar×2, drug line)\n")
cat("School         : plots 15–18  (boxplot×2, line×2)\n\n")
cat("📁 Saved to:", plot_dir, "\n\n")
