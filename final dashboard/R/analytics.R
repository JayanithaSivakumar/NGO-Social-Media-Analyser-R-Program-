# NGO Social Media Analytics - R Backend
# Advanced data visualization and statistical analysis server

library(plotly)
library(ggplot2)
library(dplyr)
library(lubridate)
library(wordcloud)
library(RColorBrewer)
library(jsonlite)
library(stringr)
library(tm)
library(SnowballC)
library(viridis)

# NGO Analytics R Server
# Provides advanced visualizations and statistical analysis

# Configuration
options(shiny.port = 8080)
options(shiny.host = "0.0.0.0")

# Data Processing Functions
process_social_media_data <- function(data_file = NULL, data_json = NULL) {
  if (!is.null(data_file) && file.exists(data_file)) {
    # Read from file
    if (grepl("\\.csv$", data_file, ignore.case = TRUE)) {
      data <- read.csv(data_file, stringsAsFactors = FALSE)
    } else if (grepl("\\.json$", data_file, ignore.case = TRUE)) {
      data <- fromJSON(data_file)
    } else {
      stop("Unsupported file format")
    }
  } else if (!is.null(data_json)) {
    # Parse JSON data
    data <- fromJSON(data_json)
  } else {
    # Generate sample data
    data <- generate_sample_data()
  }
  
  # Standardize column names
  data <- standardize_columns(data)
  
  # Clean and process data
  data <- clean_data(data)
  
  return(data)
}

standardize_columns <- function(data) {
  # Column name mappings
  name_mappings <- list(
    "text" = "content",
    "post_text" = "content",
    "message" = "content",
    "created_at" = "timestamp",
    "post_date" = "timestamp",
    "date_created" = "timestamp",
    "likes_count" = "likes",
    "like_count" = "likes",
    "shares_count" = "shares",
    "share_count" = "shares",
    "retweets" = "shares",
    "comments_count" = "comments",
    "comment_count" = "comments"
  )
  
  # Apply mappings
  names(data) <- sapply(names(data), function(x) {
    mapping <- name_mappings[[tolower(x)]]
    if (!is.null(mapping)) mapping else x
  })
  
  return(data)
}

clean_data <- function(data) {
  # Convert timestamp if exists
  if ("timestamp" %in% names(data)) {
    data$timestamp <- as.POSIXct(data$timestamp, origin = "1970-01-01")
    data$date <- as.Date(data$timestamp)
    data$hour <- hour(data$timestamp)
    data$day_of_week <- wday(data$timestamp, label = TRUE)
  }
  
  # Calculate engagement metrics if possible
  engagement_cols <- c("likes", "shares", "comments")
  available_cols <- engagement_cols[engagement_cols %in% names(data)]
  
  if (length(available_cols) > 0) {
    data$total_engagement <- rowSums(data[available_cols], na.rm = TRUE)
    
    # Calculate engagement rate if follower data available
    if ("followers" %in% names(data)) {
      data$engagement_rate <- (data$total_engagement / data$followers) * 100
    } else {
      data$engagement_rate <- (data$total_engagement / max(data$total_engagement, na.rm = TRUE)) * 100
    }
  }
  
  # Clean content for text analysis
  if ("content" %in% names(data)) {
    data$cleaned_content <- clean_text(data$content)
    data$word_count <- str_count(data$content, "\\S+")
  }
  
  return(data)
}

clean_text <- function(texts) {
  # Remove URLs, mentions, and special characters
  texts <- gsub("http\\S+|www\\S+|@\\w+", "", texts)
  texts <- gsub("[^[:alnum:][:space:]]", "", texts)
  texts <- tolower(texts)
  texts <- trimws(texts)
  return(texts)
}

