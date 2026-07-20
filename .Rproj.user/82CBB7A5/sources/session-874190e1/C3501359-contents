# 1. Loading and Cleaning House Price Data
house_df <- house_raw %>%
  mutate(
    postcode = toupper(gsub(" ", "", Postcode)), # Strip whitespace
    price = as.numeric(Price),
    year = as.integer(substr(`Date of Transfer`, 1, 4))
  ) %>%
  filter(!is.na(price) & !is.na(postcode)) %>%
  # Filter only to postcodes within Norfolk/Suffolk
  inner_join(postcodes_df, by = "postcode") %>%
  select(price, transfer_date = `Date of Transfer`, postcode, 
         property_type = `Property Type`, old_new = `Old/New`, 
         year)
