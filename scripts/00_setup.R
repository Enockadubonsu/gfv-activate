# ============================================================================
# GFV ACTIVATE: Setup Script
# Purpose: Install packages, configure environment
# Author: Adu
# Date: 2025-01-16
# ============================================================================

# Install renv for reproducibility (run once)
if (!requireNamespace("renv", quietly = TRUE)) {
  install.packages("renv")
}

# Initialize renv (creates renv.lock)
renv::init()

# Required packages
packages <- c(
  # Data manipulation
  "tidyverse",      # dplyr, ggplot2, tidyr, etc.
  "lubridate",      # Date handling
  "data.table",     # Fast data operations
  
  # Spatial analysis
  "sf",             # Simple features
  "tigris",         # US Census shapefiles
  "leaflet",        # Interactive maps
  "mapview",        # Quick spatial visualization
  
  # Time series & forecasting
  "forecast",       # ARIMA, ETS
  "tsibble",        # Time series tibbles
  "fable",          # Forecasting framework
  "zoo",            # Rolling statistics
  
  # Epidemiology
  "surveillance",   # Outbreak detection
  "EpiEstim",       # R estimation
  "incidence",      # Incidence objects
  
  # Statistical analysis
  "sensitivity",    # Sensitivity analysis
  "boot",           # Bootstrapping
  
  # Modeling
  "deSolve",        # ODE solver for SEIR
  "mgcv",           # GAMs
  
  # Reporting
  "rmarkdown",      # Dynamic reports
  "knitr",          # Tables
  "kableExtra",     # Enhanced tables
  "gt",             # Grammar of tables
  "officer",        # Word/PPT export
  
  # Dashboard
  "shiny",          # Interactive apps
  "shinydashboard", # Dashboard layout
  "shinyWidgets",   # Enhanced widgets
  "plotly",         # Interactive plots
  "DT",             # Interactive tables
  
  # Utilities
  "config",         # Config file management
  "here",           # Path management
  "janitor",        # Data cleaning
  "glue",           # String interpolation
  "scales",         # Number formatting
  
  # Python integration (optional)
  "reticulate"      # R-Python bridge
)

# Install core packages
install.packages("tidyverse")
install.packages("shiny")
install.packages("shinydashboard")
install.packages("surveillance")
install.packages("forecast")
install.packages("sf")
install.packages("leaflet")
install.packages("rmarkdown")
install.packages("sensitivity")
install.packages("deSolve")
install.packages("reticulate")  # For Python integration

library(reticulate)

# Create dedicated Python environment for GFV project
virtualenv_create("gfv-env")
use_virtualenv("gfv-env")

# Install Python packages
py_install("pandas")
py_install("scikit-learn")
py_install("tensorflow")
py_install("openai")

# Snapshot package versions
renv::snapshot()

# Load core packages
library(tidyverse)
library(here)
library(config)

# Create directory structure if it doesn't exist
dirs <- c(
  "data/raw", "data/processed", "data/simulated", "data/external",
  "scripts", "outputs/bulletins", "outputs/figures", "outputs/tables",
  "dashboard/modules", "reports", "docs", "tests", "python"
)

for (dir in dirs) {
  if (!dir.exists(here(dir))) {
    dir.create(here(dir), recursive = TRUE)
    # Create .gitkeep to preserve empty directories
    file.create(here(dir, ".gitkeep"))
  }
}

cat("✅ Setup complete! All packages installed and directories created.\n")
