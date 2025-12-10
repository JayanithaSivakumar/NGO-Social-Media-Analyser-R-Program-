# Simple NGO Dashboard - Minimal Version
# This version uses only base shiny package for quick startup

library(shiny)

# Simple UI
ui <- fluidPage(
  titlePanel("NGO Social Media Analytics Dashboard"),
   # nolint: trailing_whitespace_linter, indentation_linter, indentation_linter.
  sidebarLayout(
    sidebarPanel(
      h3("Dashboard Controls"),
      selectInput("platform",  # nolint: trailing_whitespace_linter, trailing_whitespace_linter.
                  "Select Platform:", 
                  choices = list("All" = "all", 
                               "Facebook" = "Facebook",
                               "Twitter" = "Twitter",  # nolint: trailing_whitespace_linter.
                               "Instagram" = "Instagram")),
      
      br(),
       # nolint: trailing_whitespace_linter.
      textAreaInput("sentiment_text",  # nolint: trailing_whitespace_linter.
                   "Analyze Text Sentiment:", # nolint: indentation_linter.
                   placeholder = "Enter text to analyze...",
                   height = "100px"),
      
      actionButton("analyze", "Analyze", class = "btn-primary"),
      
      br(), br(),
       # nolint: trailing_whitespace_linter.
      verbatimTextOutput("sentiment_result")
    ),
     # nolint: trailing_whitespace_linter, indentation_linter.
    mainPanel(
      h3("Key Metrics"),
       # nolint: trailing_whitespace_linter.
      fluidRow(
        column(3,
               wellPanel( # nolint: indentation_linter.
                 h4("Total Posts", style = "color: #337ab7;"),
                 h2(textOutput("total_posts"), style = "color: #337ab7;")
               )
        ),
        column(3,
               wellPanel(
                 h4("Avg Engagement", style = "color: #5cb85c;"),
                 h2(textOutput("avg_engagement"), style = "color: #5cb85c;")
               )
        ),
        column(3,
               wellPanel(
                 h4("Positive Sentiment", style = "color: #f0ad4e;"),
                 h2(textOutput("positive_sentiment"), style = "color: #f0ad4e;")
               )
        ),
        column(3,
               wellPanel(
                 h4("Total Reach", style = "color: #d9534f;"),
                 h2(textOutput("total_reach"), style = "color: #d9534f;")
               )
        )
      ),
       # nolint: trailing_whitespace_linter, indentation_linter.
      br(),
      
      h3("Sample Data"),
      tableOutput("data_table"),
       # nolint: trailing_whitespace_linter.
      br(),
      
      h3("Platform Summary"),
      tableOutput("platform_summary")
    )
  )
)

# Simple server logic
server <- function(input, output, session) {
  
  # Load sample data
  sample_data <- data.frame(
    platform = c("Facebook", "Twitter", "Instagram", "Facebook", "Twitter", "Instagram"),
    content = c(
      "Our volunteers helped 500 families this week!",
      "Thank you to all our donors for the clean water project!",
      "Beautiful moments from our education program.",
      "Monthly update: We've reached 1200+ families.",
      "New partnership with local healthcare center.",
      "Urgent: We need volunteers for disaster relief."
    ),
    likes = c(245, 178, 567, 134, 98, 234),
    shares = c(89, 156, 89, 45, 67, 123),
    comments = c(34, 23, 78, 12, 15, 45),
    sentiment = c("positive", "positive", "positive", "neutral", "neutral", "negative"),
    stringsAsFactors = FALSE
  )
  
  # Add calculated fields
  sample_data$total_engagement <- sample_data$likes + sample_data$shares + sample_data$comments
  sample_data$followers <- c(15000, 8500, 22000, 15000, 8500, 22000)
  sample_data$engagement_rate <- round((sample_data$total_engagement / sample_data$followers) * 100, 2)
  
  # Reactive data based on platform filter
  filtered_data <- reactive({
    if(input$platform == "all") {
      sample_data
    } else {
      sample_data[sample_data$platform == input$platform, ]
    }
  })
   # nolint: trailing_whitespace_linter.
  # Metrics
  output$total_posts <- renderText({
    nrow(filtered_data())
  })
  
  output$avg_engagement <- renderText({
    paste0(round(mean(filtered_data()$engagement_rate), 1), "%")
  })
   # nolint: trailing_whitespace_linter.
  output$positive_sentiment <- renderText({
    pos_count <- sum(filtered_data()$sentiment == "positive")
    paste0(round((pos_count / nrow(filtered_data())) * 100, 1), "%")
  })
  
  output$total_reach <- renderText({
    format(sum(filtered_data()$followers), big.mark = ",")
  })
  
  # Data table
  output$data_table <- renderTable({
    data <- filtered_data()[, c("platform", "content", "likes", "shares", "comments", "sentiment")]
    data$content <- substr(data$content, 1, 50) # Truncate for display
    data
  })
  
  # Platform summary
  output$platform_summary <- renderTable({
    if(input$platform == "all") {
      summary_data <- aggregate(cbind(likes, shares, comments) ~ platform, 
                               data = sample_data, 
                               FUN = sum)
      summary_data$avg_engagement <- aggregate(engagement_rate ~ platform, 
                                             data = sample_data, 
                                             FUN = mean)$engagement_rate
      summary_data$avg_engagement <- round(summary_data$avg_engagement, 1)
      summary_data
    } else {
      data.frame(message = "Select 'All' to see platform comparison")
    }
  })
  
  # Simple sentiment analysis
  observeEvent(input$analyze, {
    text <- input$sentiment_text
    if(nchar(text) > 0) {
      # Simple keyword-based sentiment
      positive_words <- c("good", "great", "excellent", "amazing", "wonderful", "love", "happy", "thank")
      negative_words <- c("bad", "terrible", "awful", "hate", "angry", "sad", "urgent", "crisis")
      
      words <- tolower(unlist(strsplit(text, "\\W+")))
      pos_count <- sum(words %in% positive_words)
      neg_count <- sum(words %in% negative_words)
      
      if(pos_count > neg_count) {
        sentiment <- "Positive"
        score <- pos_count - neg_count
      } else if(neg_count > pos_count) {
        sentiment <- "Negative" 
        score <- pos_count - neg_count
      } else {
        sentiment <- "Neutral"
        score <- 0
      }
      output$sentiment_result <- renderText({
        paste("Sentiment:", sentiment, "\nScore:", score, "\nPositive words:", pos_count, "\nNegative words:", neg_count)
      })
    }
  })
}

# Run the app
shinyApp(ui = ui, server = server)