generate_sample_data <- function(n = 1000) {
  set.seed(42)
  
  platforms <- c("Facebook", "Twitter", "Instagram", "LinkedIn")
  sentiments <- c("positive", "neutral", "negative")
  
  # Generate sample content
  positive_content <- c(
    "Amazing work by our volunteers! #CommunitySupport",
    "Thank you to all our donors for making this possible!",
    "Great success with our clean water initiative 💧",
    "Education program reaching 500 children this month",
    "Wonderful community response to our food drive"
  )
  
  neutral_content <- c(
    "Monthly update on our programs",
    "New volunteer training session scheduled",
    "Partnership announcement with local organization",
    "Program statistics for this quarter",
    "Information about our upcoming events"
  )
  
  negative_content <- c(
    "Urgent help needed for disaster relief",
    "Facing challenges in remote area access",
    "Critical shortage of medical supplies",
    "Emergency response team needed",
    "Urgent funding required for crisis support"
  )
  
  data <- data.frame(
    id = 1:n,
    platform = sample(platforms, n, replace = TRUE, prob = c(0.3, 0.25, 0.3, 0.15)),
    content = c(
      sample(positive_content, n * 0.4, replace = TRUE),
      sample(neutral_content, n * 0.4, replace = TRUE),
      sample(negative_content, n * 0.2, replace = TRUE)
    ),
    sentiment = c(
      rep("positive", n * 0.4),
      rep("neutral", n * 0.4),
      rep("negative", n * 0.2)
    ),
    sentiment_score = c(
      runif(n * 0.4, 0.1, 1),
      runif(n * 0.4, -0.1, 0.1),
      runif(n * 0.2, -1, -0.1)
    ),
    timestamp = seq.POSIXt(
      from = as.POSIXct("2024-01-01"),
      to = as.POSIXct("2024-01-31"),
      length.out = n
    ),
    likes = rpois(n, lambda = 50),
    shares = rpois(n, lambda = 15),
    comments = rpois(n, lambda = 8),
    followers = sample(5000:50000, n, replace = TRUE),
    stringsAsFactors = FALSE
  )
  
  # Calculate derived metrics
  data$total_engagement <- data$likes + data$shares + data$comments
  data$engagement_rate <- (data$total_engagement / data$followers) * 100
  return(data)
}

# Visualization Functions
create_sentiment_timeline <- function(data) {
  if (!"date" %in% names(data) || !"sentiment" %in% names(data)) {
    return(NULL)
  }
  sentiment_daily <- data %>%
    group_by(date, sentiment) %>%
    summarise(count = n(), .groups = "drop") %>%
    group_by(date) %>%
    mutate(percentage = count / sum(count) * 100)
  p <- ggplot(sentiment_daily, aes(x = date, y = percentage, fill = sentiment)) + # nolint: line_length_linter.
    geom_area(alpha = 0.7) +
    scale_fill_manual(values = c("positive" = "#10b981", "neutral" = "#f59e0b", "negative" = "#ef4444")) + # nolint
    labs(
      title = "Sentiment Trends Over Time",
      x = "Date",
      y = "Percentage (%)",
      fill = "Sentiment"
    ) +
    theme_minimal() +
    theme(
      plot.title = element_text(size = 16, face = "bold"),
      legend.position = "bottom"
    )
  
  ggplotly(p)
}

create_platform_comparison <- function(data) {
  if (!"platform" %in% names(data) || !"engagement_rate" %in% names(data)) {
    return(NULL)
  }
  
  platform_stats <- data %>%
    dplyr::group_by(.data$platform) %>%
    dplyr::summarise(
      avg_engagement = mean(.data$engagement_rate, na.rm = TRUE),
      total_posts = n(),
      avg_sentiment = mean(.data$sentiment_score, na.rm = TRUE),
      .groups = "drop"
    )
    p <- ggplot(platform_stats, aes(x = reorder(platform, avg_engagement))) +
    geom_col(aes(y = avg_engagement), fill = "#667eea", alpha = 0.8) +
    geom_text(aes(y = avg_engagement, label = paste0(round(avg_engagement, 1), "%")),  # nolint: line_length_linter.
              hjust = -0.1) +
    coord_flip() +
    labs(
      title = "Average Engagement Rate by Platform",
      x = "Platform",
      y = "Engagement Rate (%)"
    ) +
    theme_minimal() +
    theme(plot.title = element_text(size = 16, face = "bold"))
  
  ggplotly(p)
}

create_engagement_heatmap <- function(data) {
  if (!"hour" %in% names(data)) {
    return(NULL)
  }
  
  # Aggregate data by hour for peak activity analysis
  hourly_activity <- data %>%
    group_by(hour) %>%
    summarise(
      post_count = n(),
      avg_engagement = mean(engagement_rate, na.rm = TRUE),
      total_likes = sum(likes, na.rm = TRUE),
      total_shares = sum(shares, na.rm = TRUE),
      activity_score = post_count * avg_engagement,
      .groups = "drop"
    ) %>%
    arrange(hour)
  
  # Create elegant bar chart with gradient colors
  p <- ggplot(hourly_activity, aes(x = factor(hour), y = activity_score)) +
    geom_col(
      aes(fill = activity_score), 
      alpha = 0.8,
      width = 0.7
    ) +
    scale_fill_gradient2(
      low = "#a8b3d9", 
      mid = "#7dd3c7", 
      high = "#f4d03f",
      midpoint = median(hourly_activity$activity_score),
      name = "Activity\nScore"
    ) +
    scale_x_discrete(
      breaks = seq(0, 23, 2),
      labels = paste0(seq(0, 23, 2), ":00")
    ) +
    labs(
      title = "",
      x = "Hour of Day",
      y = "Activity Score (Posts × Engagement)"
    ) +
    theme_minimal() +
    theme(
      plot.title = element_blank(),
      axis.text.x = element_text(angle = 45, hjust = 1, size = 10),
      axis.text.y = element_text(size = 10),
      axis.title = element_text(size = 11),
      legend.position = "none",
      panel.grid.minor = element_blank(),
      panel.grid.major.x = element_blank()
    )
  
  ggplotly(p, tooltip = c("x", "y"))
}

