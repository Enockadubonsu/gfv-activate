# ============================================================================
# GFV ACTIVATE: Descriptive Intelligence (Tier 1)
# Purpose: Generate weekly descriptive statistics and anomaly detection
# ============================================================================

library(tidyverse)
library(here)
library(sf)
library(leaflet)
source(here("scripts", "utils.R"))

# Load processed data
data <- readRDS(here("data", "processed", "weekly_county_data.rds"))

# ============================================================================
# TEMPORAL TRENDS
# ============================================================================

#' Calculate weekly state-level summary
weekly_summary <- data %>%
  group_by(epiweek) %>%
  summarise(
    total_cases = sum(cases),
    total_reports = sum(reports),
    mean_incidence = mean(incidence_rate, na.rm = TRUE),
    .groups = "drop"
  ) %>%
  arrange(epiweek) %>%
  mutate(
    # Detect anomalies
    anomaly = detect_anomalies_stat(total_cases, window = 4, threshold = 2),
    # Calculate change from previous week
    change_pct = (total_cases - lag(total_cases)) / lag(total_cases) * 100
  )

# Get current week
current_week <- max(weekly_summary$epiweek)
current_data <- weekly_summary %>% filter(epiweek == current_week)

cat("📅 Current week:", current_week, "\n")
cat("📈 Cases this week:", current_data$total_cases, "\n")
cat("📊 Change from last week:", round(current_data$change_pct, 1), "%\n")

# ============================================================================
# GEOGRAPHIC ANALYSIS
# ============================================================================

#' County-level current week summary
county_current <- data %>%
  filter(epiweek == current_week) %>%
  group_by(county) %>%
  summarise(
    cases = sum(cases),
    incidence_rate = mean(incidence_rate, na.rm = TRUE),
    .groups = "drop"
  ) %>%
  arrange(desc(incidence_rate))

# Create choropleth map
az_counties <- get_az_counties()

map_data <- az_counties %>%
  left_join(county_current, by = c("NAME" = "county"))

# Define color palette
pal <- colorNumeric(
  palette = "YlOrRd",
  domain = map_data$incidence_rate,
  na.color = "#808080"
)

# Create interactive map
county_map <- leaflet(map_data) %>%
  addTiles() %>%
  addPolygons(
    fillColor = ~pal(incidence_rate),
    fillOpacity = 0.7,
    color = "white",
    weight = 1,
    label = ~paste0(NAME, ": ", round(incidence_rate, 1), " per 100k"),
    highlightOptions = highlightOptions(
      weight = 3,
      color = "#666",
      fillOpacity = 0.9
    )
  ) %>%
  addLegend(
    pal = pal,
    values = ~incidence_rate,
    title = "Incidence Rate<br>(per 100,000)",
    position = "bottomright"
  )

# Save map
htmlwidgets::saveWidget(
  county_map,
  file = here("outputs", "figures", paste0("county_map_", current_week, ".html"))
)

# ============================================================================
# DEMOGRAPHIC BREAKDOWN
# ============================================================================

#' Age group distribution
age_distribution <- data %>%
  filter(epiweek == current_week) %>%
  group_by(age_group) %>%
  summarise(
    cases = sum(cases),
    .groups = "drop"
  ) %>%
  mutate(
    percentage = cases / sum(cases) * 100
  ) %>%
  arrange(desc(cases))

# Create age pyramid plot
age_plot <- ggplot(age_distribution, aes(x = reorder(age_group, cases), y = cases)) +
  geom_col(fill = "#2C3E50") +
  geom_text(aes(label = format_number(cases)), hjust = -0.2, size = 3.5) +
  coord_flip() +
  labs(
    title = paste("ILI Cases by Age Group -", current_week),
    x = NULL,
    y = "Number of Cases"
  ) +
  theme_minimal() +
  theme(
    plot.title = element_text(face = "bold", size = 14),
    axis.text = element_text(size = 11)
  )

save_plot(age_plot, paste0("age_distribution_", current_week, ".png"))

# ============================================================================
# ANOMALY DETECTION
# ============================================================================

#' Counties with anomalies this week
anomaly_counties <- data %>%
  arrange(county, epiweek) %>%
  group_by(county) %>%
  mutate(
    anomaly = detect_anomalies_stat(cases, window = 4, threshold = 2)
  ) %>%
  filter(epiweek == current_week, anomaly == TRUE) %>%
  select(county, cases, incidence_rate)

if (nrow(anomaly_counties) > 0) {
  cat("🚨 ANOMALIES DETECTED in", nrow(anomaly_counties), "counties:\n")
  print(anomaly_counties)
} else {
  cat("✅ No statistical anomalies detected this week\n")
}

# ============================================================================
# TIME SERIES VISUALIZATION
# ============================================================================

#' Plot statewide trend
trend_plot <- ggplot(weekly_summary, aes(x = epiweek, y = total_cases, group = 1)) +
  geom_line(color = "#2C3E50", size = 1) +
  geom_point(
    data = weekly_summary %>% filter(anomaly),
    aes(x = epiweek, y = total_cases),
    color = "red",
    size = 3,
    shape = 17
  ) +
  geom_hline(
    yintercept = mean(weekly_summary$total_cases),
    linetype = "dashed",
    color = "gray50"
  ) +
  labs(
    title = "Arizona ILI Cases - Weekly Trend",
    subtitle = "Red triangles indicate statistical anomalies (>2 SD above baseline)",
    x = "Epi Week",
    y = "Total Cases"
  ) +
  theme_minimal() +
  theme(
    plot.title = element_text(face = "bold", size = 14),
    axis.text.x = element_text(angle = 45, hjust = 1)
  )

save_plot(trend_plot, paste0("weekly_trend_", current_week, ".png"), width = 12, height = 6)

# ============================================================================
# EXPORT SUMMARY DATA
# ============================================================================

#' Create summary table for bulletin
summary_table <- tibble(
  Metric = c(
    "Current Week",
    "Total Cases",
    "Change from Last Week",
    "Statewide Incidence Rate",
    "Counties with Anomalies",
    "Highest Incidence County"
  ),
  Value = c(
    current_week,
    format_number(current_data$total_cases),
    percent_change(current_data$total_cases, lag(weekly_summary$total_cases)[nrow(weekly_summary)]),
    paste(round(current_data$mean_incidence, 1), "per 100k"),
    nrow(anomaly_counties),
    county_current$county[1]
  )
)

write_csv(summary_table, here("outputs", "tables", paste0("summary_", current_week, ".csv")))

cat("✅ Tier 1 analysis complete!\n")
cat("📁 Outputs saved to outputs/ directory\n")

