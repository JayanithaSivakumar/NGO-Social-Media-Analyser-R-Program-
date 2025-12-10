# NGO Social Media Analytics - Python Backend
# Main Flask application with NLP and sentiment analysis capabilities

from flask import Flask, request, jsonify, render_template, send_from_directory
from flask_cors import CORS
import pandas as pd
import numpy as np
import json
import os
from datetime import datetime, timedelta
import logging
from werkzeug.utils import secure_filename

# NLP and sentiment analysis imports
try:
    import nltk
    from nltk.sentiment import SentimentIntensityAnalyzer
    from nltk.corpus import stopwords
    from nltk.tokenize import word_tokenize, sent_tokenize
    from nltk.stem import PorterStemmer
    import re
    NLTK_AVAILABLE = True
except ImportError:
    NLTK_AVAILABLE = False
    print("NLTK not available. Install with: pip install nltk")

try:
    from textblob import TextBlob
    TEXTBLOB_AVAILABLE = True
except ImportError:
    TEXTBLOB_AVAILABLE = False
    print("TextBlob not available. Install with: pip install textblob")

try:
    import pandas as pd
    import matplotlib
    matplotlib.use('Agg')  # Use non-interactive backend
    import matplotlib.pyplot as plt
    import seaborn as sns
    PANDAS_AVAILABLE = True
except ImportError:
    PANDAS_AVAILABLE = False
    print("Pandas/Matplotlib not available. Install with: pip install pandas matplotlib seaborn")

# Initialize Flask app
app = Flask(__name__)
app.config['SECRET_KEY'] = 'ngo-analytics-secret-key'
app.config['MAX_CONTENT_LENGTH'] = 16 * 1024 * 1024  # 16MB max file size
app.config['UPLOAD_FOLDER'] = os.path.join(os.path.dirname(__file__), '../../data')

# Enable CORS for frontend communication
CORS(app)

# Setup logging
logging.basicConfig(level=logging.INFO)
logger = logging.getLogger(__name__)