create_word_cloud <- function(data, sentiment_filter = "all") {
  if (!"content" %in% names(data)) {
    return(NULL)
  }
  
  # Filter by sentiment if specified
  if (sentiment_filter != "all" && "sentiment" %in% names(data)) {
    data <- data[data$sentiment == sentiment_filter, ]
  }
  
  # Prepare text
  text <- paste(data$content, collapse = " ")
  
  # Create corpus
  docs <- Corpus(VectorSource(text))
  docs <- tm_map(docs, content_transformer(tolower))
  docs <- tm_map(docs, removePunctuation)
  docs <- tm_map(docs, removeNumbers)
  docs <- tm_map(docs, removeWords, stopwords("english"))
  docs <- tm_map(docs, removeWords, c("ngo", "organization", "will", "can", "get"))
  docs <- tm_map(docs, stripWhitespace)
  
  # Create term matrix
  dtm <- TermDocumentMatrix(docs)
  matrix <- as.matrix(dtm)
  words <- sort(rowSums(matrix), decreasing = TRUE)
  df <- data.frame(word = names(words), freq = words)
  
  # Generate word cloud
  if (nrow(df) > 0) {
    wordcloud(
      words = df$word,
      freq = df$freq,
      min.freq = 2,
      max.words = 50,
      random.order = FALSE,
      rot.per = 0.35,
      colors = brewer.pal(8, "Dark2")
    )
  }
}

create_sentiment_distribution <- function(data) {
  if (!"sentiment" %in% names(data)) {
    return(NULL)
  }
  
  sentiment_counts <- data %>%
    count(sentiment) %>%
    mutate(percentage = n / sum(n) * 100)
  
  colors <- c("positive" = "#10b981", "neutral" = "#f59e0b", "negative" = "#ef4444")
  
  p <- ggplot(sentiment_counts, aes(x = "", y = percentage, fill = sentiment)) +
    geom_bar(stat = "identity", width = 1) +
    coord_polar("y", start = 0) +
    scale_fill_manual(values = colors) +
    labs(title = "Sentiment Distribution", fill = "Sentiment") +
    theme_void() +
    theme(plot.title = element_text(size = 16, face = "bold", hjust = 0.5))
  
  ggplotly(p)
}

# Performance Analytics
calculate_performance_metrics <- function(data) {
  if (nrow(data) == 0) {
    return(list())
  }
  
  metrics <- list()
  
  # Basic metrics
  metrics$total_posts <- nrow(data)
  metrics$avg_engagement <- mean(data$engagement_rate, na.rm = TRUE)
  metrics$total_reach <- sum(data$followers, na.rm = TRUE)
  
  # Sentiment metrics
  if ("sentiment" %in% names(data)) {
    sentiment_dist <- table(data$sentiment)
    metrics$sentiment_distribution <- as.list(prop.table(sentiment_dist) * 100)
    metrics$positive_sentiment_pct <- sentiment_dist["positive"] / sum(sentiment_dist) * 100
  }
  
  # Platform metrics
  if ("platform" %in% names(data)) {
    platform_performance <- data %>%
      group_by(platform) %>%
      summarise(
        posts = n(),
        avg_engagement = mean(engagement_rate, na.rm = TRUE),
        .groups = "drop"
      )
    metrics$platform_performance <- as.list(platform_performance)
  }
  
  # Time-based metrics
  if ("date" %in% names(data)) {
    metrics$date_range <- list(
      start = min(data$date, na.rm = TRUE),
      end = max(data$date, na.rm = TRUE)
    )
    
    daily_posts <- data %>%
      group_by(date) %>%
      summarise(posts = n(), .groups = "drop")
    metrics$avg_daily_posts <- mean(daily_posts$posts)
  }
  
  return(metrics)
}

