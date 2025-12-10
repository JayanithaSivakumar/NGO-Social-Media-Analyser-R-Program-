# NGO Social Media Analytics Dashboard - R Shiny Application
# Complete frontend replacement with same functionality as HTML/CSS/JS version

# Load required libraries
library(shiny)
library(shinydashboard)
library(shinydashboardPlus)
library(shinyWidgets)
library(DT)
library(plotly)
library(ggplot2)
library(dplyr)
library(tidyr)
library(lubridate)
library(wordcloud2)
library(RColorBrewer)
library(jsonlite)
library(stringr)
library(tm)
library(SnowballC)
library(viridis)
library(scales)
library(shinycssloaders)
library(fresh)

# Source analytics functions
source("R/analytics.R", local = TRUE)

# Load sample data
sample_data <- read.csv("data/sample_social_media_data.csv", stringsAsFactors = FALSE)
sample_data$timestamp <- as.POSIXct(sample_data$timestamp)
sample_data$date <- as.Date(sample_data$timestamp)
sample_data$hour <- hour(sample_data$timestamp)
sample_data$day_of_week <- wday(sample_data$timestamp, label = TRUE)
sample_data$total_engagement <- sample_data$likes + sample_data$shares + sample_data$comments
sample_data$engagement_rate <- (sample_data$total_engagement / sample_data$followers) * 100

# Create custom elegant theme with soft tones
my_theme <- create_theme(
  adminlte_color(
    light_blue = "#a8b3d9",
    blue = "#8b9dc3",
    navy = "#485569",
    green = "#7dd3c7",
    yellow = "#f4d03f",
    red = "#f1948a",
    aqua = "#85c1e9",
    orange = "#f8c471",
    purple = "#bb8fce"
  ),
  adminlte_sidebar(
    dark_bg = "#2c3e50",
    dark_hover_bg = "#34495e",
    dark_color = "#ecf0f1",
    dark_submenu_bg = "#283747",
    dark_submenu_color = "#bdc3c7",
    dark_submenu_hover_color = "#ecf0f1"
  ),
  adminlte_global(
    content_bg = "#f8f9fa",
    box_bg = "#ffffff",
    info_box_bg = "#ffffff"
  )
)

