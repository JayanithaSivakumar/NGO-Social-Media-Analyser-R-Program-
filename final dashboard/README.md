# NGO Social Media Analytics Dashboard - R Shiny

A comprehensive **R Shiny** analytics platform for NGOs to track social media performance, sentiment analysis, and engagement metrics across multiple platforms.

## 🚀 Quick Start

**Windows:**
```batch
start_dashboard_shiny.bat
```

**R Console:**
```r
source("start_dashboard_shiny.R")
```

**Access:** `http://localhost:3838`

## ✨ R Shiny Features

### 📊 Interactive Dashboard
- **Real-time metrics** with reactive value boxes
- **Interactive charts** powered by Plotly
- **Platform comparison** (Facebook, Twitter, Instagram)
- **Responsive design** with shinydashboard

### 🎭 Sentiment Analysis
- **Real-time text analysis** with R's text processing
- **Interactive trend visualization** with plotly
- **Word cloud visualizations** using wordcloud2
- **Platform-specific tracking** with reactive filtering

### 📈 Engagement Metrics
- **Interactive platform performance** charts
- **Sortable data tables** with DT package
- **Dynamic engagement calculations** using dplyr
- **Cross-platform comparison** visualizations

### 🔍 Advanced Analytics
- **Activity heatmaps** for optimal posting times
- **Campaign performance** radar charts
- **AI-generated insights** with R algorithms
- **Trending hashtag** displays

## 🛠️ Technology Stack

### R Shiny Framework
- **shiny**: Interactive web framework
- **shinydashboard**: Professional dashboard layout
- **shinyWidgets**: Enhanced input controls
- **DT**: Interactive data tables

### Visualization & Analytics
- **plotly**: Interactive charts and graphs
- **ggplot2**: Statistical graphics
- **wordcloud2**: Interactive word clouds
- **dplyr/tidyr**: Data manipulation

### Text Processing
- **tm**: Text mining capabilities
- **stringr**: String processing
- **lubridate**: Date/time handling

## 📦 Installation

### Prerequisites
- **R 4.0+** (required)
- **RStudio** (recommended)

### Setup
```r
# 1. Install packages
source("install_packages.R")

# 2. Start the app
source("start_dashboard_shiny.R")
```

## 📁 Project Structure

```
ngo-analytics-dashboard/
├── app.R                           # Main Shiny application
├── start_dashboard_shiny.R         # Startup script
├── start_dashboard_shiny.bat       # Windows launcher
├── install_packages.R              # Package installer
├── backend/r/analytics.R           # Analytics functions
└── data/sample_social_media_data.csv # Sample data
```

## 📊 Dashboard Sections

### 1. Overview
- Key metrics in interactive value boxes
- Engagement timeline with zoom/pan
- Sentiment distribution pie charts

### 2. Sentiment Analysis  
- Real-time text analysis input
- Interactive sentiment trends
- Positive/negative word clouds

### 3. Engagement Metrics
- Platform-specific performance cards
- Best performing posts table
- Interactive engagement charts

### 4. Trends & Insights
- Trending hashtags display
- Activity heatmaps
- AI-generated insights

### 5. Data Upload
- File input widget for CSV/JSON
- Real-time processing
- Upload status feedback

## 🔧 Customization

### Themes
```r
# Edit in app.R
my_theme <- create_theme(
  adminlte_color(
    light_blue = "#667eea",
    green = "#10b981"
  )
)
```

### Adding Charts
```r
# New visualization
output$my_chart <- renderPlotly({
  ggplot(data, aes(x, y)) + 
    geom_line() %>% 
    ggplotly()
})
```

### Custom Analytics
```r
# Extend backend/r/analytics.R
my_analysis <- function(data) {
  # Your analysis here
}
```

## 📈 Interactive Features

- **Hover Effects**: Detailed tooltips on charts
- **Zoom & Pan**: Plotly chart interactions
- **Reactive Updates**: Real-time data processing
- **Sortable Tables**: DT package functionality
- **Dynamic Filtering**: Time range and platform filters

## 🚀 Deployment

### Local Network
```r
# Access from other devices
options(shiny.host = "0.0.0.0")
```

### Cloud Deployment
- **shinyapps.io**: RStudio's hosting service
- **RStudio Connect**: Enterprise deployment
- **Shiny Server**: Open source server

## 🔍 Troubleshooting

### Common Issues

**Package Installation:**
```r
install.packages(c("shiny", "shinydashboard", "plotly"))
```

**Port Issues:**
```r
options(shiny.port = 8080)  # Use different port
```

**Memory Issues:**
```r
memory.limit(size = 8000)  # Increase limit (Windows)
```

## 📚 Resources

- **Shiny Documentation**: https://shiny.rstudio.com/
- **shinydashboard Guide**: https://rstudio.github.io/shinydashboard/
- **Plotly for R**: https://plotly.com/r/
- **DT Package**: https://rstudio.github.io/DT/

