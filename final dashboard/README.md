# 🌍 NGO Social Media Analyzer – R Shiny Dashboard

  A beginner-friendly **R Shiny dashboard project** designed to help **Non-Governmental Organizations (NGOs)** analyze their social media performance.  
The dashboard provides insights into **engagement**, **sentiment**, and **platform-wise performance** using interactive visualizations.

> **Academic Mini Project**  
> Domain: Data Analytics | R Programming | Social Media Analysis

---

## 🎯 Project Objective

The main objectives of this project are:
- To analyze social media posts of NGOs  
- To identify **public sentiment** (Positive, Neutral, Negative)  
- To measure **engagement metrics** such as likes, shares, and comments  
- To compare performance across multiple platforms  
- To present insights using a **simple and interactive dashboard**

---

## 🚀 How to Run the Project

### Step 1: Install Software
- Install **R (version 4.0 or above)**
- Install **RStudio** (recommended)

### Step 2: Install Required Packages
Open R or RStudio and run:
```r
source("install_packages.R")
```
### Step 3: Start the Shiny Dashboard
```r
source("start_dashboard_shiny.R")
```
### Step 4: Open in Web Browser
```r
http://localhost:3838
```

---

# ✨ Features
### 📊 Dashboard Overview
- Total number of posts
- Total likes, shares, and comments
- Interactive charts and graphs
- Platform-wise comparison

### 😊 Sentiment Analysis
- Text-based sentiment analysis
- Classification into Positive, Neutral, and Negative
- Word cloud visualization for key terms

### 📈 Engagement Metrics

- Engagement rate calculation
- Identification of best performing posts
- Platform performance comparison
---

# 🛠️ Technologies Used
### Programming & Framework
- R
- Shiny
- Shinydashboard

### Data Analysis & Visualization
- ggplot2
- plotly
- dplyr
- DT
- wordcloud2

### Text Processing
- tm
- stringr
---

# 📁 Project Structure
```r
NGO-Social-Media-Analyser-R-Program/
│
├── app.R                     # Main Shiny application
├── start_dashboard_shiny.R    # Dashboard startup script
├── start_dashboard_shiny.bat  # Windows launcher
├── install_packages.R        # Required package installer
├── backend/
│   └── r/
│       └── analytics.R       # Analytics and logic
└── data/
    └── sample_social_media_data.csv
```
---

# 📚 Learning Outcomes
By completing this project, we learned:
- R Shiny application development
- Data cleaning and manipulation using dplyr
- Interactive data visualization using ggplot2 and plotly
- Basics of text and sentiment analysis
- Building real-world dashboards
---

# 🎓 Academic Relevance
- Suitable for college mini projects and final year projects
- Demonstrates practical use of data analytics
- NGO-based real-world application
- Easy to understand and extend
---

# ❤️ Conclusion
  
  This project demonstrates how R Shiny can be used to build a simple, interactive, and effective social media analytics dashboard for NGOs.
It helps organizations understand their online impact and improve engagement through data-driven insights.

