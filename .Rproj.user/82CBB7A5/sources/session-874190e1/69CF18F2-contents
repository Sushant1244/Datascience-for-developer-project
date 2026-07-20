getwd()
list.files()
library(tidyverse)
library(ggplot2)


house2021 <- read.csv("House Pricing 2021.csv")
house2022 <- read.csv("House Pricing 2022.csv")
house2023 <- read.csv("House Pricing 2023.csv")
house2024 <- read.csv("House Pricing 2024.csv")
house2025 <- read.csv("House Pricing 2025.csv")

cols <- c("Price", "Date", "Postcode", "PropertyType", "Town")
house2021 <- read.csv("House Pricing 2021.csv", header = FALSE)
ncol(house2021)
head(house2021)

cols <- c(
  "TransactionID","Price","DateOfTransfer","Postcode",
  "PropertyType","OldNew","Duration","PAON","SAON",
  "Street","Locality","TownCity","District","County",
  "PPDCategory","RecordStatus"
)


house2021 <- read.csv(
  "House Pricing 2021.csv",
  header = FALSE,
  col.names = cols
)

ncol(house2021)
cols <- c(
  "TransactionID",
  "Price",
  "DateOfTransfer",
  "Postcode",
  "PropertyType",
  "OldNew",
  "Duration",
  "PAON",
  "SAON",
  "Street",
  "Locality",
  "TownCity",
  "District",
  "County",
  "PPDCategory",
  "RecordStatus"
)



house2021 <- read.csv(
  "House Pricing 2021.csv",
  header = FALSE,
  col.names = cols
)


house2022 <- read.csv("House Pricing 2022.csv", header = FALSE, col.names = cols)
house2023 <- read.csv("House Pricing 2023.csv", header = FALSE, col.names = cols)
house2024 <- read.csv("House Pricing 2024.csv", header = FALSE, col.names = cols)
house2025 <- read.csv("House Pricing 2025.csv", header = FALSE, col.names = cols)

house_data <- rbind(house2021, house2022, house2023, house2024, house2025)


str(house_data)
head(house_data)

house_data <- rbind(
  house2021,
  house2022,
  house2023,
  house2024,
  house2025
)

dim(house_data)

View(house_data)

#Keep only Norfolk and Suffolk data
house_data <- subset(house_data,
                     County %in% c("NORFOLK", "SUFFOLK"))

table(house_data$County)

#Select important towns only
towns <- c("NORWICH", "KING'S LYNN", "GREAT YARMOUTH",
           "THETFORD", "IPSWICH", "LOWESTOFT",
           "BURY ST EDMUNDS", "FELIXSTOWE")
#Find average house price by town
aggregate(Price ~ TownCity, data = house_data, mean)

# Import crime data
list.files("Crime Data")
list.files("Crime Data", recursive = TRUE)
list.files("Crime Data/2023-05")
crime_data <- read.csv("Crime Data/2023-05/2023-05-norfolk-street.csv")
list.files("Crime Data/2023-05")
head(crime_data)

#Get all CSV files inside Crime Data folder
files <- list.files("Crime Data",
                    pattern = "\\.csv$",
                    recursive = TRUE,
                    full.names = TRUE)

files

#Import all files
crime_list <- lapply(files, read.csv)
# Merge into one dataset
crime_data <- do.call(rbind, crime_list)

#Check
dim(crime_data)
View(crime_data)


#Import BoardBand Data

broadband1 <- read.csv("Boardband/Broadband Speed 1.csv")
broadband2 <- read.csv("Boardband/Broadband Speed 2.csv")

#merge
broadband_data <- rbind(broadband1, broadband2)

ncol(broadband1)
ncol(broadband2)

colnames(broadband1)
colnames(broadband2)

head(broadband1)
head(broadband2)

common_cols <- intersect(colnames(broadband1), colnames(broadband2))

broadband1 <- broadband1[, common_cols]
broadband2 <- broadband2[, common_cols]

class(broadband1)
class(broadband2)

str(broadband1)
str(broadband2)

broadband1 <- read.csv2("Boardband/Broadband Speed 1.csv")
broadband2 <- read.csv2("Boardband/Broadband Speed 2.csv")

