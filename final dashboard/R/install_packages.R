# Install Required R Packages for NGO Analytics Dashboard
# Run this script to install all required packages

cat("Installing required R packages for NGO Social Media Analytics...\n")

# List of required packages
packages <- c(
  "shiny",
  "shinydashboard",
  "dplyr",
  "tidyr",
  "lubridate",
  "stringr",
  "ggplot2",
  "plotly",
  "viridis",
  "RColorBrewer",
  "DT",
  "tm",
  "SnowballC",
  "wordcloud",
  "jsonlite",
  "httr",
  "readr",
  "readxl",
  "corrplot",
  "pheatmap"
)

# Function to install packages if not already installed
install_if_missing <- function(pkg) {
  if (!require(pkg, character.only = TRUE)) {
    cat("Installing", pkg, "...\n")
    install.packages(pkg, dependencies = TRUE)
    if (require(pkg, character.only = TRUE)) {
      cat("✓", pkg, "installed successfully\n")
    } else {
      cat("✗ Failed to install", pkg, "\n")
    }
  } else {
    cat("✓", pkg, "already installed\n")
  }
}

# Install all packages
cat("\nChecking and installing packages...\n")
for (pkg in packages) {
  install_if_missing(pkg)
}

cat(paste("\n", paste(rep("=", 50), collapse = ""), "\n", sep = ""))
cat("Package installation complete!\n")
cat("You can now run the R analytics server.\n")
cat(paste(paste(rep("=", 50), collapse = ""), "\n", sep = ""))