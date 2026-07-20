# 4. Loading and Cleaning School Data
s_info <- read_csv(f, show_col_types = FALSE)

# Handle missing OFSTED columns in newer datasets
if (!"OFSTEDRATING" %in% names(s_info)) {
  s_info$OFSTEDRATING <- NA_character_
}

s_info_clean <- s_info %>%
  select(URN, SCHNAME, TOWN, POSTCODE, OFSTEDRATING) %>%
  mutate(POSTCODE = toupper(gsub(" ", "", POSTCODE)))
