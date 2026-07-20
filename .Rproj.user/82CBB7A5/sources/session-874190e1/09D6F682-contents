# Yearly aggregation (for line graphs and bar charts)
hp_yearly <- house_prices %>%
  group_by(county_name, town_name, year) %>%
  summarise(
    avg_house_price = mean(price, na.rm = TRUE),
    median_house_price = median(price, na.rm = TRUE),
    transaction_count = n(),
    .groups = "drop"
  )
