# ============================================================================
# GFV ACTIVATE: Data Simulation
# Purpose: Generate realistic synthetic data for testing
# ============================================================================

library(tidyverse)
library(here)
library(lubridate)

set.seed(42)  # Reproducibility

# ============================================================================
# PARAMETERS
# ============================================================================

# Time range
start_date <- as.Date("2023-01-01")
end_date <- as.Date("2024-12-31")
dates <- seq(start_date, end_date, by = "day")

# Arizona counties
az_counties <- c(
  "Apache", "Cochise", "Coconino", "Gila", "Graham", "Greenlee",
  "La Paz", "Maricopa", "Mohave", "Navajo", "Pima", "Pinal",
  "Santa Cruz", "Yavapai", "Yuma"
)

# Age groups
age_groups <- c("0-17", "18-44", "45-64", "65+")

# ============================================================================
# GENERATE SYNTHETIC DATA
# ============================================================================

#' Simulate ILI seasonality (higher in winter)
seasonal_pattern <- function(date) {
  day_of_year <- yday(date)
  # Peak in January (day ~15), trough in July (day ~195)
  baseline <- 50
  amplitude <- 100
  phase <- (day_of_year - 15) * 2 * pi / 365
  baseline + amplitude * cos(phase)
}

#' Generate weekly reports
simulated_data <- expand_grid(
  report_date = dates,
  county = az_counties,
  age_group = age_groups
) %>%
  mutate(
    # Base case rate (seasonal)
    seasonal_rate = map_dbl(report_date, seasonal_pattern),
    
    # County multiplier (Maricopa and Pima have more cases)
    county_multiplier = case_when(
      county == "Maricopa" ~ 3.0,
      county == "Pima" ~ 2.0,
      county %in% c("Apache", "Greenlee", "La Paz") ~ 0.3,
      TRUE ~ 1.0
    ),
    
    # Age group multiplier (children and elderly more susceptible)
    age_multiplier = case_when(
      age_group == "0-17" ~ 1.5,
      age_group == "65+" ~ 1.3,
      TRUE ~ 1.0
    ),
    
    # Random noise
    noise = rnorm(n(), mean = 1, sd = 0.3),
    
    # Calculate cases
    expected_cases = seasonal_rate * county_multiplier * age_multiplier * noise,
    case_count = rpois(n(), lambda = pmax(expected_cases, 0)),
    
    # Add synthetic outbreak in Pima County (Dec 2024)
    case_count = if_else(
      county == "Pima" & 
        report_date >= as.Date("2024-12-01") & 
        report_date <= as.Date("2024-12-31"),
      case_count * 2.5,  # 2.5x spike
      case_count
    )
  ) %>%
  select(report_date, county, age_group, case_count) %>%
  # Add ZIP codes (simplified - just sample)
  mutate(
    zip_code = as.character(sample(85001:85999, n(), replace = TRUE)),  # ← FIX 1: Character type
    symptoms = sample(
      c("Fever, Cough", "Cough, Fatigue", "Fever, Sore Throat", "Headache, Fatigue"),
      n(),
      replace = TRUE
    )
  )

# ============================================================================
# SAVE SIMULATED DATA
# ============================================================================

write_csv(simulated_data, here("data", "simulated", "gfv_simulated_2023_2024.csv"))

# Also save a sample as "raw" data for pipeline testing
# Remove county - it will be added via JOIN in the pipeline
write_csv(
  simulated_data %>% 
    filter(report_date >= max(report_date) - 30) %>%
    select(-county),  # ← FIX 2: Remove county column!
  here("data", "raw", "gfv_weekly_data.csv")
)

cat("✅ Generated", nrow(simulated_data), "synthetic records\n")
cat("📅 Date range:", min(simulated_data$report_date), "to", max(simulated_data$report_date), "\n")
cat("💾 Saved to data/simulated/ and data/raw/\n")


# ============================================================================
# CREATE REFERENCE DATA
# ============================================================================

# Create Arizona county populations (2020 Census estimates)
az_pop <- tibble::tribble(
  ~county,        ~population,
  "Apache",       66021,
  "Cochise",      125447,
  "Coconino",     145101,
  "Gila",         53597,
  "Graham",       38533,
  "Greenlee",     9563,
  "La Paz",       16557,
  "Maricopa",     4420568,
  "Mohave",       213267,
  "Navajo",       106717,
  "Pima",         1043433,
  "Pinal",        462999,
  "Santa Cruz",   47420,
  "Yavapai",      236209,
  "Yuma",         203881
)

write_csv(az_pop, here("data", "external", "az_county_population.csv"))

# Create ZIP-to-County crosswalk with zip_code as CHARACTER
set.seed(42)
zip_county <- tibble(
  zip_code = as.character(85001:85999),  # Character type!
  county = sample(
    az_counties, 
    999, 
    replace = TRUE, 
    prob = c(rep(0.02, 13), 0.45, 0.25)  # Weight Maricopa, Pima
  )
)

write_csv(zip_county, here("data", "external", "az_zip_county.csv"))

cat("✅ Created reference data files\n")
