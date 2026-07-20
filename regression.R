# ============================================================
# regression.R — Linear Models (6 Models)
# For each model:  scatter + regression line,
#                  residual/fitted plot, text summary
# Models:
#   1. House Price vs Download Speed
#   2. House Price vs Drug Rate
#   3. Attainment 8 vs House Price
#   4. Attainment 8 vs Drug Rate
#   5. Download Speed vs Drug Rate
#   6. Attainment 8 vs Download Speed
# ============================================================
library(DBI); library(RSQLite)
library(dplyr); library(ggplot2); library(broom)

BASE     <- "/Users/sumitshah/Developer/Assigment task"
plot_dir <- file.path(BASE, "output_plots")
dir.create(plot_dir, showWarnings = FALSE)

con <- dbConnect(SQLite(), file.path(BASE, "property_investment.db"))

cat("\n╔═══════════════════════════════════════════════════════╗\n")
cat("║   REGRESSION ANALYSIS — 6 LINEAR MODELS               ║\n")
cat("╚═══════════════════════════════════════════════════════╝\n\n")

# ════════════════════════════════════════════════════════════
#  BUILD TOWN-LEVEL REGRESSION DATASET
# ════════════════════════════════════════════════════════════
cat("Building town-level regression dataset...\n")

# 1. House price 2025 per town
hp_town <- dbGetQuery(con, "
  SELECT t.town_name, d.district_name, c.county_name,
         AVG(hp.price) AS avg_house_price
  FROM house_prices hp
  JOIN postcodes p ON hp.postcode   = p.postcode
  JOIN towns t     ON p.town_id     = t.town_id
  JOIN districts d ON t.district_id = d.district_id
  JOIN counties c  ON d.county_id   = c.county_id
  WHERE hp.year = 2025
  GROUP BY t.town_name
")

# 2. Broadband per town
bb_town <- dbGetQuery(con, "
  SELECT t.town_name,
         AVG(bp.avg_download_speed) AS avg_download_speed
  FROM broadband_performance bp
  JOIN postcodes p ON bp.postcode   = p.postcode
  JOIN towns t     ON p.town_id     = t.town_id
  WHERE bp.avg_download_speed IS NOT NULL
  GROUP BY t.town_name
")

# 3. Drug rate per town (annual, per 10,000)
dist_pop <- dbGetQuery(con, "
  SELECT d.district_name, SUM(lp.population_2021) AS dist_pop
  FROM lsoa_populations lp
  JOIN lsoas l     ON lp.lsoa_code  = l.lsoa_code
  JOIN districts d ON l.district_id = d.district_id
  GROUP BY d.district_name
")

drug_town <- dbGetQuery(con, "
  SELECT t.town_name, d.district_name,
         COUNT(*) AS drug_count
  FROM crimes cr
  JOIN lsoas l     ON cr.lsoa_code  = l.lsoa_code
  JOIN postcodes p ON l.lsoa_code   = p.lsoa_code
  JOIN towns t     ON p.town_id     = t.town_id
  JOIN districts d ON t.district_id = d.district_id
  WHERE cr.crime_type = 'Drugs'
  GROUP BY t.town_name, d.district_name
") %>%
  left_join(dist_pop, by="district_name") %>%
  mutate(drug_rate = (drug_count / dist_pop) * 10000) %>%
  select(town_name, drug_rate)

# 4. School attainment per town (2024-2025)
school_town <- dbGetQuery(con, "
  SELECT t.town_name,
         AVG(sa.attainment_8_score) AS avg_attainment_8
  FROM school_attainments sa
  JOIN schools s   ON sa.urn        = s.urn
  JOIN postcodes p ON s.postcode    = p.postcode
  JOIN towns t     ON p.town_id     = t.town_id
  WHERE sa.academic_year = '2024-2025'
    AND sa.attainment_8_score IS NOT NULL
  GROUP BY t.town_name
")

# Merge all
reg_data <- hp_town %>%
  inner_join(bb_town,     by="town_name") %>%
  left_join(drug_town,    by="town_name") %>%
  left_join(school_town,  by="town_name") %>%
  filter(!is.na(avg_house_price),
         !is.na(avg_download_speed),
         !is.na(drug_rate),
         !is.na(avg_attainment_8)) %>%
  mutate(hp_k = avg_house_price / 1000)   # price in £ thousands

cat("  ✓ Regression dataset:", nrow(reg_data), "towns with complete data\n")
cat("  Towns:", paste(reg_data$town_name, collapse=", "), "\n\n")

# ════════════════════════════════════════════════════════════
#  HELPER FUNCTIONS
# ════════════════════════════════════════════════════════════
COL_NFK <- "#1f78b4"
COL_SFK <- "#e66101"

county_col <- function(county) ifelse(county=="NORFOLK", COL_NFK, COL_SFK)

save_scatter <- function(data, x_var, y_var, x_lab, y_lab,
                         model_num, title_txt) {
  m    <- lm(as.formula(paste(y_var,"~",x_var)), data=data)
  r2   <- round(summary(m)$r.squared, 3)
  pval <- round(summary(m)$coefficients[2,4], 4)
  plab <- ifelse(pval < 0.001, "p < 0.001", paste0("p = ", pval))

  p <- ggplot(data, aes_string(x=x_var, y=y_var, colour="county_name")) +
    geom_point(size=3.5, alpha=0.85) +
    geom_smooth(method="lm", se=TRUE, colour="grey20",
                linetype="dashed", linewidth=1.2) +
    geom_text(aes(label=town_name), size=2.8, vjust=-0.8, alpha=0.75) +
    scale_colour_manual(values=c("NORFOLK"=COL_NFK,"SUFFOLK"=COL_SFK)) +
    annotate("text", x=Inf, y=Inf, hjust=1.05, vjust=1.5, size=4,
             label=paste0("R² = ", r2, "\n", plab),
             fontface="italic", colour="grey30") +
    labs(title    = paste0("Model ", model_num, ": ", title_txt),
         subtitle = "Linear regression with 95% confidence band",
         x=x_lab, y=y_lab, colour="County") +
    theme_minimal(base_size=12) +
    theme(plot.title=element_text(face="bold",size=13),
          legend.position="bottom")
  fname <- file.path(plot_dir, paste0("model",model_num,"_scatter.png"))
  ggsave(fname, p, width=9, height=6, dpi=300)
  return(m)
}

save_residual <- function(model, model_num, title_txt) {
  diag_df <- data.frame(
    fitted    = fitted(model),
    residuals = residuals(model),
    std_res   = rstandard(model)
  )
  p_res <- ggplot(diag_df, aes(x=fitted, y=residuals)) +
    geom_point(colour=COL_NFK, size=3, alpha=0.8) +
    geom_hline(yintercept=0, linetype="dashed", colour="red", linewidth=1) +
    geom_smooth(se=FALSE, colour="grey40", linewidth=0.8, linetype="dotted") +
    labs(title    = paste0("Model ", model_num, " — Residuals vs Fitted"),
         subtitle = title_txt,
         x="Fitted Values", y="Residuals") +
    theme_minimal(base_size=12) +
    theme(plot.title=element_text(face="bold",size=13))
  ggsave(file.path(plot_dir,paste0("model",model_num,"_residual.png")),
         p_res, width=8, height=5, dpi=300)
}

save_summary_png <- function(model, model_num, title_txt) {
  s      <- summary(model)
  coefs  <- as.data.frame(coef(s))
  coefs$term <- rownames(coefs)
  r2    <- round(s$r.squared,    4)
  adj_r2 <- round(s$adj.r.squared, 4)
  fstat <- round(s$fstatistic[1], 3)
  pval  <- round(pf(s$fstatistic[1], s$fstatistic[2],
                    s$fstatistic[3], lower.tail=FALSE), 4)

  txt <- paste0(
    "Model ", model_num, ": ", title_txt, "\n\n",
    "Coefficients:\n",
    sprintf("  %-22s %10s %10s %10s %10s\n","Term","Estimate","Std.Error","t value","Pr(>|t|)"),
    paste(apply(coefs, 1, function(r)
      sprintf("  %-22s %10.4f %10.4f %10.3f %10.4f",
              r["term"],as.numeric(r["Estimate"]),
              as.numeric(r["Std. Error"]),
              as.numeric(r["t value"]),
              as.numeric(r["Pr(>|t|)"]))), collapse="\n"),
    "\n\n",
    sprintf("Multiple R-squared:  %.4f\n", r2),
    sprintf("Adjusted R-squared: %.4f\n", adj_r2),
    sprintf("F-statistic: %.3f  p-value: %.4f\n", fstat, pval)
  )
  writeLines(txt, file.path(plot_dir,paste0("model",model_num,"_summary.txt")))

  # Save summary as image
  png(file.path(plot_dir,paste0("model",model_num,"_summary.png")),
      width=700, height=340, bg="white")
  par(mar=c(0,0,0,0))
  plot.new()
  text(0.02, 0.95, txt, adj=c(0,1), cex=0.72, family="mono")
  dev.off()
}

# ════════════════════════════════════════════════════════════
#  MODEL 1: House Price vs Download Speed
# ════════════════════════════════════════════════════════════
cat("── Model 1: House Price vs Download Speed ─────────────\n")
m1 <- save_scatter(reg_data, "avg_download_speed", "hp_k",
                   "Average Download Speed (Mbps)",
                   "Average House Price (£ thousands)",
                   1, "House Price vs Download Speed")
save_residual(m1, 1, "House Price vs Download Speed")
save_summary_png(m1, 1, "House Price vs Download Speed")
cat("  ✓ Model 1: scatter, residual, summary saved\n\n")

# ════════════════════════════════════════════════════════════
#  MODEL 2: House Price vs Drug Rate
# ════════════════════════════════════════════════════════════
cat("── Model 2: House Price vs Drug Rate ──────────────────\n")
m2 <- save_scatter(reg_data, "drug_rate", "hp_k",
                   "Drug Offence Rate (per 10,000)",
                   "Average House Price (£ thousands)",
                   2, "House Price vs Drug Offence Rate")
save_residual(m2, 2, "House Price vs Drug Offence Rate")
save_summary_png(m2, 2, "House Price vs Drug Offence Rate")
cat("  ✓ Model 2: scatter, residual, summary saved\n\n")

# ════════════════════════════════════════════════════════════
#  MODEL 3: Attainment 8 vs House Price
# ════════════════════════════════════════════════════════════
cat("── Model 3: Attainment 8 vs House Price ───────────────\n")
m3 <- save_scatter(reg_data, "hp_k", "avg_attainment_8",
                   "Average House Price (£ thousands)",
                   "Average Attainment 8 Score",
                   3, "Attainment 8 Score vs House Price")
save_residual(m3, 3, "Attainment 8 Score vs House Price")
save_summary_png(m3, 3, "Attainment 8 Score vs House Price")
cat("  ✓ Model 3: scatter, residual, summary saved\n\n")

# ════════════════════════════════════════════════════════════
#  MODEL 4: Attainment 8 vs Drug Rate
# ════════════════════════════════════════════════════════════
cat("── Model 4: Attainment 8 vs Drug Offence Rate ─────────\n")
m4 <- save_scatter(reg_data, "drug_rate", "avg_attainment_8",
                   "Drug Offence Rate (per 10,000)",
                   "Average Attainment 8 Score",
                   4, "Attainment 8 Score vs Drug Offence Rate")
save_residual(m4, 4, "Attainment 8 Score vs Drug Offence Rate")
save_summary_png(m4, 4, "Attainment 8 Score vs Drug Offence Rate")
cat("  ✓ Model 4: scatter, residual, summary saved\n\n")

# ════════════════════════════════════════════════════════════
#  MODEL 5: Download Speed vs Drug Rate
# ════════════════════════════════════════════════════════════
cat("── Model 5: Download Speed vs Drug Offence Rate ───────\n")
m5 <- save_scatter(reg_data, "drug_rate", "avg_download_speed",
                   "Drug Offence Rate (per 10,000)",
                   "Average Download Speed (Mbps)",
                   5, "Download Speed vs Drug Offence Rate")
save_residual(m5, 5, "Download Speed vs Drug Offence Rate")
save_summary_png(m5, 5, "Download Speed vs Drug Offence Rate")
cat("  ✓ Model 5: scatter, residual, summary saved\n\n")

# ════════════════════════════════════════════════════════════
#  MODEL 6: Attainment 8 vs Download Speed
# ════════════════════════════════════════════════════════════
cat("── Model 6: Attainment 8 vs Download Speed ────────────\n")
m6 <- save_scatter(reg_data, "avg_download_speed", "avg_attainment_8",
                   "Average Download Speed (Mbps)",
                   "Average Attainment 8 Score",
                   6, "Attainment 8 Score vs Download Speed")
save_residual(m6, 6, "Attainment 8 Score vs Download Speed")
save_summary_png(m6, 6, "Attainment 8 Score vs Download Speed")
cat("  ✓ Model 6: scatter, residual, summary saved\n\n")

# ════════════════════════════════════════════════════════════
#  DIAGNOSTIC SUMMARY CHART — R² and p-value all 6 models
# ════════════════════════════════════════════════════════════
cat("── Diagnostic Summary Chart ────────────────────────────\n")
model_labels <- c(
  "M1: HP vs Speed","M2: HP vs Drug",
  "M3: Att8 vs HP","M4: Att8 vs Drug",
  "M5: Speed vs Drug","M6: Att8 vs Speed"
)
model_list <- list(m1,m2,m3,m4,m5,m6)

stats_df <- data.frame(
  model   = model_labels,
  r2      = sapply(model_list, function(m) round(summary(m)$r.squared, 3)),
  p_value = sapply(model_list, function(m) {
    s <- summary(m); f <- s$fstatistic
    round(pf(f[1],f[2],f[3],lower.tail=FALSE), 4)
  }),
  sig     = sapply(model_list, function(m) {
    s <- summary(m); f <- s$fstatistic
    p <- pf(f[1],f[2],f[3],lower.tail=FALSE)
    ifelse(p<0.001,"***",ifelse(p<0.01,"**",ifelse(p<0.05,"*","ns")))
  })
)

p_sum <- ggplot(stats_df, aes(x=model, y=r2, fill=r2)) +
  geom_col(width=0.65, alpha=0.9) +
  geom_text(aes(label=paste0("R²=",r2,"\n",sig)),
            vjust=-0.3, size=3.6, fontface="bold") +
  scale_fill_gradient(low="#c6dbef", high="#08306b") +
  labs(title    = "Diagnostic Summary — R² for All 6 Linear Models",
       subtitle = "Significance: *** p<0.001  ** p<0.01  * p<0.05  ns = not significant",
       x=NULL, y="R² (Coefficient of Determination)") +
  ylim(0, max(stats_df$r2) * 1.25) +
  theme_minimal(base_size=12) +
  theme(legend.position="none",
        axis.text.x=element_text(angle=30,hjust=1,face="bold",size=10),
        plot.title=element_text(face="bold",size=14))
ggsave(file.path(plot_dir,"model_summary_chart.png"), p_sum, width=12, height=6, dpi=300)

# Save stats as CSV
write.csv(stats_df, file.path(plot_dir,"model_summary_stats.csv"), row.names=FALSE)
cat("  ✓ model_summary_chart.png\n")
cat("  ✓ model_summary_stats.csv\n\n")

# Print full summary table
cat("═══════════════════════════════════════════════════════\n")
cat(sprintf("  %-22s  %6s  %8s  %s\n","Model","R²","p-value","Sig"))
cat("───────────────────────────────────────────────────────\n")
for(i in 1:nrow(stats_df))
  cat(sprintf("  %-22s  %6.3f  %8.4f  %s\n",
              stats_df$model[i], stats_df$r2[i],
              stats_df$p_value[i], stats_df$sig[i]))
cat("═══════════════════════════════════════════════════════\n\n")

dbDisconnect(con)
cat("╔═══════════════════════════════════════════════════════╗\n")
cat("║   ✅ ALL 6 LINEAR MODELS COMPLETE                     ║\n")
cat("╚═══════════════════════════════════════════════════════╝\n\n")
cat("Each model produced:\n")
cat("  • modelN_scatter.png  — scatter plot with regression line\n")
cat("  • modelN_residual.png — residuals vs fitted values plot\n")
cat("  • modelN_summary.png  — coefficient table & R² summary\n")
cat("  • modelN_summary.txt  — plain text summary\n\n")
cat("📁 Saved to:", plot_dir, "\n\n")
