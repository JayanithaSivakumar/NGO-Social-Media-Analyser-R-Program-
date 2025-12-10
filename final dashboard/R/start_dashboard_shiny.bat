@echo off
title NGO Social Media Analytics - R Shiny Dashboard

echo ==============================================
echo NGO Social Media Analytics Dashboard
echo R Shiny Version
echo ==============================================
echo.

:: Check if R is installed
where Rscript >nul 2>nul
if %errorlevel% neq 0 (
    echo ERROR: R is not installed or not in PATH
    echo Please install R from https://cran.r-project.org/
    echo.
    pause
    exit /b 1
)

:: Change to script directory
cd /d "%~dp0"

echo Starting R Shiny application...
echo.
echo The dashboard will open in your default web browser
echo URL: http://localhost:3838
echo.
echo Press Ctrl+C to stop the application
echo.

:: Run the R Shiny app
Rscript start_dashboard_shiny.R

echo.
echo Application stopped.
pause