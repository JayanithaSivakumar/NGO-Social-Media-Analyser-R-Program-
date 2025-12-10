# Fix R Setup Script
# This script ensures all packages are properly installed for R 4.5.2

cat("=== R Setup Diagnostics ===\n")
cat("R Version:", R.version.string, "\n")
cat("Library paths:\n")
print(.libPaths())

# Required packages
required_packages <- c(
  "shiny", "shinydashboard", "shinydashboardPlus", "shinyWidgets",
  "DT", "plotly", "ggplot2", "dplyr", "tidyr", "lubridate",
  "scales", "viridis", "RColorBrewer", "wordcloud2", "jsonlite",
  "httr", "stringr", "fresh", "shinycssloaders", "wordcloud",
  "tm", "SnowballC"
)

cat("\n=== Checking Package Installation ===\n")
installed_packages <- rownames(installed.packages())
missing_packages <- required_packages[!required_packages %in% installed_packages]

if(length(missing_packages) > 0) {
  cat("Missing packages:", paste(missing_packages, collapse = ", "), "\n")
  cat("Installing missing packages...\n")
  install.packages(missing_packages, repos = "https://cloud.r-project.org", dependencies = TRUE)
} else {
  cat("All required packages are installed!\n")
}

cat("\n=== Testing Package Loading ===\n")
failed_packages <- character()

for(pkg in required_packages) {
  tryCatch({
    suppressPackageStartupMessages(library(pkg, character.only = TRUE))
    cat("✓", pkg, "\n")
  }, error = function(e) {
    cat("✗", pkg, "- Error:", e$message, "\n")
    failed_packages <<- c(failed_packages, pkg)
  })
}

if(length(failed_packages) > 0) {
  cat("\nFailed packages:", paste(failed_packages, collapse = ", "), "\n")
  cat("Attempting to reinstall failed packages...\n")
  install.packages(failed_packages, repos = "https://cloud.r-project.org", dependencies = TRUE, force = TRUE)
}

cat("\n=== Final Test ===\n")
# Test core functionality
tryCatch({
  library(shiny, quietly = TRUE)
  library(shinydashboard, quietly = TRUE)
  cat("✓ Core Shiny functionality is working!\n")
  cat("✓ Shiny version:", as.character(packageVersion("shiny")), "\n")
}, error = function(e) {
  cat("✗ Core functionality test failed:", e$message, "\n")
})

cat("\n=== Setup Complete ===\n")