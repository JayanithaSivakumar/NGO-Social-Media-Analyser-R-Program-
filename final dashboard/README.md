🌍 NGO Social Media Analyzer – R Shiny Dashboard

A simple R Shiny dashboard project that helps NGOs analyze social media data.
This project shows engagement, sentiment, and platform performance using interactive charts.

Course Project / Mini Project – Data Analytics / R Programming

🎯 Objective of the Project

The main goal of this project is to:

Analyze NGO social media posts

Understand public sentiment (positive, neutral, negative)

Compare performance across Facebook, Twitter, Instagram, LinkedIn

Present results in a simple visual dashboard

🚀 How to Run the Project
Step 1: Open R or RStudio

Make sure R (4.0+) is installed.

Step 2: Install Required Packages
source("install_packages.R")

Step 3: Start the Dashboard
source("start_dashboard_shiny.R")

Step 4: Open Browser
http://localhost:3838

✨ Features
📊 Dashboard Overview

Total posts, likes, shares, comments

Interactive graphs

Platform comparison

😊 Sentiment Analysis

Text sentiment detection

Positive / Negative / Neutral classification

Word cloud visualization

📈 Engagement Metrics

Engagement rate calculation

Best performing posts

Platform-wise charts

📂 Data Upload

Upload CSV files

Real-time data processing

Instant dashboard update

🛠️ Tools & Technologies Used
Programming & Framework

R

Shiny

Shinydashboard

Visualization & Analysis

ggplot2

plotly

dplyr

DT

wordcloud2

Text Processing

tm

stringr

📁 Project Structure
NGO-Social-Media-Analyser-R-Program/
│
├── app.R                     # Main Shiny application
├── start_dashboard_shiny.R    # Run dashboard
├── start_dashboard_shiny.bat  # Windows launcher
├── install_packages.R        # Package installer
├── backend/r/analytics.R     # Analysis logic
└── data/sample_social_media_data.csv

📊 Sample Data Format
platform,content,likes,shares,comments,sentiment
Facebook,Great community support!,245,89,34,positive
Twitter,Thank you donors!,178,156,23,positive

📚 Learning Outcomes

Through this project, we learned:

Basics of R Shiny application development

Data analysis using dplyr

Data visualization using ggplot2 & plotly

Text and sentiment analysis

Dashboard design for real-world problems

🎓 Academic Use

Suitable for college mini project / final project

Demonstrates data analytics + visualization

NGO-based real-world application

📄 License

This project is released under the MIT License.

❤️ Conclusion

This project shows how R Shiny can be used to build a simple, interactive analytics dashboard for NGOs to understand their social media impact.

Data + Visualization = Better Decisions