class(broadband1)
dim(broadband1)

readLines("Boardband/Broadband Speed 1.csv", n = 3)

broadband1 <- read.csv(
  "Boardband/Broadband Speed 1.csv",
  header = TRUE,
  stringsAsFactors = FALSE
)

broadband2 <- read.csv(
  "Boardband/Broadband Speed 2.csv",
  header = TRUE,
  stringsAsFactors = FALSE
)

dim(broadband1)
dim(broadband2)


ncol(broadband1)
ncol(broadband2)

broadband_data <- broadband1
colnames(broadband_data)

colnames(house_data)
colnames(crime_data)
colnames(broadband_data)

# Clean House Data
house_clean <- house_data[, c("Price", "Postcode", "TownCity", "District", "County")]

head(house_clean)

#Convert price to numeric:
house_clean$Price <- as.numeric(house_clean$Price)

#Remove the missing value
house_clean <- na.omit(house_clean)

#House Price Chart
barplot(
  house_summary$Price,
  names.arg = house_summary$TownCity,
  las = 2,
  main = "Average House Price by Town"
)

ggplot(house_data %>% filter(Year == 2025),
       aes(x = District, y = Price)) +
  geom_boxplot()

#Clean Crime data
crime_clean <- crime_data[, c("Month", "LSOA.name", "Crime.type")]

head(crime_clean)

# Remove Missing VAlue
crime_clean <- na.omit(crime_clean)


#Crime Chart
barplot(
  crime_summary$CrimeCount,
  main = "Crime Count by Area"
)

#Clean Boardband Data
broadband_clean <- broadband_data[, c(
  "postcode",
  "postcode.area",
  "Average.download.speed..Mbit.s."
)]

head(broadband_clean)


barplot(
  broadband_summary$Average.download.speed..Mbit.s.,
  main = "Average Broadband Speed"
)




#summary Analysis Average house price by town
house_summary <- aggregate(Price ~ TownCity, data = house_clean, mean)
head(house_summary)

barplot(house_summary$Price)


# Crime Count
crime_summary <- aggregate(Crime.type ~ LSOA.name, data = crime_clean, length)
# Rename Column
colnames(crime_summary)[2] <- "CrimeCount"

#Broadband average speed
broadband_summary <- aggregate(
  Average.download.speed..Mbit.s. ~ postcode.area,
  data = broadband_clean,
  mean
)

# Visualisation
barplot(house_summary$Price, names.arg = house_summary$TownCity)

#Cheap house = higher score
house_summary$HouseScore <- rank(-house_summary$Price)

#Crime Score Low crime = higher score
crime_summary$CrimeScore <- rank(crime_summary$CrimeCount)


#Broadband Score High speed = higher score
broadband_summary$BroadbandScore <- rank(
  broadband_summary$Average.download.speed..Mbit.s.
)


head(house_summary)
head(crime_summary)
head(broadband_summary)



#Import Population / Postcode Lookup Data
postcode_lookup <- read.csv("PCD_OA21_LSOA21_MSOA21_LAD_MAY26_UK_LU.csv")

#Check structure:
str(postcode_lookup)
colnames(postcode_lookup)
head(postcode_lookup)

#Import Population Data
population_data <- read.csv("Population2011_1656567141570.csv")

str(population_data)
colnames(population_data)

# Import School Data

list.files("2021-2022")

list.files("Sufflok 2021-2022")


school_2021 <- read.csv("2021-2022/school.csv")
school_2022 <- read.csv("2022-2023/school.csv")
school_2023 <- read.csv("2023-2024/school.csv")
school_2024 <- read.csv("2024-2025/school.csv")


file.info("2021-2022")$isdir

list.files()

school_norfolk_2021 <- read.csv("2021-2022")

list.files("2021-2022")

school_norfolk_2021 <- read.csv("2021-2022/926_ks4final.csv")
str(school_norfolk_2021)
colnames(school_norfolk_2021)

school_info_norfolk_2021 <- read.csv("2021-2022/926_school_information.csv")
colnames(school_info_norfolk_2021)

