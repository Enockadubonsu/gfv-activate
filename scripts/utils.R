# ============================================================================
# GFV ACTIVATE: Utility Functions
# Purpose: Reusable helper functions
# ============================================================================

#' Calculate incidence rate per 100,000 population
#'
#' @param cases Numeric vector of case counts
#' @param population Population denominator
#' @return Incidence rate per 100,000
calculate_incidence <- function(cases, population) {
  (cases / population) * 100000
}

#' Detect statistical anomalies using moving average + SD
#'
#' @param x Numeric vector (time series)
#' @param window Moving average window size
#' @param threshold Number of standard deviations
#' @return Logical vector indicating anomalies
detect_anomalies_stat <- function(x, window = 4, threshold = 2) {
  baseline <- zoo::rollmean(x, k = window, fill = NA, align = "right")
  sd_baseline <- zoo::rollapply(x, width = window, FUN = sd, fill = NA, align = "right")
  upper_bound <- baseline + threshold * sd_baseline
  
  x > upper_bound
}

#' Clean and standardize GFV data
#'
#' @param df Raw data frame from GFV
#' @return Cleaned data frame
clean_gfv_data <- function(df) {
  df %>%
    janitor::clean_names() %>%  # Standardize column names
    mutate(
      report_date = as.Date(report_date),
      week = lubridate::week(report_date),
      year = lubridate::year(report_date),
      epiweek = paste0(year, "-W", sprintf("%02d", week))
    ) %>%
    filter(!is.na(report_date)) %>%  # Remove missing dates
    arrange(report_date)
}

#' Get Arizona county shapefile
#'
#' @return sf object with Arizona counties
get_az_counties <- function() {
  tigris::counties(state = "AZ", cb = TRUE, year = 2020) %>%
    sf::st_transform(4326)  # WGS84 projection
}

#' Format numbers for reports (e.g., 1234 -> "1,234")
#'
#' @param x Numeric vector
#' @return Character vector with formatted numbers
format_number <- function(x) {
  scales::comma(x, accuracy = 1)
}

#' Calculate percent change
#'
#' @param current Current value
#' @param previous Previous value
#' @return Percent change with sign
percent_change <- function(current, previous) {
  change <- ((current - previous) / previous) * 100
  sign <- ifelse(change > 0, "+", "")
  paste0(sign, round(change, 1), "%")
}

#' Create alert status based on threshold
#'
#' @param value Numeric value to evaluate
#' @param green_threshold Lower threshold
#' @param red_threshold Upper threshold
#' @return "Green", "Yellow", or "Red"
assign_alert <- function(value, green_threshold, red_threshold) {
  case_when(
    value < green_threshold ~ "Green",
    value >= red_threshold ~ "Red",
    TRUE ~ "Yellow"
  )
}

#' Save plot with standardized settings
#'
#' @param plot ggplot object
#' @param filename Output filename
#' @param width Width in inches
#' @param height Height in inches
save_plot <- function(plot, filename, width = 10, height = 6) {
  ggsave(
    filename = here::here("outputs", "figures", filename),
    plot = plot,
    width = width,
    height = height,
    dpi = 300
  )
  cat("✅ Saved:", filename, "\n")
}

cat("✅ Utility functions loaded.\n")# ============================================================================
# GFV ACTIVATE: Utility Functions
# Purpose: Reusable helper functions
# ============================================================================

#' Calculate incidence rate per 100,000 population
#'
#' @param cases Numeric vector of case counts
#' @param population Population denominator
#' @return Incidence rate per 100,000
calculate_incidence <- function(cases, population) {
  (cases / population) * 100000
}

#' Detect statistical anomalies using moving average + SD
#'
#' @param x Numeric vector (time series)
#' @param window Moving average window size
#' @param threshold Number of standard deviations
#' @return Logical vector indicating anomalies
detect_anomalies_stat <- function(x, window = 4, threshold = 2) {
  baseline <- zoo::rollmean(x, k = window, fill = NA, align = "right")
  sd_baseline <- zoo::rollapply(x, width = window, FUN = sd, fill = NA, align = "right")
  upper_bound <- baseline + threshold * sd_baseline
  
  x > upper_bound
}

#' Clean and standardize GFV data
#'
#' @param df Raw data frame from GFV
#' @return Cleaned data frame
clean_gfv_data <- function(df) {
  df %>%
    janitor::clean_names() %>%  # Standardize column names
    mutate(
      report_date = as.Date(report_date),
      week = lubridate::week(report_date),
      year = lubridate::year(report_date),
      epiweek = paste0(year, "-W", sprintf("%02d", week))
    ) %>%
    filter(!is.na(report_date)) %>%  # Remove missing dates
    arrange(report_date)
}

#' Get Arizona county shapefile
#'
#' @return sf object with Arizona counties
get_az_counties <- function() {
  tigris::counties(state = "AZ", cb = TRUE, year = 2020) %>%
    sf::st_transform(4326)  # WGS84 projection
}

#' Format numbers for reports (e.g., 1234 -> "1,234")
#'
#' @param x Numeric vector
#' @return Character vector with formatted numbers
format_number <- function(x) {
  scales::comma(x, accuracy = 1)
}

#' Calculate percent change
#'
#' @param current Current value
#' @param previous Previous value
#' @return Percent change with sign
percent_change <- function(current, previous) {
  change <- ((current - previous) / previous) * 100
  sign <- ifelse(change > 0, "+", "")
  paste0(sign, round(change, 1), "%")
}

#' Create alert status based on threshold
#'
#' @param value Numeric value to evaluate
#' @param green_threshold Lower threshold
#' @param red_threshold Upper threshold
#' @return "Green", "Yellow", or "Red"
assign_alert <- function(value, green_threshold, red_threshold) {
  case_when(
    value < green_threshold ~ "Green",
    value >= red_threshold ~ "Red",
    TRUE ~ "Yellow"
  )
}

#' Save plot with standardized settings
#'
#' @param plot ggplot object
#' @param filename Output filename
#' @param width Width in inches
#' @param height Height in inches
save_plot <- function(plot, filename, width = 10, height = 6) {
  ggsave(
    filename = here::here("outputs", "figures", filename),
    plot = plot,
    width = width,
    height = height,
    dpi = 300
  )
  cat("✅ Saved:", filename, "\n")
}

cat("✅ Utility functions loaded.\n")
