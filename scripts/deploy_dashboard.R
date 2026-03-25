# ============================================================================
# Deploy GFV Dashboard to shinyapps.io
# Run this script to deploy/update the dashboard
# ============================================================================
install.packages("rsconnect")
library(rsconnect)
library(here)

# Load configuration
#cfg <- config::get(file = here("config.yml"))

# NOTE: Only need to run setAccountInfo() once per computer
# After first time, can comment this out
 rsconnect::setAccountInfo(
  name = "mpai9p-adu0bonsu-enock",
   token = "62B5A103117C1EBD18B1A164C200B87E",
   secret = "vylSqQ0bzD5QfFuZbmcV0psARlmoeiqaDxV8X+KY"
)

# Deploy dashboard
rsconnect::deployApp(
  appDir = here("dashboard"),
  appName = "gfv-activate",
  forceUpdate = TRUE  # Force update if already deployed
)

file.exists(here("data", "processed", "weekly_county_data.rds"))
rsconnect::showLogs(appName = "gfv-activate")
file.exists(here("dashboard", "config.yml"))
# Should return TRUE

cat("✅ Dashboard deployed!\n")
cat("🔗 URL: https://yourname.shinyapps.io/gfv-activate/\n")