# NGO Social Media Analytics Dashboard - PowerShell Launcher
# Run this script to start the R Shiny dashboard

Write-Host "=============================================="
Write-Host "NGO Social Media Analytics Dashboard"
Write-Host "R Shiny Version"  
Write-Host "=============================================="
Write-Host ""

# Add R to PATH temporarily
$env:PATH += ";C:\Program Files\R\R-4.5.2\bin"

# Check if R is installed
if (!(Get-Command Rscript -ErrorAction SilentlyContinue)) {
    Write-Host "ERROR: R is not installed or not in PATH" -ForegroundColor Red
    Write-Host "Please install R from https://cran.r-project.org/"
    Read-Host "Press Enter to exit"
    exit 1
}

Write-Host "Starting R Shiny application..."
Write-Host ""
Write-Host "The dashboard will open in your default web browser"
Write-Host "URL: http://localhost:3838"
Write-Host ""
Write-Host "Press Ctrl+C to stop the application"
Write-Host ""

# Run the R Shiny app from R folder
& Rscript R/start_dashboard_shiny.R

Write-Host ""
Write-Host "Application stopped."
Read-Host "Press Enter to exit"