## 🎯 Development Workflow

1. **Setup**: Install R and required packages
2. **Develop**: Modify `app.R` for UI/server changes
3. **Test**: Run locally with `shiny::runApp()`
4. **Deploy**: Push to shinyapps.io or server
5. **Monitor**: Check performance and user feedback

## 📊 Sample Data Format

```csv
id,platform,content,timestamp,likes,shares,comments,followers,sentiment,sentiment_score
1,Facebook,Great community support!,2024-01-01 10:30:00,245,89,34,15000,positive,0.8
2,Twitter,Thank you donors!,2024-01-01 14:15:00,178,156,23,8500,positive,0.7
```

## 🤝 Contributing

1. Fork the repository
2. Create feature branch: `git checkout -b feature-name`
3. Make changes and test with `shiny::runApp()`
4. Submit pull request with description

## 📄 License

MIT License - see LICENSE file for details.

## 🆘 Support

- **Issues**: Create GitHub issues for bugs
- **Documentation**: Check R help with `?shiny`
- **Community**: RStudio Community forums
- **Stack Overflow**: Tag questions with `r` and `shiny`

---

**🎉 Experience the power of R Shiny for NGO social media analytics!**

*Interactive dashboards, real-time analysis, and statistical computing in one unified platform.*

## 🎯 Project Overview

This dashboard provides NGOs with powerful insights into their social media performance through:

- **Text Analytics**: Advanced NLP preprocessing and sentiment classification
- **Real-time Analysis**: Live sentiment analysis of social media content
- **Interactive Visualizations**: Dynamic charts and graphs for data exploration
- **Multi-platform Support**: Analysis across Facebook, Twitter, Instagram, and LinkedIn
- **Performance Tracking**: Engagement metrics and trend analysis

## 🏗️ Architecture

### Frontend
- **HTML5 & CSS3**: Modern responsive design
- **JavaScript (ES6+)**: Interactive dashboard functionality
- **Chart.js & D3.js**: Advanced data visualizations
- **Responsive Design**: Mobile-friendly interface

### Backend
- **Python (Flask)**: Data processing and NLP analysis
- **R**: Advanced statistical analysis and publication-ready visualizations
- **RESTful APIs**: Communication between frontend and backends

## 🚀 Features

### 📊 Dashboard Overview
- Key performance indicators (KPIs)
- Real-time metrics display
- Trend analysis with time filtering
- Multi-platform engagement comparison

### 🔍 Sentiment Analysis
- Real-time text sentiment classification
- NLTK VADER sentiment analyzer
- TextBlob integration as fallback
- Rule-based analysis for reliability
- Keyword extraction and highlighting

### 📈 Engagement Metrics
- Platform-specific engagement rates
- Top-performing posts identification
- Engagement timeline visualization
- Activity heatmaps by time and day

### 📋 Data Management
- File upload support (CSV, JSON, Excel)
- Drag-and-drop interface
- API connections for major social platforms
- Data validation and preprocessing

### 🎨 Modern UI/UX Design
- **Elegant Typography**: Professional font hierarchy with Inter typeface
- **Sophisticated Color Palette**: Cohesive gradient backgrounds and branded colors
- **Card-based Layout**: Clean, elevated components with subtle shadows
- **Responsive Grid System**: Adaptive layouts for all screen sizes
- **Smooth Animations**: Subtle hover effects and page transitions
- **Interactive Elements**: Enhanced buttons, progress indicators, and loading states
- **Visual Hierarchy**: Clear content organization with proper spacing
- **Accessibility**: WCAG compliant with proper contrast ratios
- Data validation and preprocessing
- Sample data for testing

### 🎨 Advanced Visualizations (R)
- Publication-ready statistical charts
- Word cloud generation
- Correlation analysis
- Custom ggplot2 themes

## 📦 Installation & Setup

### Prerequisites
- Python 3.8+
- R 4.0+
- Node.js (optional, for development)

### Python Backend Setup

1. **Navigate to Python backend directory:**
   ```bash
   cd backend/python
   ```

2. **Create virtual environment:**
   ```bash
   python -m venv venv
   source venv/bin/activate  # On Windows: venv\Scripts\activate
   ```

3. **Install dependencies:**
   ```bash
   pip install -r requirements.txt
   ```

4. **Download NLTK data:**
   ```python
   import nltk
   nltk.download('vader_lexicon')
   nltk.download('punkt')
   nltk.download('stopwords')
   ```

5. **Run Python server:**
   ```bash
   python app.py
   ```
   Server will start at `http://localhost:5000`

### R Backend Setup

1. **Navigate to R backend directory:**
   ```bash
   cd backend/r
   ```

2. **Install required packages:**
   ```r
   Rscript install_packages.R
   ```

