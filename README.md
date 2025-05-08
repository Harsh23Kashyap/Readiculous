# 📚 Readiculuos

Readiculuos is a modern, AI-powered PDF reader and analyzer designed for the Gen Z audience. It combines the power of OpenAI's GPT models with semantic search capabilities to provide an enhanced reading experience.
![App Icon](https://github.com/Harsh23Kashyap/Readiculous/blob/main/Readiculuos/Assets.xcassets/AppIcon.appiconset/256.png)

## ✨ Features

### 📖 Smart PDF Reading
- **Intelligent Text Selection**: Select text and get instant AI-powered insights
- **Semantic Search**: Search through your PDFs using natural language queries
- **Smart Summarization**: Get concise summaries of selected text
- **Interactive Q&A**: Ask questions about selected text and get detailed answers
- **Mind Map Generation**: (Coming Soon) Visualize concepts and relationships

### 🎯 Key Features

#### 1. Smart Summary
- Generate concise summaries of selected text
- View summary history
- Expand/collapse summaries for better organization
- Track usage limits and quotas

#### 2. Ask Questions
- Ask questions about selected text
- Get detailed, context-aware answers
- View question history
- Expand/collapse Q&A pairs

#### 3. Smart Search
- Search through entire PDF using natural language
- Get relevant answers based on semantic understanding
- View search history
- Expand/collapse search results

#### 4. Mind Map (Coming Soon)
- Visual representation of concepts
- Interactive node exploration
- Relationship mapping
- Export capabilities

## 🚀 Getting Started

### Prerequisites
- macOS 12.0 or later
- Xcode 14.0 or later
- Python 3.8 or later
- OpenAI API key

### Installation

1. Clone the repository:
```bash
git clone https://github.com/yourusername/Readiculuos.git
cd Readiculuos
```

2. Install Python dependencies:
```bash
pip install -r requirements.txt
```

3. Set up API keys:
   - Create a `keys.json` file in the project root
   - Add your OpenAI API key:
   ```json
   {
       "OPEN_AI_API_KEY": "your-api-key-here"
   }
   ```
   - Replace `your-api-key-here` with your actual OpenAI API key
   - Add `keys.json` to your `.gitignore` file to prevent accidental commits

   > ⚠️ **Important**: Never commit your actual `keys.json` file to version control. The repository includes a `keys.template.json` file that shows the required structure without any sensitive information.

4. Build and run the app:
   - Open `Readiculuos.xcodeproj` in Xcode
   - Select your target device
   - Click Run (⌘R)

## 💻 Usage

### Basic Navigation
- Use the sidebar to access different features
- Select text in the PDF to activate AI features
- Use the tab bar to switch between different modes

### Smart Summary
1. Select text in the PDF
2. Click the "Generate Summary" button
3. View the generated summary
4. Access previous summaries from the history

### Ask Questions
1. Select text in the PDF
2. Type your question in the input field
3. Press Enter or click the send button
4. View the answer and previous Q&A pairs

### Smart Search
1. Type your search query in the search field
2. Press Enter or click the search button
3. View relevant results from the entire PDF
4. Access search history

## 🔧 Technical Details

### Architecture
- Built with SwiftUI for the frontend
- Python backend for semantic search
- OpenAI API integration for AI features
- PDFKit for PDF handling

### Key Components
- `SummarySideView.swift`: Main sidebar interface
- `semantic_search.py`: Backend search functionality
- `OpenAIService.swift`: OpenAI API integration
- `AIBudgetManager.swift`: Usage tracking and limits

### Performance Considerations
- Caching system for embeddings
- Efficient text chunking
- Optimized search algorithms
- Responsive UI with smooth animations

## 🔒 Security

- API keys stored in `keys.json` (not tracked in git)
- Secure API key handling
- No data storage on external servers
- Local caching for performance

## 📝 Contributing

1. Fork the repository
2. Create your feature branch (`git checkout -b feature/AmazingFeature`)
3. Commit your changes (`git commit -m 'Add some AmazingFeature'`)
4. Push to the branch (`git push origin feature/AmazingFeature`)
5. Open a Pull Request

## 📄 License

This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.

## 🙏 Acknowledgments

- OpenAI for providing the GPT API
- PDFKit for PDF handling capabilities
- The SwiftUI and Python communities

## 📞 Support

For support, please open an issue in the GitHub repository or contact the maintainers.

---

Made with ❤️ for Gen Z readers 