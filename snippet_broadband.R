# 2. Loading and Cleaning Broadband Data
bb_perf_clean <- bb_perf_raw %>%
  mutate(postcode = toupper(gsub(" ", "", postcode))) %>%
  inner_join(postcodes_df, by = "postcode") %>%
  select(postcode,
         avg_download_speed = `Average download speed (Mbit/s)`,
         max_download_speed = `Maximum download speed (Mbit/s)`) %>%
  mutate(across(ends_with("speed"), as.numeric))