# API endpoint functions for integration with Python backend
export_visualization <- function(data, chart_type, params = list()) {
  chart <- switch(chart_type,
    "sentiment_timeline" = create_sentiment_timeline(data),
    "platform_comparison" = create_platform_comparison(data),
    "engagement_heatmap" = create_engagement_heatmap(data),
    "sentiment_distribution" = create_sentiment_distribution(data)
  )
  
  if (!is.null(chart)) {
    # Convert to JSON for API response
    return(plotly_json(chart))
  }
  
  return(NULL)
}

# Main analysis function
analyze_social_media_data <- function(data_source = NULL, analysis_type = "full") {
  # Load and process data
  data <- process_social_media_data(data_file = data_source)
  
  # Calculate metrics
  metrics <- calculate_performance_metrics(data)
  
  # Generate insights
  insights <- generate_insights(data)
  
  # Create visualizations based on analysis type
  visualizations <- list()
  
  if (analysis_type %in% c("full", "sentiment")) {
    visualizations$sentiment_timeline <- create_sentiment_timeline(data)
    visualizations$sentiment_distribution <- create_sentiment_distribution(data)
  }
  
  if (analysis_type %in% c("full", "engagement")) {
    visualizations$platform_comparison <- create_platform_comparison(data)
    visualizations$engagement_heatmap <- create_engagement_heatmap(data)
  }
  
  return(list(
    metrics = metrics,
    insights = insights,
    visualizations = visualizations,
    data_summary = list(
      rows = nrow(data),
      columns = ncol(data),
      date_range = if ("date" %in% names(data)) range(data$date, na.rm = TRUE) else NULL
    )
  ))
}

generate_insights <- function(data) {
  insights <- character()
  
  # Engagement insights
  if ("engagement_rate" %in% names(data)) {
    avg_engagement <- mean(data$engagement_rate, na.rm = TRUE)
    
    if (avg_engagement > 5) {
      insights <- c(insights, paste("Excellent engagement performance with", 
                                   round(avg_engagement, 1), "% average engagement rate"))
    } else if (avg_engagement < 2) {
      insights <- c(insights, paste("Consider improving content strategy - engagement rate is", 
                                   round(avg_engagement, 1), "%"))
    }
  }
  
  # Sentiment insights
  if ("sentiment" %in% names(data)) {
    sentiment_counts <- table(data$sentiment)
    positive_pct <- sentiment_counts["positive"] / sum(sentiment_counts) * 100
    
    if (positive_pct > 70) {
      insights <- c(insights, paste("Strong positive sentiment at", 
                                   round(positive_pct, 1), "% of posts"))
    } else if (positive_pct < 40) {
      insights <- c(insights, paste("Consider reviewing messaging - only", 
                                   round(positive_pct, 1), "% positive sentiment"))
    }
  }
  
  # Platform insights
  if ("platform" %in% names(data) && "engagement_rate" %in% names(data)) {
    platform_engagement <- data %>%
      group_by(platform) %>%
      summarise(avg_engagement = mean(engagement_rate, na.rm = TRUE), .groups = "drop")
    
    best_platform <- platform_engagement$platform[which.max(platform_engagement$avg_engagement)]
    insights <- c(insights, paste(best_platform, "shows the highest engagement rates"))
  }
  
  return(insights)
}

# Export functions for Python integration
if (!interactive()) {
  # Command line interface for batch processing
  args <- commandArgs(trailingOnly = TRUE)
  
  if (length(args) > 0) {
    data_file <- args[1]
    analysis_type <- ifelse(length(args) > 1, args[2], "full")
    output_file <- ifelse(length(args) > 2, args[3], "analysis_results.json")
    
    # Perform analysis
    results <- analyze_social_media_data(data_file, analysis_type)
    
    # Save results
    write_json(results, output_file, pretty = TRUE)
    cat("Analysis complete. Results saved to:", output_file, "\n")
  }
}

# Print startup message
cat("NGO Social Media Analytics - R Backend\n")
cat("Advanced visualization and statistical analysis server\n")
cat("Available functions:\n")
cat("- analyze_social_media_data(data_source, analysis_type)\n")
cat("- create_sentiment_timeline(data)\n")
cat("- create_platform_comparison(data)\n")
cat("- create_engagement_heatmap(data)\n")
cat("- create_word_cloud(data, sentiment_filter)\n")
cat("\nServer ready for analysis!\n")