list.files("2022-2023")
list.files("2023-2024")
list.files("2024-2025")

list.files("Sufflok 2021-2022")
list.files("Sufflock 2022-2023")
list.files("Sufflok 2023-2024")
list.files("Sufflok 2024-2025")

#Norfolk 2022,2023,2024
school_norfolk_2022 <- read.csv("2022-2023/926_ks4final.csv")
school_norfolk_2023 <- read.csv("2023-2024/926_ks4final.csv")
school_norfolk_2024 <- read.csv("2024-2025/926_ks4final.csv")
dim(school_norfolk_2024)
dim(school_norfolk_2023)
dim(school_norfolk_2022)


school_suffolk_2021 <- read.csv("Sufflok 2021-2022/935_ks4final.csv")
school_suffolk_2022 <- read.csv("Sufflock 2022-2023/935_ks4final.csv")
school_suffolk_2023 <- read.csv("Sufflok 2023-2024/935_ks4final.csv")
school_suffolk_2024 <- read.csv("Sufflok 2024-2025/935_ks4final.csv")

# Add Year and County
school_norfolk_2021$Year <- "2021-2022"
school_norfolk_2022$Year <- "2022-2023"
school_norfolk_2023$Year <- "2023-2024"
school_norfolk_2024$Year <- "2024-2025"

school_norfolk_2021$County <- "Norfolk"
school_norfolk_2022$County <- "Norfolk"
school_norfolk_2023$County <- "Norfolk"


# Suffolk
school_suffolk_2021$Year <- "2021-2022"
school_suffolk_2022$Year <- "2022-2023"
school_suffolk_2023$Year <- "2023-2024"
school_suffolk_2024$Year <- "2024-2025"

school_suffolk_2021$County <- "Suffolk"
school_suffolk_2022$County <- "Suffolk"
school_suffolk_2023$County <- "Suffolk"
school_suffolk_2024$County <- "Suffolk"
school_norfolk_2024$County <- "Norfolk"

merged_school <- merge(
  school_norfolk_2021,
  school_info_norfolk_2021,
  by = "URN"
)
colnames(school_norfolk_2021)

colnames(school_info_norfolk_2021)

dim(school_norfolk_2021)
dim(school_norfolk_2022)
dim(school_norfolk_2023)
dim(school_norfolk_2024)

dim(school_suffolk_2021)
dim(school_suffolk_2022)
dim(school_suffolk_2023)
dim(school_suffolk_2024)

length(colnames(school_norfolk_2021))
length(colnames(school_norfolk_2022))
length(colnames(school_norfolk_2023))
length(colnames(school_norfolk_2024))
# Keep common columns only
common_cols <- Reduce(intersect, list(
  colnames(school_norfolk_2021),
  colnames(school_norfolk_2022),
  colnames(school_norfolk_2023),
  colnames(school_norfolk_2024),
  colnames(school_suffolk_2021),
  colnames(school_suffolk_2022),
  colnames(school_suffolk_2023),
  colnames(school_suffolk_2024)
))

length(common_cols)



school_norfolk_2021 <- school_norfolk_2021[, common_cols]
school_norfolk_2022 <- school_norfolk_2022[, common_cols]
school_norfolk_2023 <- school_norfolk_2023[, common_cols]
school_norfolk_2024 <- school_norfolk_2024[, common_cols]

school_suffolk_2021 <- school_suffolk_2021[, common_cols]
school_suffolk_2022 <- school_suffolk_2022[, common_cols]
school_suffolk_2023 <- school_suffolk_2023[, common_cols]
school_suffolk_2024 <- school_suffolk_2024[, common_cols]


school_data <- rbind(
  school_norfolk_2021,
  school_norfolk_2022,
  school_norfolk_2023,
  school_norfolk_2024,
  school_suffolk_2021,
  school_suffolk_2022,
  school_suffolk_2023,
  school_suffolk_2024
)


library(dplyr)

school_data <- bind_rows(
  school_norfolk_2021,
  school_norfolk_2022,
  school_norfolk_2023,
  school_norfolk_2024,
  school_suffolk_2021,
  school_suffolk_2022,
  school_suffolk_2023,
  school_suffolk_2024
)


