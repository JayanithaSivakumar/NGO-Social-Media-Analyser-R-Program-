library(shiny)
library(shinydashboard)
library(DT)
library(plotly)
library(ggplot2)
library(dplyr)

# Generate sample data
generate_sample_data <- function() {
  set.seed(42)
  platforms <- c("Facebook", "Twitter", "Instagram", "LinkedIn")
  n <- 100
  
  data.frame(
    platform = sample(platforms, n, replace = TRUE, prob = c(0.3, 0.25, 0.3, 0.15)),
    content = paste("Sample post", 1:n),
    sentiment = sample(c("positive", "neutral", "negative"), n, replace = TRUE, prob = c(0.4, 0.4, 0.2)),
    date = seq.Date(from = as.Date("2024-11-01"), to = as.Date("2024-12-01"), length.out = n),
    likes = rpois(n, lambda = 50),
    shares = rpois(n, lambda = 15),
    comments = rpois(n, lambda = 8),
    followers = sample(5000:50000, n, replace = TRUE)
  )
}

sample_data <- generate_sample_data()
sample_data$total_engagement <- sample_data$likes + sample_data$shares + sample_data$comments
sample_data$engagement_rate <- (sample_data$total_engagement / sample_data$followers) * 100

# UI
ui <- dashboardPage(
  dashboardHeader(title = "NGO Social Media Analytics"),
  
  dashboardSidebar(
    sidebarMenu(
      menuItem("Overview", tabName = "overview", icon = icon("tachometer-alt")),
      menuItem("Platform Analysis", tabName = "platforms", icon = icon("chart-bar")),
      menuItem("Engagement", tabName = "engagement", icon = icon("users"))
    )
  ),
  
  dashboardBody(
    tags$head(
      tags$style(HTML("
        .content-wrapper { background-color: #f4f7fc; }
        .box { border-radius: 10px; box-shadow: 0 2px 10px rgba(0,0,0,0.1); }
        .box-header { background: linear-gradient(90deg, #667eea, #764ba2); color: white; }
      "))
    ),
    
    tabItems(
      # Overview Tab
      tabItem(
        tabName = "overview",
        fluidRow(
          valueBoxOutput("total_posts", width = 3),
          valueBoxOutput("avg_engagement", width = 3),
          valueBoxOutput("positive_sentiment", width = 3),
          valueBoxOutput("total_reach", width = 3)
        ),
        
        fluidRow(
          box(
            title = "Engagement Over Time", 
            status = "primary", 
            solidHeader = TRUE,
            width = 8,
            plotlyOutput("engagement_timeline")
          ),
          box(
            title = "Platform Distribution", 
            status = "primary", 
            solidHeader = TRUE,
            width = 4,
            plotlyOutput("platform_pie")
          )
        )
      ),
      
      # Platform Analysis Tab
      tabItem(
        tabName = "platforms",
        fluidRow(
          box(
            title = "Platform Performance", 
            status = "primary", 
            solidHeader = TRUE,
            width = 12,
            plotlyOutput("platform_comparison")
          )
        ),
        
        fluidRow(
          box(
            title = "Sentiment by Platform", 
            status = "primary", 
            solidHeader = TRUE,
            width = 12,
            plotlyOutput("sentiment_by_platform")
          )
        )
      ),
      
      # Engagement Tab
      tabItem(
        tabName = "engagement",
        fluidRow(
          box(
            title = "Top Performing Posts", 
            status = "primary", 
            solidHeader = TRUE,
            width = 12,
            DT::dataTableOutput("top_posts")
          )
        )
      )
    )
  )
)

# Server
server <- function(input, output) {
  
  # Value boxes
  output$total_posts <- renderValueBox({
    valueBox(
      value = nrow(sample_data),
      subtitle = "Total Posts",
      icon = icon("comments"),
      color = "blue"
    )
  })
  
  output$avg_engagement <- renderValueBox({
    valueBox(
      value = paste0(round(mean(sample_data$engagement_rate), 1), "%"),
      subtitle = "Avg Engagement",
      icon = icon("heart"),
      color = "green"
    )
  })
  
  output$positive_sentiment <- renderValueBox({
    positive_pct <- round(sum(sample_data$sentiment == "positive") / nrow(sample_data) * 100, 1)
    valueBox(
      value = paste0(positive_pct, "%"),
      subtitle = "Positive Sentiment",
      icon = icon("smile"),
      color = "yellow"
    )
  })
  
  output$total_reach <- renderValueBox({
    valueBox(
      value = scales::comma(sum(sample_data$followers)),
      subtitle = "Total Reach",
      icon = icon("share-alt"),
      color = "red"
    )
  })
  
  # Charts
  output$engagement_timeline <- renderPlotly({
    daily_data <- sample_data %>%
      group_by(date) %>%
      summarise(avg_engagement = mean(engagement_rate), .groups = "drop")
    
    p <- ggplot(daily_data, aes(x = date, y = avg_engagement)) +
      geom_line(color = "#667eea", size = 1.5) +
      geom_point(color = "#667eea", size = 2) +
      labs(x = "Date", y = "Engagement Rate (%)") +
      theme_minimal()
    
    ggplotly(p)
  })
  
  output$platform_pie <- renderPlotly({
    platform_counts <- table(sample_data$platform)
    
    plot_ly(
      labels = names(platform_counts),
      values = as.numeric(platform_counts),
      type = "pie"
    )
  })
  
  output$platform_comparison <- renderPlotly({
    platform_stats <- sample_data %>%
      group_by(platform) %>%
      summarise(
        avg_engagement = mean(engagement_rate),
        total_posts = n(),
        .groups = "drop"
      )
    
    p <- ggplot(platform_stats, aes(x = reorder(platform, avg_engagement), y = avg_engagement)) +
      geom_col(fill = "#667eea", alpha = 0.8) +
      coord_flip() +
      labs(x = "Platform", y = "Average Engagement Rate (%)") +
      theme_minimal()
    
    ggplotly(p)
  })
  
  output$sentiment_by_platform <- renderPlotly({
    sentiment_data <- sample_data %>%
      group_by(platform, sentiment) %>%
      summarise(count = n(), .groups = "drop")
    
    p <- ggplot(sentiment_data, aes(x = platform, y = count, fill = sentiment)) +
      geom_col(position = "stack") +
      scale_fill_manual(values = c("positive" = "#2ecc71", "neutral" = "#f39c12", "negative" = "#e74c3c")) +
      labs(x = "Platform", y = "Number of Posts", fill = "Sentiment") +
      theme_minimal()
    
    ggplotly(p)
  })
  
  output$top_posts <- DT::renderDataTable({
    top_posts <- sample_data %>%
      arrange(desc(engagement_rate)) %>%
      head(10) %>%
      select(platform, content, engagement_rate, likes, shares, comments)
    
    DT::datatable(
      top_posts,
      options = list(pageLength = 10, scrollX = TRUE),
      rownames = FALSE
    )
  })
}

shinyApp(ui = ui, server = server)