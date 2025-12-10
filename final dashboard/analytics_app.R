library(shiny)
library(shinydashboard)
library(plotly)
library(DT)

# Source the analytics functions
source("R/analytics.R", local = TRUE)

# Create sample data for demonstration
sample_data <- generate_sample_data(500)

# Define calculate_performance_metrics if not available
if (!exists("calculate_performance_metrics")) {
  calculate_performance_metrics <- function(data) {
    list(
      total_posts = nrow(data),
      avg_engagement = mean(data$engagement_rate, na.rm = TRUE),
      positive_sentiment_pct = sum(data$sentiment == "positive", na.rm = TRUE) / nrow(data) * 100,
      platforms = length(unique(data$platform))
    )
  }
}

# UI
ui <- dashboardPage(
  dashboardHeader(title = "NGO Social Media Analytics"),
  
  dashboardSidebar(
    sidebarMenu(
      menuItem("Analytics Dashboard", tabName = "dashboard", icon = icon("chart-line")),
      menuItem("Data Analysis", tabName = "analysis", icon = icon("analytics"))
    )
  ),
  
  dashboardBody(
    tags$head(
      tags$style(HTML("
        .content-wrapper { background: linear-gradient(135deg, #f5f7fa 0%, #c3cfe2 100%); }
        .box { border-radius: 15px; box-shadow: 0 4px 20px rgba(0,0,0,0.08); }
        .box-header { background: linear-gradient(90deg, #667eea, #764ba2); color: white; border-radius: 15px 15px 0 0; }
      "))
    ),
    
    tabItems(
      # Dashboard Tab
      tabItem(
        tabName = "dashboard",
        h2("NGO Social Media Analytics Dashboard"),
        
        fluidRow(
          valueBoxOutput("total_posts", width = 3),
          valueBoxOutput("avg_engagement", width = 3),
          valueBoxOutput("sentiment_score", width = 3),
          valueBoxOutput("platform_count", width = 3)
        ),
        
        fluidRow(
          box(
            title = "Sentiment Timeline", 
            status = "primary", 
            solidHeader = TRUE,
            width = 6,
            height = 400,
            plotlyOutput("sentiment_timeline", height = "320px")
          ),
          box(
            title = "Platform Comparison", 
            status = "primary", 
            solidHeader = TRUE,
            width = 6,
            height = 400,
            plotlyOutput("platform_comparison", height = "320px")
          )
        ),
        
        fluidRow(
          box(
            title = "Engagement Heatmap", 
            status = "primary", 
            solidHeader = TRUE,
            width = 8,
            height = 400,
            plotlyOutput("engagement_heatmap", height = "320px")
          ),
          box(
            title = "Analytics Insights", 
            status = "info", 
            solidHeader = TRUE,
            width = 4,
            height = 400,
            verbatimTextOutput("insights")
          )
        )
      ),
      
      # Analysis Tab
      tabItem(
        tabName = "analysis",
        h2("Detailed Data Analysis"),
        
        fluidRow(
          box(
            title = "Performance Metrics", 
            status = "primary", 
            solidHeader = TRUE,
            width = 12,
            verbatimTextOutput("performance_metrics")
          )
        ),
        
        fluidRow(
          box(
            title = "Data Summary", 
            status = "primary", 
            solidHeader = TRUE,
            width = 12,
            DT::dataTableOutput("data_table")
          )
        )
      )
    )
  )
)

# Server
server <- function(input, output) {
  
  # Calculate metrics
  metrics <- calculate_performance_metrics(sample_data)
  
  # Value boxes
  output$total_posts <- renderValueBox({
    valueBox(
      value = metrics$total_posts,
      subtitle = "Total Posts",
      icon = icon("comments"),
      color = "blue"
    )
  })
  
  output$avg_engagement <- renderValueBox({
    valueBox(
      value = paste0(round(metrics$avg_engagement, 1), "%"),
      subtitle = "Avg Engagement",
      icon = icon("heart"),
      color = "green"
    )
  })
  
  output$sentiment_score <- renderValueBox({
    valueBox(
      value = paste0(round(metrics$positive_sentiment_pct, 1), "%"),
      subtitle = "Positive Sentiment",
      icon = icon("smile"),
      color = "yellow"
    )
  })
  
  output$platform_count <- renderValueBox({
    valueBox(
      value = length(unique(sample_data$platform)),
      subtitle = "Platforms",
      icon = icon("share-alt"),
      color = "red"
    )
  })
  
  # Charts
  output$sentiment_timeline <- renderPlotly({
    create_sentiment_timeline(sample_data)
  })
  
  output$platform_comparison <- renderPlotly({
    create_platform_comparison(sample_data)
  })
  
  output$engagement_heatmap <- renderPlotly({
    create_engagement_heatmap(sample_data)
  })
  
  # Analytics outputs
  output$insights <- renderText({
    insights <- generate_insights(sample_data)
    paste(insights, collapse = "\n\n")
  })
  
  output$performance_metrics <- renderText({
    paste(capture.output(str(metrics)), collapse = "\n")
  })
  
  output$data_table <- DT::renderDataTable({
    display_data <- sample_data[1:100, c("platform", "sentiment", "engagement_rate", "date", "likes", "shares", "comments")]
    DT::datatable(
      display_data,
      options = list(pageLength = 10, scrollX = TRUE),
      rownames = FALSE
    ) %>%
      DT::formatRound(columns = "engagement_rate", digits = 2)
  })
}

# Run the app
shinyApp(ui = ui, server = server)