class NGOTextAnalyzer:
    """
    Advanced text analyzer for NGO social media content with sentiment analysis,
    keyword extraction, and engagement prediction capabilities.
    """
    
    def __init__(self):
        self.sia = None
        self.stemmer = PorterStemmer() if NLTK_AVAILABLE else None
        self.stop_words = set()
        self.setup_nltk_components()
        
    def setup_nltk_components(self):
        """Initialize NLTK components if available"""
        if NLTK_AVAILABLE:
            try:
                # Download required NLTK data
                nltk.download('vader_lexicon', quiet=True)
                nltk.download('punkt', quiet=True)
                nltk.download('stopwords', quiet=True)
                
                self.sia = SentimentIntensityAnalyzer()
                self.stop_words = set(stopwords.words('english'))
                logger.info("NLTK components initialized successfully")
            except Exception as e:
                logger.error(f"Error initializing NLTK: {e}")
                NLTK_AVAILABLE = False
    
    def clean_text(self, text):
        """Clean and preprocess text data"""
        if not isinstance(text, str):
            return ""
            
        # Convert to lowercase
        text = text.lower()
        
        # Remove URLs
        text = re.sub(r'http\S+|www\S+|https\S+', '', text, flags=re.MULTILINE)
        
        # Remove mentions and hashtags for sentiment analysis (but keep for keyword extraction)
        text_for_sentiment = re.sub(r'@\w+|#\w+', '', text)
        
        # Remove special characters and digits
        text_for_sentiment = re.sub(r'[^a-zA-Z\s]', '', text_for_sentiment)
        
        # Remove extra whitespace
        text_for_sentiment = ' '.join(text_for_sentiment.split())
        
        return text_for_sentiment.strip()
    
    def analyze_sentiment_nltk(self, text):
        """Analyze sentiment using NLTK's VADER analyzer"""
        if not self.sia or not text:
            return None
            
        cleaned_text = self.clean_text(text)
        scores = self.sia.polarity_scores(cleaned_text)
        
        # Determine overall sentiment
        compound = scores['compound']
        if compound >= 0.05:
            sentiment = 'positive'
        elif compound <= -0.05:
            sentiment = 'negative'
        else:
            sentiment = 'neutral'
            
        return {
            'sentiment': sentiment,
            'score': compound,
            'confidence': abs(compound),
            'detailed_scores': scores,
            'method': 'nltk_vader'
        }
    
    def analyze_sentiment_textblob(self, text):
        """Analyze sentiment using TextBlob"""
        if not TEXTBLOB_AVAILABLE or not text:
            return None
            
        cleaned_text = self.clean_text(text)
        blob = TextBlob(cleaned_text)
        
        polarity = blob.sentiment.polarity
        subjectivity = blob.sentiment.subjectivity
        
        # Determine sentiment category
        if polarity > 0.1:
            sentiment = 'positive'
        elif polarity < -0.1:
            sentiment = 'negative'
        else:
            sentiment = 'neutral'
            
        return {
            'sentiment': sentiment,
            'score': polarity,
            'confidence': subjectivity,
            'method': 'textblob'
        }
    
    def analyze_sentiment(self, text):
        """Main sentiment analysis function with fallback methods"""
        if not text or not isinstance(text, str):
            return self.get_neutral_sentiment()
        
        # Try NLTK first
        nltk_result = self.analyze_sentiment_nltk(text)
        if nltk_result:
            # Add keyword analysis
            nltk_result['keywords'] = self.extract_sentiment_keywords(text)
            return nltk_result
        
        # Fallback to TextBlob
        textblob_result = self.analyze_sentiment_textblob(text)
        if textblob_result:
            textblob_result['keywords'] = self.extract_sentiment_keywords(text)
            return textblob_result
        
        # Final fallback to rule-based analysis
        return self.rule_based_sentiment(text)
    
    def rule_based_sentiment(self, text):
        """Simple rule-based sentiment analysis as fallback"""
        positive_words = {
            'good', 'great', 'excellent', 'amazing', 'wonderful', 'fantastic',
            'awesome', 'brilliant', 'outstanding', 'perfect', 'love', 'like',
            'happy', 'joy', 'pleased', 'satisfied', 'grateful', 'thankful',
            'appreciate', 'help', 'support', 'care', 'kindness', 'generous',
            'hope', 'inspiring', 'positive', 'success', 'achievement', 'impact',
            'change', 'community', 'together', 'unity', 'volunteer', 'donate'
        }
        
        negative_words = {
            'bad', 'terrible', 'awful', 'horrible', 'disappointing', 'sad',
            'angry', 'frustrated', 'upset', 'hate', 'dislike', 'problem',
            'issue', 'concern', 'worry', 'fear', 'difficult', 'hard',
            'struggle', 'fail', 'failure', 'wrong', 'broken', 'poor',
            'slow', 'limited', 'insufficient', 'lacking', 'inadequate',
            'crisis', 'emergency', 'urgent', 'critical'
        }
        
        cleaned_text = self.clean_text(text)
        words = set(cleaned_text.split())
        
        positive_score = len(words.intersection(positive_words))
        negative_score = len(words.intersection(negative_words))
        
        total_score = positive_score - negative_score
        word_count = len(words) if words else 1
        normalized_score = total_score / max(1, word_count / 10)
        
        if normalized_score > 0.1:
            sentiment = 'positive'
        elif normalized_score < -0.1:
            sentiment = 'negative'
        else:
            sentiment = 'neutral'
            
        return {
            'sentiment': sentiment,
            'score': max(-1, min(1, normalized_score)),
            'confidence': min(0.8, abs(normalized_score) + 0.3),
            'analysis': {
                'positive_words': positive_score,
                'negative_words': negative_score,
                'total_words': len(words),
                'method': 'rule_based'
            },
            'method': 'rule_based'
        }
    
    def extract_sentiment_keywords(self, text):
        """Extract keywords that contributed to sentiment"""
        if not text:
            return []
            
        # Extract hashtags and mentions
        hashtags = re.findall(r'#(\w+)', text)
        mentions = re.findall(r'@(\w+)', text)
        
        keywords = []
        
        # Add hashtags as keywords
        for hashtag in hashtags[:5]:  # Limit to top 5
            keywords.append({
                'word': f'#{hashtag}',
                'sentiment': 'neutral',
                'type': 'hashtag'
            })
        
        return keywords
    
    def get_neutral_sentiment(self):
        """Return neutral sentiment result"""
        return {
            'sentiment': 'neutral',
            'score': 0.0,
            'confidence': 0.5,
            'method': 'default'
        }
    
    def analyze_batch(self, texts):
        """Analyze sentiment for multiple texts"""
        results = []
        for text in texts:
            result = self.analyze_sentiment(text)
            results.append(result)
        return results
    
    def extract_insights(self, df):
        """Extract insights from social media data"""
        insights = []
        
        if df.empty:
            return insights
        
        # Sentiment distribution insight
        if 'sentiment' in df.columns:
            sentiment_counts = df['sentiment'].value_counts()
            positive_pct = sentiment_counts.get('positive', 0) / len(df) * 100
            
            if positive_pct > 70:
                insights.append(f"Excellent sentiment performance with {positive_pct:.1f}% positive posts")
            elif positive_pct < 40:
                insights.append(f"Consider reviewing content strategy - only {positive_pct:.1f}% positive sentiment")
        
        # Engagement insights
        if 'engagement_rate' in df.columns:
            avg_engagement = df['engagement_rate'].mean()
            insights.append(f"Average engagement rate: {avg_engagement:.1f}%")
        
        # Platform insights
        if 'platform' in df.columns:
            platform_engagement = df.groupby('platform')['engagement_rate'].mean() if 'engagement_rate' in df.columns else None
            if platform_engagement is not None:
                best_platform = platform_engagement.idxmax()
                insights.append(f"{best_platform} shows highest average engagement")
        
        return insights

