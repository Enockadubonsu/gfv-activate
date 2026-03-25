# ============================================================================
# GFV ACTIVATE: Data Pipeline
# Purpose: Extract, Transform, Load weekly GFV data
# ============================================================================

library(tidyverse)
library(here)
library(lubridate)
source(here("scripts", "utils.R"))

# Configuration
config <- config::get(file = here("config.yml"))

# ============================================================================
# EXTRACT
# ============================================================================

#' Load raw GFV data
#' TODO: Replace with actual database connection or API call
load_raw_data <- function() {
  # Placeholder: Read from CSV
  # In production, this would be:
  # DBI::dbGetQuery(con, "SELECT * FROM gfv_reports WHERE ...")
  
  raw_data <- read_csv(
    here("data", "raw", "gfv_weekly_data.csv"),
    col_types = cols(
      report_date = col_date(format = "%Y-%m-%d"),
      zip_code = col_character(),
      age_group = col_character(),
      symptoms = col_character(),
      case_count = col_double()
    )
  )
  
  cat("📥 Loaded", nrow(raw_data), "raw records\n")
  return(raw_data)
}

# ============================================================================
# TRANSFORM
# ============================================================================

#' Clean and process data
process_data <- function(raw_data) {
  
  # Step 1: Clean column names and dates
  cleaned <- clean_gfv_data(raw_data)
  
  # Step 2: Add geographic information
  # Load county-ZIP crosswalk WITH EXPLICIT COLUMN TYPES
  zip_county <- read_csv(
    here("data", "external", "az_zip_county.csv"),
    col_types = cols(
      zip_code = col_character(),  # ← CRITICAL: Force character type
      county = col_character()
    ),
    show_col_types = FALSE
  )
  
  cleaned <- cleaned %>%
    left_join(zip_county, by = "zip_code")
  
  # Step 3: Aggregate to weekly county-level
  weekly_county <- cleaned %>%
    group_by(epiweek, county, age_group) %>%
    summarise(
      cases = sum(case_count, na.rm = TRUE),
      reports = n(),
      .groups = "drop"
    )
  
  # Step 4: Add population denominators
  county_pop <- read_csv(
    here("data", "external", "az_county_population.csv"),
    show_col_types = FALSE
  )
  
  weekly_county <- weekly_county %>%
    left_join(county_pop, by = "county") %>%
    mutate(
      incidence_rate = calculate_incidence(cases, population)
    )
  
  # Step 5: Data quality checks
  quality_check(weekly_county)
  
  cat("✅ Processed", nrow(weekly_county), "county-week records\n")
  return(weekly_county)
}

#' Perform data quality checks
quality_check <- function(df) {
  
  # Check for missing values
  missing_pct <- df %>%
    summarise(across(everything(), ~mean(is.na(.)))) %>%
    pivot_longer(everything(), names_to = "variable", values_to = "pct_missing") %>%
    filter(pct_missing > 0)
  
  if (nrow(missing_pct) > 0) {
    cat("⚠️  Missing data detected:\n")
    print(missing_pct)
  }
  
  # Check for outliers (cases > 99th percentile)
  outliers <- df %>%
    filter(cases > quantile(cases, 0.99, na.rm = TRUE))
  
  if (nrow(outliers) > 0) {
    cat("⚠️ ", nrow(outliers), "potential outliers detected\n")
  }
  
  # Log quality metrics
  log_entry <- tibble(
    timestamp = Sys.time(),
    n_records = nrow(df),
    n_missing = sum(missing_pct$pct_missing > 0),
    n_outliers = nrow(outliers)
  )
  
  write_csv(
    log_entry, 
    here("outputs", "data_quality_log.csv"),
    append = file.exists(here("outputs", "data_quality_log.csv"))
  )
}

# ============================================================================
# LOAD
# ============================================================================

#' Save processed data
save_processed_data <- function(df) {
  
  # Save as RDS (R format, preserves types)
  saveRDS(df, here("data", "processed", "weekly_county_data.rds"))
  
  # Save as CSV (for sharing)
  write_csv(df, here("data", "processed", "weekly_county_data.csv"))
  
  cat("💾 Saved processed data\n")
}

# ============================================================================
# MAIN EXECUTION
# ============================================================================

if (sys.nframe() == 0) {  # Only run if script is executed directly
  
  cat("🚀 Starting data pipeline...\n")
  
  # Run pipeline
  raw_data <- load_raw_data()
  processed_data <- process_data(raw_data)
  save_processed_data(processed_data)
  
  cat("✅ Pipeline complete!\n")
  cat("📊 Latest week:", max(processed_data$epiweek), "\n")
  cat("🗺️  Counties covered:", n_distinct(processed_data$county), "\n")
}