3. **Start R analytics server:**
   ```r
   Rscript analytics.R
   ```

### Frontend Setup

1. **Open the dashboard:**
   - Navigate to `http://localhost:5000` in your web browser
   - Or open `frontend/index.html` directly

## 🛠️ Usage Guide

### 1. Dashboard Navigation
- **Overview**: Main dashboard with key metrics
- **Sentiment Analysis**: Real-time text analysis
- **Engagement Metrics**: Platform performance comparison
- **Trends & Insights**: Advanced analytics and AI insights
- **Data Upload**: File management and data import

### 2. Uploading Data
1. Go to "Data Upload" section
2. Drag and drop CSV/JSON files or click to browse
3. Supported columns:
   - `content/text`: Social media post content
   - `platform`: Social media platform
   - `timestamp/date`: Post timestamp
   - `likes`, `shares`, `comments`: Engagement metrics

### 3. Sentiment Analysis
1. Enter text in the analysis box
2. Click "Analyze Sentiment"
3. View sentiment score, confidence, and detailed analysis
4. Batch analysis available for uploaded data

### 4. Visualizations
- **Engagement Timeline**: Track engagement over time
- **Sentiment Trends**: Monitor sentiment changes
- **Platform Comparison**: Compare performance across platforms
- **Word Clouds**: Visualize key terms by sentiment

## 📋 Sample Data

Sample data is provided in `/data/sample_social_media_data.csv` with 30 realistic NGO social media posts including:
- Multi-platform content (Facebook, Twitter, Instagram, LinkedIn)
- Varied sentiment (positive, neutral, negative)
- Engagement metrics
- Timestamps for trend analysis

## 🔧 API Endpoints

### Python Backend (Port 5000)
- `GET /api/metrics`: Dashboard metrics
- `POST /api/sentiment/analyze`: Real-time sentiment analysis
- `GET /api/sentiment`: Sentiment trends data
- `GET /api/engagement`: Engagement metrics
- `POST /api/upload`: File upload processing

### Frontend Routes
- `/`: Main dashboard
- `/api/*`: Backend API calls

## 🎨 Customization

### Adding New Visualizations
1. **Python**: Add new endpoints in `backend/python/app.py`
2. **JavaScript**: Add chart functions in `frontend/js/charts.js`
3. **R**: Add analysis functions in `backend/r/analytics.R`

### Styling Modifications
- Edit `frontend/css/styles.css` for design changes
- Modify color schemes in CSS variables
- Responsive breakpoints already configured

### Data Schema Extensions
- Modify column mapping in `backend/python/app.py`
- Update data validation rules
- Add new metric calculations

## 🧪 Testing

### Test Data Upload
1. Use provided `sample_social_media_data.csv`
2. Upload via dashboard interface
3. Verify data processing and visualization

### API Testing
```bash
# Test sentiment analysis
curl -X POST http://localhost:5000/api/sentiment/analyze \
  -H "Content-Type: application/json" \
  -d '{"text": "Our volunteers are making amazing impact in the community!"}'
```

## 🔍 Troubleshooting

### Common Issues

1. **NLTK Download Errors**
   ```python
   import ssl
   ssl._create_default_https_context = ssl._create_unverified_context
   nltk.download('vader_lexicon')
   ```

2. **Port Conflicts**
   - Python: Change port in `app.py`
   - R: Modify port in `analytics.R`

3. **File Upload Issues**
   - Check file permissions in `/data` directory
   - Verify file format matches supported types

4. **Missing Dependencies**
   ```bash
   pip install --upgrade -r requirements.txt
   ```

## 📊 Performance Optimization

### Frontend
- Images and assets optimized for web
- Lazy loading for large datasets
- Chart.js performance mode enabled

### Backend
- Database connection pooling (when database is used)
- Caching for frequent API calls
- Batch processing for large datasets

### R Analytics
- Efficient data processing with dplyr
- Memory management for large datasets
- Plotly for interactive web-compatible charts

## 🤝 Contributing

1. Fork the repository
2. Create feature branch (`git checkout -b feature/AmazingFeature`)
3. Commit changes (`git commit -m 'Add some AmazingFeature'`)
4. Push to branch (`git push origin feature/AmazingFeature`)
5. Open Pull Request

## 📝 License

This project is licensed under the MIT License - see the LICENSE file for details.

## 🙏 Acknowledgments

- **NLTK Team**: Natural Language Toolkit
- **TextBlob**: Simplified text processing
- **Chart.js**: Beautiful charts for web
- **R Community**: Statistical computing excellence
- **Flask**: Micro web framework

## 📞 Support

For support and questions:
- Create an issue in the repository
- Check the troubleshooting section
- Review the API documentation

---

**Built with ❤️ for NGOs making a difference in the world.**#   N G O - S o c i a l - M e d i a - A n a l y s e r - R - P r o g r a m -  
 