class DataProcessor:
    """Handle data processing and analysis for uploaded files"""
    
    def __init__(self):
        self.analyzer = NGOTextAnalyzer()
    
    def process_uploaded_file(self, file_path, file_type):
        """Process uploaded social media data file"""
        try:
            if file_type == 'csv':
                df = pd.read_csv(file_path)
            elif file_type == 'json':
                df = pd.read_json(file_path)
            elif file_type == 'excel':
                df = pd.read_excel(file_path)
            else:
                raise ValueError(f"Unsupported file type: {file_type}")
            
            # Detect and standardize column names
            df = self.standardize_columns(df)
            
            # Process text content for sentiment analysis
            if 'content' in df.columns:
                sentiment_results = []
                for _, row in df.iterrows():
                    result = self.analyzer.analyze_sentiment(row['content'])
                    sentiment_results.append(result)
                
                # Add sentiment data to dataframe
                df['sentiment'] = [r['sentiment'] for r in sentiment_results]
                df['sentiment_score'] = [r['score'] for r in sentiment_results]
                df['sentiment_confidence'] = [r['confidence'] for r in sentiment_results]
            
            # Calculate engagement metrics if possible
            df = self.calculate_engagement_metrics(df)
            
            return {
                'success': True,
                'data': df.to_dict('records'),
                'summary': self.generate_summary(df),
                'insights': self.analyzer.extract_insights(df)
            }
            
        except Exception as e:
            logger.error(f"Error processing file: {e}")
            return {
                'success': False,
                'error': str(e)
            }
    
    def standardize_columns(self, df):
        """Standardize column names for consistent processing"""
        column_mapping = {
            # Content columns
            'text': 'content',
            'post_text': 'content',
            'message': 'content',
            'content_text': 'content',
            
            # Platform columns
            'source': 'platform',
            'social_platform': 'platform',
            'network': 'platform',
            
            # Timestamp columns
            'created_at': 'timestamp',
            'post_date': 'timestamp',
            'date_created': 'timestamp',
            'time': 'timestamp',
            
            # Engagement columns
            'likes_count': 'likes',
            'like_count': 'likes',
            'favorites': 'likes',
            'shares_count': 'shares',
            'share_count': 'shares',
            'retweets': 'shares',
            'comments_count': 'comments',
            'comment_count': 'comments',
            'replies': 'comments'
        }
        
        # Apply column mapping
        df.columns = [column_mapping.get(col.lower(), col) for col in df.columns]
        
        return df
    
    def calculate_engagement_metrics(self, df):
        """Calculate engagement metrics from available data"""
        engagement_cols = ['likes', 'shares', 'comments']
        available_cols = [col for col in engagement_cols if col in df.columns]
        
        if available_cols:
            # Calculate total engagement
            df['total_engagement'] = df[available_cols].sum(axis=1)
            
            # Calculate engagement rate (if followers/reach data available)
            if 'followers' in df.columns:
                df['engagement_rate'] = (df['total_engagement'] / df['followers']) * 100
            elif 'reach' in df.columns:
                df['engagement_rate'] = (df['total_engagement'] / df['reach']) * 100
            else:
                # Use relative engagement score
                df['engagement_score'] = df['total_engagement'] / df['total_engagement'].max() * 100
        
        return df
    
    def generate_summary(self, df):
        """Generate summary statistics for the dataset"""
        summary = {
            'total_posts': len(df),
            'date_range': self.get_date_range(df),
            'platforms': df['platform'].value_counts().to_dict() if 'platform' in df.columns else {},
            'sentiment_distribution': df['sentiment'].value_counts().to_dict() if 'sentiment' in df.columns else {},
            'avg_engagement': df['total_engagement'].mean() if 'total_engagement' in df.columns else None
        }
        
        return summary
    
    def get_date_range(self, df):
        """Extract date range from timestamp data"""
        timestamp_cols = ['timestamp', 'date', 'created_at', 'time']
        date_col = None
        
        for col in timestamp_cols:
            if col in df.columns:
                date_col = col
                break
        
        if date_col:
            try:
                dates = pd.to_datetime(df[date_col])
                return {
                    'start': dates.min().isoformat(),
                    'end': dates.max().isoformat()
                }
            except:
                pass
        
        return None