school_norfolk_2021[] <- lapply(school_norfolk_2021, as.character)
school_norfolk_2022[] <- lapply(school_norfolk_2022, as.character)
school_norfolk_2023[] <- lapply(school_norfolk_2023, as.character)
school_norfolk_2024[] <- lapply(school_norfolk_2024, as.character)

school_suffolk_2021[] <- lapply(school_suffolk_2021, as.character)
school_suffolk_2022[] <- lapply(school_suffolk_2022, as.character)
school_suffolk_2023[] <- lapply(school_suffolk_2023, as.character)
school_suffolk_2024[] <- lapply(school_suffolk_2024, as.character)


library(dplyr)

school_data <- bind_rows(
  school_norfolk_2021,
  school_norfolk_2022,
  school_norfolk_2023,
  school_norfolk_2024,
  school_suffolk_2021,
  school_suffolk_2022,
  school_suffolk_2023,
  school_suffolk_2024
)

#  Boxplot (2025) Norfolk vs Suffolk
ggplot(house2025, aes(x = County, y = Price)) +
  geom_boxplot()

#Boxplot (2025, Town level)
ggplot(house2025, aes(x = TownCity, y = Price)) +
  geom_boxplot()


# Bar chart (average price by town, 2025)
house2025 %>%
  group_by(TownCity) %>%
  summarise(avg_price = mean(Price, na.rm = TRUE)) %>%
  ggplot(aes(x = reorder(TownCity, avg_price), y = avg_price, fill = avg_price)) +
  geom_bar(stat = "identity") +
  scale_fill_gradient(low = "lightblue", high = "darkblue") +
  theme(axis.text.x = element_text(angle = 45, hjust = 1))


#Bar chart (Norfolk vs Suffolk avg price)
house2025 %>%
  group_by(County) %>%
  summarise(avg_price = mean(Price, na.rm=TRUE)) %>%
  ggplot(aes(x=County, y=avg_price)) +
  geom_bar(stat="identity")

# Line chart (2021–2025 Norfolk)
names(house_data)
library(lubridate)

house_data <- house_data %>%
  mutate(Year = year(DateOfTransfer))

#Line chart (2021–2025 Norfolk)
house_data %>%
  filter(County=="Norfolk") %>%
  group_by(Year) %>%
  summarise(avg_price=mean(Price)) %>%
  ggplot(aes(x=Year, y=avg_price)) +
  geom_line()

str(house_data)
summary(house_data$Year)
summary(house_data$Price)

table(house_data$County)

house_data$County <- trimws(house_data$County)

unique(house_data$County)


str(house_data$Price)

house_data$Price <- as.numeric(house_data$Price)

house_data %>%
  filter(County == "Norfolk") %>%
  group_by(Year) %>%
  summarise(avg_price = mean(Price, na.rm=TRUE))


#Boxplot download speed
names(broadband_data)
glimpse(broadband_data)

ggplot(broadband_data, aes(x = CorrectColumnName, y = DownloadSpeed)) +
  geom_boxplot()


ggplot(broadband_data, aes(x = <correct_location_column>, y = <correct_speed_column>)) +
  geom_boxplot()

ggplot(broadband_data, aes(x = Local_Authority, y = DownloadSpeed)) +
  geom_boxplot()

ggplot(broadband_data, aes(x = District, y = DownloadSpeed)) +
  
  geom_boxplot()

head(broadband_data)

broadband_data <- broadband_data %>%
  rename(
    avg_speed = Average.download.speed..Mbit.s.,
    median_speed = Median.download.speed..Mbit.s.,
    max_speed = Maximum.download.speed..Mbit.s.,
    postcode_area = postcode.area
  )

ggplot(broadband_data, aes(x = postcode_area, y = avg_speed)) +
  geom_boxplot() +
  theme(axis.text.x = element_text(angle = 90))


bb_clean %>%
  filter(County %in% c("Norfolk", "Suffolk")) %>%
  ggplot(aes(x = County, y = avg_speed)) +
  geom_boxplot()