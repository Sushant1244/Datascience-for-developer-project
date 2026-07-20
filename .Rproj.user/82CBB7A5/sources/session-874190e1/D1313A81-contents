# 3. Loading and Cleaning Crime Data
unmatched_lsoas <- crimes_raw %>%
  filter(!lsoa_code %in% valid_lsoas$lsoa_code) %>%
  # Extract District from LSOA name (e.g., 'Norwich 001A' -> 'NORWICH')
  mutate(district_name = toupper(trimws(gsub("[0-9]+[A-Z]*$", "", lsoa_name))))

recovered_lsoas <- unmatched_lsoas %>%
  inner_join(districts, by = "district_name")

crimes_clean <- bind_rows(matched_crimes, recovered_lsoas)