# Initialize global components
data_processor = DataProcessor()

# API Routes
@app.route('/')
def index():
    """Serve the main dashboard page"""
    return send_from_directory('../../frontend', 'index.html')

@app.route('/<path:filename>')
def serve_static(filename):
    """Serve static frontend files"""
    return send_from_directory('../../frontend', filename)

@app.route('/api/metrics')
def get_metrics():
    """Get dashboard metrics"""
    # In a real application, this would query your database
    mock_metrics = {
        'totalPosts': 15234,
        'avgEngagement': 5.8,
        'positiveSentiment': 72.3,
        'totalReach': 89567,
        'timestamp': datetime.now().isoformat()
    }
    return jsonify(mock_metrics)

@app.route('/api/sentiment', methods=['GET'])
def get_sentiment_data():
    """Get sentiment analysis data"""
    mock_sentiment = {
        'distribution': {
            'positive': 45.2,
            'neutral': 32.1,
            'negative': 22.7
        },
        'trends': [
            {'date': '2024-01-01', 'positive': 43.2, 'neutral': 34.1, 'negative': 22.7},
            {'date': '2024-01-02', 'positive': 45.8, 'neutral': 31.9, 'negative': 22.3},
            {'date': '2024-01-03', 'positive': 47.1, 'neutral': 30.2, 'negative': 22.7},
            {'date': '2024-01-04', 'positive': 44.9, 'neutral': 33.4, 'negative': 21.7},
            {'date': '2024-01-05', 'positive': 46.3, 'neutral': 32.1, 'negative': 21.6},
            {'date': '2024-01-06', 'positive': 48.2, 'neutral': 30.8, 'negative': 21.0},
            {'date': '2024-01-07', 'positive': 45.2, 'neutral': 32.1, 'negative': 22.7}
        ]
    }
    return jsonify(mock_sentiment)