# Define UI
ui <- dashboardPage(
  
  # Header
  dashboardHeader(
    title = tagList(
      icon("heart"),
      "NGO Social Media Analytics"
    ),
    tags$li(
      class = "dropdown",
      actionButton(
        "refresh_data",
        "Refresh Data",
        icon = icon("sync-alt"),
        class = "btn-primary",
        style = "margin: 8px;"
      )
    ),
    tags$li(
      class = "dropdown",
      downloadButton(
        "export_report",
        "Export Report",
        icon = icon("download"),
        class = "btn-secondary",
        style = "margin: 8px;"
      )
    )
  ),
  
  # Sidebar
  dashboardSidebar(
    sidebarMenu(
      id = "tabs",
      menuItem("Overview", tabName = "overview", icon = icon("tachometer-alt")),
      menuItem("Sentiment Analysis", tabName = "sentiment", icon = icon("smile")),
      menuItem("Engagement Metrics", tabName = "engagement", icon = icon("users")),
      menuItem("Trends & Insights", tabName = "trends", icon = icon("chart-line")),
      menuItem("Data Upload", tabName = "upload", icon = icon("upload"))
    )
  ),
  
  # Body
  dashboardBody(
    use_theme(my_theme),
    
    # Add custom elegant CSS with soft tones and perfect card alignment
    tags$head(
      tags$style(HTML("
        /* Global styling for elegant appearance */
        body {
          font-family: 'Segoe UI', Tahoma, Geneva, Verdana, sans-serif;
          background: linear-gradient(135deg, #f5f7fa 0%, #c3cfe2 100%);
        }
        
        .content-wrapper, .right-side {
          background: linear-gradient(135deg, #f8f9fa 0%, #e9ecef 50%, #f1f3f4 100%);
          min-height: 100vh;
          padding: 20px;
        }
        
        /* Enhanced header styling with elegant design */
        .main-header {
          background: linear-gradient(135deg, #6c7293 0%, #485569 50%, #3c4651 100%) !important;
          border-bottom: 3px solid #a8b3d9;
          box-shadow: 0 4px 20px rgba(0,0,0,0.15);
          height: 60px;
          position: fixed;
          width: 100%;
          z-index: 1030;
          backdrop-filter: blur(10px);
        }
        
        .main-header .navbar {
          background: transparent !important;
          padding: 0;
          min-height: 60px;
        }
        
        .main-header .navbar-brand {
          color: #ffffff !important;
          font-size: 20px;
          font-weight: 600;
          text-shadow: 0 2px 4px rgba(0,0,0,0.3);
          padding: 15px 20px;
          display: flex;
          align-items: center;
          gap: 10px;
          transition: all 0.3s ease;
        }
        
        .main-header .navbar-brand:hover {
          color: #a8b3d9 !important;
          transform: scale(1.02);
        }
        
        .main-header .navbar-brand i {
          font-size: 24px;
          color: #f1948a;
          animation: heartbeat 2s ease-in-out infinite;
        }
        
        @keyframes heartbeat {
          0%, 100% { transform: scale(1); }
          50% { transform: scale(1.1); }
        }
        
        .navbar-custom-menu {
          margin: 0;
          float: right;
        }
        
        .navbar-custom-menu > .navbar-nav > li {
          display: inline-block;
          margin: 0 5px;
        }
        
        .navbar-custom-menu > .navbar-nav > li > .btn {
          margin: 12px 5px;
          padding: 8px 16px;
          border-radius: 20px;
          font-weight: 500;
          font-size: 13px;
          transition: all 0.3s ease;
          border: 2px solid transparent;
          background: rgba(255,255,255,0.1);
          color: #ffffff;
          backdrop-filter: blur(5px);
        }
        
        .navbar-custom-menu > .navbar-nav > li > .btn:hover {
          background: rgba(255,255,255,0.2);
          transform: translateY(-2px);
          box-shadow: 0 5px 15px rgba(255,255,255,0.2);
          border-color: rgba(255,255,255,0.3);
        }
        
        .navbar-custom-menu > .navbar-nav > li > .btn-primary {
          background: linear-gradient(45deg, #a8b3d9 0%, #8b9dc3 100%);
          border-color: #a8b3d9;
        }
        
        .navbar-custom-menu > .navbar-nav > li > .btn-primary:hover {
          background: linear-gradient(45deg, #8b9dc3 0%, #7a8bb7 100%);
          border-color: #8b9dc3;
          box-shadow: 0 5px 15px rgba(168, 179, 217, 0.4);
        }
        
        .navbar-custom-menu > .navbar-nav > li > .btn-secondary {
          background: linear-gradient(45deg, #7dd3c7 0%, #6bc4b8 100%);
          border-color: #7dd3c7;
        }
        
        .navbar-custom-menu > .navbar-nav > li > .btn-secondary:hover {
          background: linear-gradient(45deg, #6bc4b8 0%, #5ab5a9 100%);
          border-color: #6bc4b8;
          box-shadow: 0 5px 15px rgba(125, 211, 199, 0.4);
        }
        
        .navbar-custom-menu > .navbar-nav > li > .btn i {
          margin-right: 6px;
          font-size: 14px;
        }
        
        .navbar-custom-menu > .navbar-nav > .dropdown-menu {
          background: linear-gradient(135deg, #ffffff 0%, #f8f9fa 100%);
          box-shadow: 0 8px 30px rgba(0,0,0,0.15);
          border-radius: 15px;
          border: none;
          margin-top: 10px;
          padding: 10px 0;
          min-width: 200px;
        }
        
        .navbar-custom-menu > .navbar-nav > .dropdown-menu:before {
          content: '';
          position: absolute;
          top: -8px;
          left: 50%;
          transform: translateX(-50%);
          width: 0;
          height: 0;
          border-left: 8px solid transparent;
          border-right: 8px solid transparent;
          border-bottom: 8px solid #ffffff;
        }
        
        /* Header responsive design */
        @media (max-width: 767px) {
          .main-header .navbar-brand {
            font-size: 18px;
            padding: 15px 15px;
          }
          
          .navbar-custom-menu > .navbar-nav > li > .btn {
            margin: 10px 2px;
            padding: 6px 12px;
            font-size: 12px;
          }
          
          .navbar-custom-menu > .navbar-nav > li > .btn i {
            margin-right: 4px;
          }
        }
        
        /* Header glass effect */
        .main-header::before {
          content: '';
          position: absolute;
          top: 0;
          left: 0;
          right: 0;
          bottom: 0;
          background: linear-gradient(135deg, rgba(255,255,255,0.1) 0%, rgba(255,255,255,0.05) 100%);
          pointer-events: none;
        }
        
        /* Header title enhancement */
        .main-header .navbar-brand span {
          background: linear-gradient(45deg, #ffffff, #a8b3d9);
          -webkit-background-clip: text;
          background-clip: text;
          -webkit-text-fill-color: transparent;
          font-weight: 700;
        }
        
        /* Perfect card alignment and consistent spacing */
        .row {
          margin: 0 -10px;
          display: flex;
          flex-wrap: wrap;
          align-items: stretch;
        }
        
        .col-sm-3, .col-sm-4, .col-sm-6, .col-sm-12,
        .col-md-3, .col-md-4, .col-md-6, .col-md-12 {
          padding: 0 10px;
          margin-bottom: 20px;
          display: flex;
          flex-direction: column;
        }
        
        /* Elegant boxes with soft shadows and perfect alignment */
        .box {
          background: #ffffff;
          border-radius: 15px;
          box-shadow: 0 4px 20px rgba(0,0,0,0.08), 0 1px 3px rgba(0,0,0,0.1);
          border: none;
          margin-bottom: 0;
          transition: transform 0.2s ease, box-shadow 0.2s ease;
          height: 100%;
          display: flex;
          flex-direction: column;
        }
        
        .box:hover {
          transform: translateY(-2px);
          box-shadow: 0 8px 25px rgba(0,0,0,0.12), 0 4px 8px rgba(0,0,0,0.1);
        }
        
        .box-header {
          background: linear-gradient(90deg, #a8b3d9 0%, #8b9dc3 100%);
          color: #ffffff;
          border-radius: 15px 15px 0 0;
          padding: 15px 20px;
          border-bottom: none;
          font-weight: 500;
          text-shadow: 0 1px 2px rgba(0,0,0,0.1);
        }
        
        .box-header .box-title {
          font-size: 16px;
          font-weight: 500;
          letter-spacing: 0.5px;
        }
        
        .box-body {
          flex: 1;
          padding: 20px;
          display: flex;
          flex-direction: column;
          justify-content: center;
        }
        
        /* Elegant value boxes with consistent heights */
        .small-box {
          background: #ffffff;
          border-radius: 15px;
          box-shadow: 0 4px 15px rgba(0,0,0,0.08);
          border: none;
          margin-bottom: 0;
          overflow: hidden;
          transition: transform 0.2s ease, box-shadow 0.2s ease;
          height: 120px;
          display: flex;
          align-items: stretch;
        }
        
        .small-box:hover {
          transform: translateY(-3px);
          box-shadow: 0 8px 25px rgba(0,0,0,0.15);
        }
        
        .small-box .inner {
          padding: 20px;
          color: #2c3e50;
          flex: 1;
          display: flex;
          flex-direction: column;
          justify-content: center;
        }
        
        .small-box .inner h3 {
          font-size: 24px;
          font-weight: 600;
          margin: 0 0 5px 0;
          line-height: 1.2;
        }
        
        .small-box .inner p {
          font-size: 13px;
          font-weight: 400;
          opacity: 0.8;
          margin: 0;
          line-height: 1.3;
        }
        
        .small-box .icon {
          background: linear-gradient(135deg, #a8b3d9 0%, #7dd3c7 100%) !important;
          color: #ffffff !important;
          border-radius: 0 0 0 15px;
          width: 80px;
          display: flex;
          align-items: center;
          justify-content: center;
        }
        
        .small-box .icon i {
          font-size: 30px;
        }
        
        /* Equal height boxes for all content */
        .content-wrapper .row {
          align-items: stretch;
        }
        
        .content-wrapper .box,
        .content-wrapper .small-box {
          min-height: 200px;
        }
        
        .value-box {
          height: 120px !important;
        }
        
        /* Consistent spacing for all sections */
        .tab-content > .tab-pane {
          padding: 20px 0;
        }
        
        .tab-content .row {
          margin-bottom: 20px;
        }
        
        .tab-content .row:last-child {
          margin-bottom: 0;
        }
        
        /* Soft color scheme for sentiments */
        .sentiment-positive { 
          color: #7dd3c7; 
          font-weight: 600;
          text-shadow: 0 1px 2px rgba(0,0,0,0.1);
        }
        .sentiment-neutral { 
          color: #f4d03f; 
          font-weight: 600;
          text-shadow: 0 1px 2px rgba(0,0,0,0.1);
        }
        .sentiment-negative { 
          color: #f1948a; 
          font-weight: 600;
          text-shadow: 0 1px 2px rgba(0,0,0,0.1);
        }
        
        .metric-change.positive { color: #7dd3c7; }
        .metric-change.negative { color: #f1948a; }
        
        /* Elegant upload area with perfect alignment */
        .upload-area {
          border: 2px dashed #a8b3d9;
          border-radius: 15px;
          padding: 40px 20px;
          text-align: center;
          background: linear-gradient(135deg, #ffffff 0%, #f8f9fa 100%);
          cursor: pointer;
          transition: all 0.3s ease;
          margin: 0;
          height: auto;
          min-height: 150px;
          display: flex;
          align-items: center;
          justify-content: center;
          flex-direction: column;
        }
        
        .upload-area:hover {
          border-color: #8b9dc3;
          background: linear-gradient(135deg, #f8f9fa 0%, #e9ecef 100%);
          transform: scale(1.02);
        }
        
        /* Elegant hashtags */
        .hashtag {
          background: linear-gradient(45deg, #a8b3d9 0%, #8b9dc3 100%);
          color: white;
          padding: 8px 16px;
          border-radius: 20px;
          margin: 4px;
          display: inline-block;
          font-size: 13px;
          font-weight: 500;
          box-shadow: 0 2px 8px rgba(168, 179, 217, 0.3);
          transition: transform 0.2s ease;
        }
        
        .hashtag:hover {
          transform: translateY(-1px);
          box-shadow: 0 4px 12px rgba(168, 179, 217, 0.4);
        }
        
        /* Insight cards with consistent alignment */
        .insight-card {
          background: linear-gradient(135deg, #ffffff 0%, #f8f9fa 100%);
          padding: 20px;
          border-radius: 15px;
          margin: 10px 0;
          box-shadow: 0 3px 15px rgba(0,0,0,0.08);
          border-left: 5px solid #a8b3d9;
          transition: transform 0.2s ease, box-shadow 0.2s ease;
          min-height: 80px;
          display: flex;
          align-items: center;
        }
        
        .insight-card:hover {
          transform: translateX(5px);
          box-shadow: 0 5px 20px rgba(0,0,0,0.12);
        }
        
        .insight-card p {
          margin: 0;
          line-height: 1.5;
        }
        
        /* Platform-specific colors with soft tones */
        .platform-facebook { 
          border-left-color: #85c1e9 !important; 
          background: linear-gradient(135deg, #ffffff 0%, rgba(133, 193, 233, 0.1) 100%);
        }
        .platform-twitter { 
          border-left-color: #7dd3c7 !important; 
          background: linear-gradient(135deg, #ffffff 0%, rgba(125, 211, 199, 0.1) 100%);
        }
        .platform-instagram { 
          border-left-color: #f1948a !important; 
          background: linear-gradient(135deg, #ffffff 0%, rgba(241, 148, 138, 0.1) 100%);
        }
        .platform-linkedin { 
          border-left-color: #bb8fce !important; 
          background: linear-gradient(135deg, #ffffff 0%, rgba(187, 143, 206, 0.1) 100%);
        }
        
        /* Sidebar elegant styling and proper alignment */
        .main-sidebar {
          box-shadow: 3px 0 15px rgba(0,0,0,0.1);
          position: fixed;
          height: 100vh;
          overflow-y: auto;
          z-index: 1001;
        }
        
        .sidebar {
          height: calc(100vh - 50px);
          overflow-y: auto;
          padding-top: 0;
        }
        
        .sidebar-menu {
          list-style: none;
          margin: 0;
          padding: 20px 0;
        }
        
        .sidebar-menu > li {
          margin: 8px 0;
          position: relative;
        }
        
        .sidebar-menu > li > a {
          border-radius: 0 25px 25px 0;
          margin: 0 0 0 15px;
          padding: 12px 20px;
          transition: all 0.3s ease;
          display: block;
          color: #bdc3c7;
          text-decoration: none;
          font-weight: 500;
          position: relative;
          overflow: hidden;
        }
        
        .sidebar-menu > li > a:before {
          content: '';
          position: absolute;
          top: 0;
          left: -100%;
          width: 100%;
          height: 100%;
          background: linear-gradient(90deg, transparent, rgba(255,255,255,0.1), transparent);
          transition: left 0.5s;
        }
        
        .sidebar-menu > li > a:hover:before {
          left: 100%;
        }
        
        .sidebar-menu > li.active > a, 
        .sidebar-menu > li:hover > a {
          background: linear-gradient(90deg, #a8b3d9 0%, #8b9dc3 100%);
          color: #ffffff;
          box-shadow: 0 3px 10px rgba(168, 179, 217, 0.3);
          transform: translateX(5px);
        }
        
        .sidebar-menu > li > a i {
          margin-right: 10px;
          font-size: 16px;
          width: 20px;
          text-align: center;
          vertical-align: middle;
        }
        
        .sidebar-menu > li > a .pull-right {
          float: right;
          margin-top: 2px;
        }
        
        /* Sidebar header alignment */
        .main-sidebar .sidebar-menu > li:first-child {
          margin-top: 10px;
        }
        
        /* Smooth scrollbar for sidebar */
        .main-sidebar::-webkit-scrollbar {
          width: 6px;
        }
        
        .main-sidebar::-webkit-scrollbar-track {
          background: #34495e;
        }
        
        .main-sidebar::-webkit-scrollbar-thumb {
          background: #a8b3d9;
          border-radius: 3px;
        }
        
        .main-sidebar::-webkit-scrollbar-thumb:hover {
          background: #8b9dc3;
        }
        
        /* Perfect alignment with content */
        .content-wrapper {
          margin-left: 230px;
          min-height: calc(100vh - 50px);
          position: relative;
        }
        
        @media (max-width: 767px) {
          .content-wrapper {
            margin-left: 0;
          }
          
          .main-sidebar {
            transform: translate(-230px, 0);
          }
          
          .sidebar-open .main-sidebar {
            transform: translate(0, 0);
          }
        }
        
        /* Form controls with soft styling */
        .form-control {
          border-radius: 10px;
          border: 1px solid #dee2e6;
          padding: 12px 15px;
          transition: all 0.3s ease;
          box-shadow: 0 2px 5px rgba(0,0,0,0.05);
        }
        
        .form-control:focus {
          border-color: #a8b3d9;
          box-shadow: 0 0 0 3px rgba(168, 179, 217, 0.1);
        }
        
        /* Buttons with soft gradients */
        .btn {
          border-radius: 10px;
          padding: 10px 20px;
          font-weight: 500;
          transition: all 0.3s ease;
        }
        
        .btn-primary {
          background: linear-gradient(45deg, #a8b3d9 0%, #8b9dc3 100%);
          border: none;
          box-shadow: 0 3px 10px rgba(168, 179, 217, 0.3);
        }
        
        .btn-primary:hover {
          background: linear-gradient(45deg, #8b9dc3 0%, #7a8bb7 100%);
          transform: translateY(-2px);
          box-shadow: 0 5px 15px rgba(168, 179, 217, 0.4);
        }
        
        /* Data table styling with perfect alignment */
        .dataTables_wrapper {
          background: #ffffff;
          border-radius: 15px;
          padding: 20px;
          box-shadow: 0 3px 15px rgba(0,0,0,0.08);
          margin: 0;
        }
        
        .dataTable {
          width: 100% !important;
        }
        
        .dataTable thead th {
          background: linear-gradient(90deg, #a8b3d9 0%, #8b9dc3 100%);
          color: #ffffff;
          border: none;
          padding: 15px 10px;
          font-weight: 500;
          text-align: center;
        }
        
        .dataTable tbody td {
          text-align: center;
          padding: 12px 10px;
          vertical-align: middle;
        }
        
        .dataTable tbody tr:hover {
          background: rgba(168, 179, 217, 0.1);
        }
        
        /* Chart containers with consistent sizing */
        .plotly, .shiny-plot-output, .html-widget {
          height: 350px !important;
          width: 100%;
        }
        
        /* Wordcloud containers */
        .wordcloud2 {
          height: 350px !important;
          width: 100%;
        }
        
        /* Spinner styling */
        .shiny-spinner-container {
          background: rgba(255, 255, 255, 0.9);
          border-radius: 15px;
        }
        
        /* Page headers with consistent spacing and proper alignment */
        .page-header-container {
          display: flex;
          justify-content: space-between;
          align-items: flex-start;
          margin-bottom: 20px;
          margin-top: 30px;
          padding: 0 10px;
          flex-wrap: wrap;
          gap: 15px;
        }
        
        .page-title h2 {
          margin: 0;
          color: #485569;
          font-weight: 300;
          text-shadow: 0 1px 3px rgba(0,0,0,0.1);
          font-size: 28px;
        }
        
        .page-controls {
          display: flex;
          align-items: center;
          min-width: 200px;
        }
        
        .page-controls .form-group {
          margin-bottom: 0;
          width: 100%;
        }
        
        .page-controls label {
          font-weight: 500;
          color: #485569;
          margin-bottom: 5px;
          font-size: 14px;
        }
        
        .page-controls .form-control {
          border-radius: 8px;
          border: 2px solid #dee2e6;
          padding: 8px 12px;
          font-size: 14px;
          transition: all 0.3s ease;
          background: #ffffff;
          box-shadow: 0 2px 8px rgba(0,0,0,0.05);
        }
        
        .page-controls .form-control:focus {
          border-color: #a8b3d9;
          box-shadow: 0 0 0 3px rgba(168, 179, 217, 0.1);
          outline: none;
        }
        
        /* Responsive design for page header */
        @media (max-width: 768px) {
          .page-header-container {
            flex-direction: column;
            align-items: stretch;
            gap: 10px;
          }
          
          .page-title h2 {
            font-size: 24px;
            text-align: center;
          }
          
          .page-controls {
            justify-content: center;
          }
        }
        
        h2, h3, h4 {
          color: #485569;
          font-weight: 300;
          margin: 0 0 20px 0;
          padding: 0;
          text-shadow: 0 1px 3px rgba(0,0,0,0.1);
        }
        
        /* Responsive adjustments for perfect alignment */
        @media (max-width: 768px) {
          .col-sm-3, .col-sm-4, .col-sm-6 {
            width: 100%;
          }
          
          .small-box {
            height: auto;
            min-height: 100px;
          }
          
          .box {
            min-height: auto;
          }
        }
        
        /* Ensure all boxes in a row have the same height */
        @media (min-width: 769px) {
          .row .box,
          .row .small-box {
            height: 100%;
          }
        }
        
        /* Perfect grid alignment */
        .content-wrapper .row {
          display: flex;
          flex-wrap: wrap;
          align-items: stretch;
        }
        
        /* Smooth transitions for all interactive elements */
        * {
          transition: box-shadow 0.3s ease, transform 0.3s ease;
        }
      "))
    ),
    
    # Tab content
    tabItems(
      
      # Overview Tab
      tabItem(
        tabName = "overview",
        fluidRow(
          column(
            width = 12,
            div(
              class = "page-header-container",
              div(
                class = "page-title",
                h2("Campaign Overview")
              ),
              div(
                class = "page-controls",
                selectInput(
                  "time_range",
                  "Time Range:",
                  choices = list(
                    "Last 7 days" = 7,
                    "Last 30 days" = 30,
                    "Last 3 months" = 90
                  ),
                  selected = 7,
                  width = "200px"
                )
              )
            )
          )
        ),
        
        # Metric cards
        fluidRow(
          valueBoxOutput("total_posts", width = 3),
          valueBoxOutput("avg_engagement", width = 3),
          valueBoxOutput("positive_sentiment", width = 3),
          valueBoxOutput("total_reach", width = 3)
        ),
        
        # Charts
        fluidRow(
          box(
            title = "Engagement Over Time",
            status = "primary",
            solidHeader = TRUE,
            width = 6,
            height = "420px",
            withSpinner(plotlyOutput("engagement_timeline", height = "350px"))
          ),
          box(
            title = "Sentiment Distribution",
            status = "primary",
            solidHeader = TRUE,
            width = 6,
            height = "420px",
            withSpinner(plotlyOutput("sentiment_pie", height = "350px"))
          )
        )
      ),
      
      # Sentiment Analysis Tab
      tabItem(
        tabName = "sentiment",
        fluidRow(
          column(
            width = 12,
            h2("Sentiment Analysis")
          )
        ),
        
        # Real-time sentiment analysis
        fluidRow(
          box(
            title = "Real-time Sentiment Analysis",
            status = "primary",
            solidHeader = TRUE,
            width = 12,
            height = "250px",
            textAreaInput(
              "sentiment_text",
              "Enter social media text for analysis:",
              placeholder = "Enter social media text for real-time sentiment analysis...",
              width = "100%",
              height = "100px"
            ),
            actionButton(
              "analyze_sentiment",
              "Analyze Sentiment",
              class = "btn-primary",
              icon = icon("search")
            ),
            br(), br(),
            verbatimTextOutput("sentiment_result")
          )
        ),
        
        # Sentiment charts
        fluidRow(
          box(
            title = "Sentiment Trends by Platform",
            status = "primary",
            solidHeader = TRUE,
            width = 12,
            height = "420px",
            withSpinner(plotlyOutput("sentiment_trends", height = "350px"))
          )
        ),
        
        fluidRow(
          box(
            title = "Word Cloud - Positive Posts",
            status = "success",
            solidHeader = TRUE,
            width = 6,
            height = "420px",
            withSpinner(wordcloud2Output("positive_wordcloud", height = "350px"))
          ),
          box(
            title = "Word Cloud - Negative Posts",
            status = "danger",
            solidHeader = TRUE,
            width = 6,
            height = "420px",
            withSpinner(wordcloud2Output("negative_wordcloud", height = "350px"))
          )
        )
      ),
      
      # Engagement Tab
      tabItem(
        tabName = "engagement",
        fluidRow(
          column(
            width = 12,
            h2("Engagement Metrics")
          )
        ),
        
        # Platform metrics
        fluidRow(
          valueBoxOutput("facebook_metrics", width = 4),
          valueBoxOutput("twitter_metrics", width = 4),
          valueBoxOutput("instagram_metrics", width = 4)
        ),
        
        fluidRow(
          box(
            title = "Engagement Rate by Platform",
            status = "primary",
            solidHeader = TRUE,
            width = 12,
            height = "420px",
            withSpinner(plotlyOutput("platform_engagement", height = "350px"))
          )
        ),
        
        fluidRow(
          box(
            title = "Best Performing Posts",
            status = "primary",
            solidHeader = TRUE,
            width = 12,
            height = "420px",
            withSpinner(DT::dataTableOutput("top_posts", height = "350px"))
          )
        )
      ),
      
      # Trends Tab
      tabItem(
        tabName = "trends",
        fluidRow(
          column(
            width = 12,
            h2("Trends & Insights")
          )
        ),
        
        fluidRow(
          box(
            title = "Trending Hashtags",
            status = "primary",
            solidHeader = TRUE,
            width = 6,
            height = "420px",
            uiOutput("trending_hashtags")
          ),
          box(
            title = "Peak Activity Hours",
            status = "primary",
            solidHeader = TRUE,
            width = 6,
            height = "420px",
            withSpinner(plotlyOutput("activity_heatmap", height = "350px"))
          )
        ),
        
        fluidRow(
          box(
            title = "Campaign Performance Comparison",
            status = "primary",
            solidHeader = TRUE,
            width = 12,
            height = "420px",
            withSpinner(plotlyOutput("campaign_comparison", height = "350px"))
          )
        ),
        
        # Content Reach Analysis
        h3("Content Reach Analysis"),
        fluidRow(
          box(
            title = "Reach by Platform",
            status = "info",
            solidHeader = TRUE,
            width = 6,
            height = "420px",
            withSpinner(plotlyOutput("platform_reach", height = "350px"))
          ),
          box(
            title = "Content Type Performance",
            status = "info",
            solidHeader = TRUE,
            width = 6,
            height = "420px",
            withSpinner(plotlyOutput("content_type", height = "350px"))
          )
        ),
        
        fluidRow(
          box(
            title = "AI-Generated Insights",
            status = "warning",
            solidHeader = TRUE,
            width = 12,
            height = "300px",
            uiOutput("ai_insights")
          )
        )
      ),
      
      # Data Upload Tab
      tabItem(
        tabName = "upload",
        fluidRow(
          column(
            width = 12,
            h2("Data Upload & Management")
          )
        ),
        
        fluidRow(
          box(
            title = "Upload Social Media Data",
            status = "primary",
            solidHeader = TRUE,
            width = 12,
            height = "300px",
            div(
              class = "upload-area",
              fileInput(
                "file_upload",
                "Choose CSV or JSON file",
                accept = c(".csv", ".json", ".xlsx"),
                multiple = FALSE,
                buttonLabel = "Browse Files",
                placeholder = "Drag and drop files or click to browse"
              )
            ),
            br(),
            verbatimTextOutput("upload_status")
          )
        ),
        
        fluidRow(
          box(
            title = "Data Sources Configuration",
            status = "info",
            solidHeader = TRUE,
            width = 12,
            height = "250px",
            fluidRow(
              column(
                width = 4,
                div(
                  class = "insight-card platform-twitter",
                  h4(icon("twitter"), " Twitter API"),
                  actionButton("connect_twitter", "Connect", class = "btn-outline")
                )
              ),
              column(
                width = 4,
                div(
                  class = "insight-card platform-facebook",
                  h4(icon("facebook"), " Facebook API"),
                  actionButton("connect_facebook", "Connect", class = "btn-outline")
                )
              ),
              column(
                width = 4,
                div(
                  class = "insight-card platform-instagram",
                  h4(icon("instagram"), " Instagram API"),
                  actionButton("connect_instagram", "Connect", class = "btn-outline")
                )
              )
            )
          )
        )
      )
    )
  )
)

# Define Server
server <- function(input, output, session) {
  
  # Reactive values
  values <- reactiveValues(
    data = sample_data,
    last_updated = Sys.time()
  )
  
  # Calculate metrics
  calculate_metrics <- reactive({
    data <- values$data
    
    total_posts <- nrow(data)
    avg_engagement <- round(mean(data$engagement_rate, na.rm = TRUE), 1)
    positive_pct <- round(sum(data$sentiment == "positive") / nrow(data) * 100, 1)
    total_reach <- scales::comma(sum(data$followers))
    
    list(
      total_posts = total_posts,
      avg_engagement = avg_engagement,
      positive_sentiment = positive_pct,
      total_reach = total_reach
    )
  })
  
  # Value boxes for overview
  output$total_posts <- renderValueBox({
    metrics <- calculate_metrics()
    valueBox(
      value = scales::comma(metrics$total_posts),
      subtitle = "Total Posts Analyzed",
      icon = icon("comments"),
      color = "light-blue"
    )
  })
  
  output$avg_engagement <- renderValueBox({
    metrics <- calculate_metrics()
    valueBox(
      value = paste0(metrics$avg_engagement, "%"),
      subtitle = "Average Engagement",
      icon = icon("heart"),
      color = "aqua"
    )
  })
  
  output$positive_sentiment <- renderValueBox({
    metrics <- calculate_metrics()
    valueBox(
      value = paste0(metrics$positive_sentiment, "%"),
      subtitle = "Positive Sentiment",
      icon = icon("smile"),
      color = "orange"
    )
  })
  
  output$total_reach <- renderValueBox({
    metrics <- calculate_metrics()
    valueBox(
      value = metrics$total_reach,
      subtitle = "Total Reach",
      icon = icon("share-alt"),
      color = "purple"
    )
  })
  
  # Platform-specific metrics
  output$facebook_metrics <- renderValueBox({
    fb_data <- values$data[values$data$platform == "Facebook", ]
    if (nrow(fb_data) > 0) {
      total_likes <- scales::comma(sum(fb_data$likes))
      total_shares <- scales::comma(sum(fb_data$shares))
      total_comments <- scales::comma(sum(fb_data$comments))
      subtitle <- paste("Likes:", total_likes, "| Shares:", total_shares, "| Comments:", total_comments)
    } else {
      subtitle <- "No data"
    }
    
    valueBox(
      value = "Facebook",
      subtitle = subtitle,
      icon = icon("facebook"),
      color = "aqua"
    )
  })
  
  output$twitter_metrics <- renderValueBox({
    tw_data <- values$data[values$data$platform == "Twitter", ]
    if (nrow(tw_data) > 0) {
      total_likes <- scales::comma(sum(tw_data$likes))
      total_shares <- scales::comma(sum(tw_data$shares))
      total_comments <- scales::comma(sum(tw_data$comments))
      subtitle <- paste("Likes:", total_likes, "| Retweets:", total_shares, "| Replies:", total_comments)
    } else {
      subtitle <- "No data"
    }
    
    valueBox(
      value = "Twitter",
      subtitle = subtitle,
      icon = icon("twitter"),
      color = "light-blue"
    )
  })
  
  output$instagram_metrics <- renderValueBox({
    ig_data <- values$data[values$data$platform == "Instagram", ]
    if (nrow(ig_data) > 0) {
      total_likes <- scales::comma(sum(ig_data$likes))
      total_shares <- scales::comma(sum(ig_data$shares))
      total_comments <- scales::comma(sum(ig_data$comments))
      subtitle <- paste("Likes:", total_likes, "| Saves:", total_shares, "| Comments:", total_comments)
    } else {
      subtitle <- "No data"
    }
    
    valueBox(
      value = "Instagram",
      subtitle = subtitle,
      icon = icon("instagram"),
      color = "orange"
    )
  })
  
  # Engagement timeline chart
  output$engagement_timeline <- renderPlotly({
    data <- values$data
    
    daily_engagement <- data %>%
      group_by(date) %>%
      summarise(avg_engagement = mean(engagement_rate), .groups = "drop")
    
    p <- ggplot(daily_engagement, aes(x = date, y = avg_engagement)) +
      geom_line(color = "#667eea", linewidth = 2) +
      geom_point(color = "#667eea", size = 3) +
      labs(
        title = "",
        x = "Date",
        y = "Engagement Rate (%)"
      ) +
      theme_minimal() +
      theme(
        plot.title = element_blank(),
        axis.text = element_text(size = 11),
        axis.title = element_text(size = 12)
      )
    
    ggplotly(p, tooltip = c("x", "y"))
  })
  
  # Sentiment pie chart
  output$sentiment_pie <- renderPlotly({
    data <- values$data
    
    sentiment_counts <- data %>%
      count(sentiment) %>%
      mutate(percentage = n / sum(n) * 100)
    
    colors <- c("positive" = "#10b981", "neutral" = "#f59e0b", "negative" = "#ef4444")
    
    p <- plot_ly(
      sentiment_counts,
      labels = ~sentiment,
      values = ~percentage,
      type = "pie",
      marker = list(colors = colors[sentiment_counts$sentiment])
    ) %>%
      layout(
        showlegend = TRUE,
        margin = list(l = 0, r = 0, t = 0, b = 0)
      )
    
    p
  })
  
  # Sentiment trends chart
  output$sentiment_trends <- renderPlotly({
    create_sentiment_timeline(values$data)
  })
  
  # Platform engagement chart
  output$platform_engagement <- renderPlotly({
    create_platform_comparison(values$data)
  })
  
  # Activity heatmap
  output$activity_heatmap <- renderPlotly({
    create_engagement_heatmap(values$data)
  })
  
  # Word clouds
  create_wordcloud_data <- function(sentiment_filter) {
    data <- values$data
    if (sentiment_filter != "all") {
      data <- data[data$sentiment == sentiment_filter, ]
    }
    
    if (nrow(data) == 0) return(NULL)
    
    text <- paste(data$content, collapse = " ")
    text <- gsub("http\\S+|www\\S+|@\\w+|#\\w+", "", text)
    text <- gsub("[^[:alnum:][:space:]]", "", text)
    text <- tolower(text)
    
    words <- unlist(strsplit(text, "\\s+"))
    words <- words[!words %in% c("", stopwords("english"), "ngo", "will", "can", "get")]
    
    if (length(words) == 0) return(NULL)
    
    word_freq <- table(words)
    word_df <- data.frame(
      word = names(word_freq),
      freq = as.numeric(word_freq),
      stringsAsFactors = FALSE
    )
    
    word_df[word_df$freq >= 2, ]
  }
  
  output$positive_wordcloud <- renderWordcloud2({
    word_data <- create_wordcloud_data("positive")
    if (!is.null(word_data) && nrow(word_data) > 0) {
      wordcloud2(word_data, color = "#10b981", backgroundColor = "white")
    }
  })
  
  output$negative_wordcloud <- renderWordcloud2({
    word_data <- create_wordcloud_data("negative")
    if (!is.null(word_data) && nrow(word_data) > 0) {
      wordcloud2(word_data, color = "#ef4444", backgroundColor = "white")
    }
  })
  
  # Top posts table
  output$top_posts <- DT::renderDataTable({
    top_posts <- values$data %>%
      arrange(desc(engagement_rate)) %>%
      head(10) %>%
      select(platform, content, engagement_rate, likes, shares, comments) %>%
      mutate(
        content = substr(content, 1, 100),
        engagement_rate = round(engagement_rate, 2)
      )
    
    DT::datatable(
      top_posts,
      options = list(
        pageLength = 10,
        scrollY = "300px",
        scrollCollapse = TRUE,
        dom = 'tp'
      ),
      colnames = c("Platform", "Content", "Engagement %", "Likes", "Shares", "Comments"),
      rownames = FALSE
    )
  })
  
  # Trending hashtags
  output$trending_hashtags <- renderUI({
    hashtags <- c("#CommunitySupport", "#CleanWater", "#Education", 
                  "#HealthcareForAll", "#EnvironmentalProtection", "#YouthEmpowerment")
    
    hashtag_elements <- lapply(hashtags, function(tag) {
      span(class = "hashtag", tag)
    })
    
    div(hashtag_elements)
  })
  
  # Campaign comparison chart
  output$campaign_comparison <- renderPlotly({
    # Mock data for campaign comparison
    campaigns <- data.frame(
      campaign = rep(c("Clean Water Campaign", "Education Initiative"), each = 6),
      metric = rep(c("Reach", "Engagement", "Sentiment", "Conversion", "Shares", "Comments"), 2),
      value = c(85, 75, 90, 65, 80, 70, 70, 85, 80, 75, 70, 85)
    )
    
    p <- plot_ly(
      campaigns,
      r = ~value,
      theta = ~metric,
      color = ~campaign,
      type = "scatterpolar",
      fill = "toself",
      colors = c("#667eea", "#10b981")
    ) %>%
      layout(
        polar = list(
          radialaxis = list(visible = TRUE, range = c(0, 100))
        )
      )
    
    p
  })
  
  # Platform reach chart
  output$platform_reach <- renderPlotly({
    reach_data <- data.frame(
      platform = c("Facebook", "Instagram", "Twitter", "LinkedIn"),
      reach = c(3100000, 2400000, 1800000, 950000),
      colors = c("#1877f2", "#e4405f", "#1da1f2", "#0077b5")
    )
    
    p <- plot_ly(
      reach_data,
      labels = ~platform,
      values = ~reach,
      type = "pie",
      marker = list(colors = ~colors)
    ) %>%
      layout(
        showlegend = TRUE,
        margin = list(l = 0, r = 0, t = 0, b = 0)
      )
    
    p
  })
  
  # Content type chart
  output$content_type <- renderPlotly({
    content_data <- data.frame(
      type = c("Video", "Image", "Text", "Carousel", "Stories"),
      reach = c(45000, 28000, 18000, 35000, 52000)
    )
    
    p <- ggplot(content_data, aes(x = reorder(type, reach), y = reach)) +
      geom_col(fill = "#667eea", alpha = 0.8) +
      coord_flip() +
      labs(x = "Content Type", y = "Average Reach") +
      theme_minimal()
    
    ggplotly(p)
  })
  
  # AI insights
  output$ai_insights <- renderUI({
    insights <- c(
      "Instagram posts with images get 67% more engagement than text-only posts",
      "Peak engagement time is between 7-9 PM on weekdays",
      "Environmental topics show 23% higher positive sentiment this month",
      "Video content reaches 3x more people than static images",
      "Hashtag usage increases engagement by 2x on average"
    )
    
    insight_elements <- lapply(insights, function(insight) {
      div(
        class = "insight-card",
        p(icon("lightbulb"), insight)
      )
    })
    
    div(insight_elements)
  })
  
  # Real-time sentiment analysis
  observeEvent(input$analyze_sentiment, {
    text <- input$sentiment_text
    if (nchar(text) > 0) {
      # Simple sentiment analysis
      positive_words <- c("good", "great", "excellent", "amazing", "wonderful", "love", "happy")
      negative_words <- c("bad", "terrible", "awful", "hate", "angry", "sad", "disappointed")
      
      words <- tolower(unlist(strsplit(text, "\\W+")))
      pos_count <- sum(words %in% positive_words)
      neg_count <- sum(words %in% negative_words)
      
      if (pos_count > neg_count) {
        sentiment <- "Positive"
        score <- (pos_count - neg_count) / length(words)
        class <- "sentiment-positive"
      } else if (neg_count > pos_count) {
        sentiment <- "Negative"
        score <- (pos_count - neg_count) / length(words)
        class <- "sentiment-negative"
      } else {
        sentiment <- "Neutral"
        score <- 0
        class <- "sentiment-neutral"
      }
      
      output$sentiment_result <- renderText({
        paste("Sentiment:", sentiment, "\nScore:", round(score, 3))
      })
    }
  })
  
  # File upload handling
  observeEvent(input$file_upload, {
    req(input$file_upload)
    
    tryCatch({
      ext <- tools::file_ext(input$file_upload$datapath)
      
      if (ext == "csv") {
        new_data <- read.csv(input$file_upload$datapath, stringsAsFactors = FALSE)
      } else if (ext == "json") {
        new_data <- fromJSON(input$file_upload$datapath)
      } else {
        stop("Unsupported file format")
      }
      
      # Process and update data
      processed_data <- process_social_media_data(data_json = toJSON(new_data))
      values$data <- processed_data
      values$last_updated <- Sys.time()
      
      output$upload_status <- renderText({
        paste("File uploaded successfully!\n",
              "Rows:", nrow(new_data), "\n",
              "Last updated:", format(values$last_updated, "%Y-%m-%d %H:%M:%S"))
      })
      
    }, error = function(e) {
      output$upload_status <- renderText({
        paste("Error uploading file:", e$message)
      })
    })
  })
  
  # Refresh data
  observeEvent(input$refresh_data, {
    values$last_updated <- Sys.time()
    showNotification("Data refreshed successfully!", type = "success")
  })
  
  # Export report
  output$export_report <- downloadHandler(
    filename = function() {
      paste("ngo-analytics-report-", Sys.Date(), ".json", sep = "")
    },
    content = function(file) {
      metrics <- calculate_metrics()
      
      report_data <- list(
        generated_at = Sys.time(),
        metrics = metrics,
        data_summary = list(
          total_rows = nrow(values$data),
          platforms = unique(values$data$platform),
          date_range = range(values$data$date)
        ),
        insights = generate_insights(values$data)
      )
      
      writeLines(toJSON(report_data, pretty = TRUE), file)
    }
  )
}

# Run the application
shinyApp(ui = ui, server = server)