@app.route('/api/sentiment/analyze', methods=['POST'])
def analyze_sentiment():
    """Analyze sentiment for provided text"""
    try:
        data = request.get_json()
        text = data.get('text', '')
        
        if not text:
            return jsonify({'error': 'No text provided'}), 400
        
        # Perform sentiment analysis
        result = data_processor.analyzer.analyze_sentiment(text)
        
        return jsonify(result)
        
    except Exception as e:
        logger.error(f"Error in sentiment analysis: {e}")
        return jsonify({'error': 'Analysis failed'}), 500

@app.route('/api/engagement')
def get_engagement_data():
    """Get engagement metrics data"""
    mock_engagement = {
        'platforms': {
            'facebook': {'likes': 12543, 'shares': 3421, 'comments': 1876},
            'twitter': {'retweets': 5432, 'likes': 8765, 'replies': 2341},
            'instagram': {'likes': 18765, 'comments': 3421, 'saves': 1234}
        },
        'timeline': [
            {'date': '2024-01-01', 'engagement': 4.2},
            {'date': '2024-01-02', 'engagement': 5.1},
            {'date': '2024-01-03', 'engagement': 6.3},
            {'date': '2024-01-04', 'engagement': 5.8},
            {'date': '2024-01-05', 'engagement': 7.1},
            {'date': '2024-01-06', 'engagement': 6.9},
            {'date': '2024-01-07', 'engagement': 5.8}
        ],
        'topPosts': [
            {
                'id': 1,
                'text': 'Our volunteers helped 500 families this week! #CommunitySupport',
                'platform': 'Facebook',
                'engagement': 8.9,
                'likes': 432,
                'shares': 89
            },
            {
                'id': 2,
                'text': 'Clean water initiative reaching remote villages 💧 #CleanWater',
                'platform': 'Instagram',
                'engagement': 7.8,
                'likes': 567,
                'comments': 43
            }
        ]
    }
    return jsonify(mock_engagement)

@app.route('/api/trends')
def get_trends():
    """Get trending data and insights"""
    mock_trends = {
        'hashtags': ['#CommunitySupport', '#CleanWater', '#Education', '#Healthcare', '#Environment'],
        'insights': [
            'Instagram posts with images get 67% more engagement than text-only posts',
            'Peak engagement time is between 7-9 PM on weekdays',
            'Environmental topics show 23% higher positive sentiment this month'
        ]
    }
    return jsonify(mock_trends)

@app.route('/api/upload', methods=['POST'])
def upload_file():
    """Handle file uploads for data analysis"""
    try:
        if 'file' not in request.files:
            return jsonify({'error': 'No file provided'}), 400
        
        file = request.files['file']
        if file.filename == '':
            return jsonify({'error': 'No file selected'}), 400
        
        # Secure filename
        filename = secure_filename(file.filename)
        file_path = os.path.join(app.config['UPLOAD_FOLDER'], filename)
        
        # Ensure upload directory exists
        os.makedirs(app.config['UPLOAD_FOLDER'], exist_ok=True)
        
        # Save file
        file.save(file_path)
        
        # Determine file type
        file_ext = filename.rsplit('.', 1)[1].lower() if '.' in filename else ''
        
        # Process file
        result = data_processor.process_uploaded_file(file_path, file_ext)
        
        # Clean up uploaded file
        try:
            os.remove(file_path)
        except:
            pass
        
        return jsonify(result)
        
    except Exception as e:
        logger.error(f"Upload error: {e}")
        return jsonify({'error': 'Upload processing failed'}), 500

@app.errorhandler(404)
def not_found(error):
    """Handle 404 errors"""
    return jsonify({'error': 'Endpoint not found'}), 404

@app.errorhandler(500)
def internal_error(error):
    """Handle 500 errors"""
    return jsonify({'error': 'Internal server error'}), 500

if __name__ == '__main__':
    # Create necessary directories
    os.makedirs(app.config['UPLOAD_FOLDER'], exist_ok=True)
    
    # Start the Flask development server
    app.run(debug=True, host='0.0.0.0', port=5000)