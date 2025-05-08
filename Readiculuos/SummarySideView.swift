//  SummarySideView.swift
//  Readiculuos
//
//  Created by Harsh Kashyap on 5/5/25.

import SwiftUI
import PDFKit

struct SummarySidebarView: View {
    let selectedText: String
    let pdfDocument: PDFDocument
    @Binding var showSummarySidebar: Bool
    @State private var questionText: String = ""
    @State private var selectedTab: SidebarType = .smartSearch
    @StateObject private var openAIService: OpenAIService
    @StateObject private var aiBudgetManager = AIBudgetManager.shared
    @State private var summaryHistory: [SummaryItem] = []
    @State private var qaHistory: [QAItem] = []
    @State private var expandedSummaryId: UUID?
    @State private var expandedQAId: UUID?
    @State private var isLoading: Bool = false
    @State private var error: String?
    @State private var smartSearchText: String = ""
    @State private var smartSearchHistory: [SmartSearchItem] = []
    @State private var expandedSmartSearchId: UUID?
    @State private var showLimitMessage = false
    @State private var limitMessageOpacity = 0.0
    
    init(selectedText: String, pdfDocument: PDFDocument, showSummarySidebar: Binding<Bool>) {
        self.selectedText = selectedText
        self.pdfDocument = pdfDocument
        self._showSummarySidebar = showSummarySidebar
        
        // Load API key from keys.json
        let apiKey: String
        if let keysPath = Bundle.main.path(forResource: "keys", ofType: "json"),
           let keysData = try? Data(contentsOf: URL(fileURLWithPath: keysPath)),
           let keys = try? JSONSerialization.jsonObject(with: keysData) as? [String: String],
           let openAIKey = keys["OPEN_AI_API_KEY"] {
            apiKey = openAIKey
        } else {
            apiKey = "" // Fallback to empty string if key not found
            print("Warning: Could not load OpenAI API key from keys.json")
        }
        
        self._openAIService = StateObject(wrappedValue: OpenAIService(apiKey: apiKey))
    }
    
    struct SummaryItem: Identifiable {
        let id = UUID()
        let text: String
        let summary: String
        let timestamp: Date
        var isExpanded: Bool
    }
    
    struct QAItem: Identifiable {
        let id = UUID()
        let text: String
        let question: String
        let answer: String
        let timestamp: Date
        var isExpanded: Bool
    }
    
    struct SmartSearchItem: Identifiable {
        let id = UUID()
        let question: String
        let answer: String
        let timestamp: Date
        var isExpanded: Bool
    }
    
    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            // Header
            HStack {
                Text("Readiculuos")
                    .font(.title2)
                    .fontWeight(.bold)

                Spacer()

                Button(action: {
                    withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                        showSummarySidebar = false
                    }
                }) {
                    Image(systemName: "xmark.circle.fill")
                        .font(.title3)
                        .foregroundColor(.secondary.opacity(0.7))
                        .symbolEffect(.bounce, value: showSummarySidebar)
                }
                .buttonStyle(.plain)
                .help("Close sidebar")
            }
            .padding(.horizontal, 20)
            .padding(.vertical, 16)
            .background(Color(NSColor.windowBackgroundColor))

            SidebarTabView(selectedTab: $selectedTab)

            Divider()

            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    switch selectedTab {
                    case .summary:
                        VStack(alignment: .leading, spacing: 12) {
                            Text("Selected Text")
                                .font(.headline)
                                .foregroundColor(.secondary)

                            Text(selectedText)
                                .padding(16)
                                .background(
                                    RoundedRectangle(cornerRadius: 10)
                                        .fill(Color(NSColor.controlBackgroundColor))
                                )

                            ZStack {
                            Button(action: {
                                    if selectedText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                                        showLimitMessage = true
                                        withAnimation(.easeIn(duration: 0.2)) {
                                            limitMessageOpacity = 1.0
                                        }
                                        DispatchQueue.main.asyncAfter(deadline: .now() + 2) {
                                            withAnimation(.easeOut(duration: 0.2)) {
                                                limitMessageOpacity = 0.0
                                            }
                                            DispatchQueue.main.asyncAfter(deadline: .now() + 0.2) {
                                                showLimitMessage = false
                                            }
                                        }
                                    } else if aiBudgetManager.canUseAI() {
                                Task {
                                    await generateNewSummary()
                                        }
                                    } else {
                                        showLimitMessage = true
                                        withAnimation(.easeIn(duration: 0.2)) {
                                            limitMessageOpacity = 1.0
                                        }
                                        DispatchQueue.main.asyncAfter(deadline: .now() + 2) {
                                            withAnimation(.easeOut(duration: 0.2)) {
                                                limitMessageOpacity = 0.0
                                            }
                                            DispatchQueue.main.asyncAfter(deadline: .now() + 0.2) {
                                                showLimitMessage = false
                                            }
                                        }
                                }
                            }) {
                                HStack(spacing: 10) {
                                    Image(systemName: "sparkles")
                                        .rotationEffect(.degrees(openAIService.isLoading ? 360 : 0))
                                        .animation(openAIService.isLoading ? .linear(duration: 1).repeatForever(autoreverses: false) : .default, value: openAIService.isLoading)
                                    Text("Generate Summary")
                                        .fontWeight(.semibold)
                                }
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 12)
                                .background(
                                    Capsule()
                                        .fill(SidebarType.summary.color)
                                )
                                .foregroundColor(.white)
                            }
                            .buttonStyle(PlainButtonStyle())
                            .disabled(openAIService.isLoading)
                                .opacity(selectedText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ? 0.5 : 1.0)
                                
                                if showLimitMessage {
                                    Text(selectedText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ? "Please select some text first" : "Your limit for today is over, new limit comes tomorrow")
                                        .font(.caption)
                                        .foregroundColor(.white)
                                        .padding(8)
                                        .background(Color.black.opacity(0.8))
                                        .cornerRadius(6)
                                        .opacity(limitMessageOpacity)
                                        .offset(y: -30)
                                }
                            }

                            if openAIService.isLoading {
                                VStack(spacing: 8) {
                                    ProgressView("Working on your summary...")
                                        .progressViewStyle(LinearProgressViewStyle(tint: SidebarType.summary.color))
                                        .padding(.horizontal)
                                        .transition(.opacity)
                                }
                                .padding(.vertical, 12)
                            }

                            if !summaryHistory.isEmpty {
                                VStack(alignment: .leading, spacing: 12) {
                                    Text("Previous Summaries")
                                        .font(.headline)
                                        .foregroundColor(.secondary)
                                        .padding(.top, 8)

                                    ForEach(summaryHistory) { item in
                                        SummaryCard(item: item, isExpanded: expandedSummaryId == item.id) {
                                            withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                                                if expandedSummaryId == item.id {
                                                    expandedSummaryId = nil
                                                } else {
                                                    expandedSummaryId = item.id
                                                }
                                            }
                                        }
                                    }
                                }
                            }

                            if let error = openAIService.error {
                                Text(error)
                                    .font(.footnote)
                                    .foregroundColor(.red)
                                    .padding()
                                    .background(
                                        RoundedRectangle(cornerRadius: 8)
                                            .fill(Color.red.opacity(0.1))
                                    )
                                    .padding(.top, 4)
                            }
                        }
                        .padding(.horizontal, 20)
                        .padding(.top, 20)

                    case .ask:
                        VStack(alignment: .leading, spacing: 16) {
                            Text("Selected Text")
                                .font(.headline)
                                .foregroundColor(.secondary)

                            Text(selectedText)
                                .padding(16)
                                .background(
                                    RoundedRectangle(cornerRadius: 10)
                                        .fill(Color(NSColor.controlBackgroundColor))
                                )

                            VStack(alignment: .leading, spacing: 8) {
                                HStack {
                                    TextField("Type your question here...", text: $questionText, onCommit: {
                                        if !questionText.isEmpty && !isLoading {
                                            if selectedText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                                                showLimitMessage = true
                                                withAnimation(.easeIn(duration: 0.2)) {
                                                    limitMessageOpacity = 1.0
                                                }
                                                DispatchQueue.main.asyncAfter(deadline: .now() + 2) {
                                                    withAnimation(.easeOut(duration: 0.2)) {
                                                        limitMessageOpacity = 0.0
                                                    }
                                                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.2) {
                                                        showLimitMessage = false
                                                    }
                                                }
                                            } else if aiBudgetManager.canUseAI() {
                                            Task {
                                                await askQuestion()
                                                }
                                            } else {
                                                showLimitMessage = true
                                                withAnimation(.easeIn(duration: 0.2)) {
                                                    limitMessageOpacity = 1.0
                                                }
                                                DispatchQueue.main.asyncAfter(deadline: .now() + 2) {
                                                    withAnimation(.easeOut(duration: 0.2)) {
                                                        limitMessageOpacity = 0.0
                                                    }
                                                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.2) {
                                                        showLimitMessage = false
                                                    }
                                                }
                                            }
                                        }
                                    })
                                    .textFieldStyle(.plain)
                                    .padding(12)
                                    .background(
                                        RoundedRectangle(cornerRadius: 6)
                                            .fill(Color(NSColor.controlBackgroundColor))
                                    )

                                    Button(action: {
                                        if selectedText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                                            showLimitMessage = true
                                            withAnimation(.easeIn(duration: 0.2)) {
                                                limitMessageOpacity = 1.0
                                            }
                                            DispatchQueue.main.asyncAfter(deadline: .now() + 2) {
                                                withAnimation(.easeOut(duration: 0.2)) {
                                                    limitMessageOpacity = 0.0
                                                }
                                                DispatchQueue.main.asyncAfter(deadline: .now() + 0.2) {
                                                    showLimitMessage = false
                                                }
                                            }
                                        } else if aiBudgetManager.canUseAI() {
                                        Task {
                                            await askQuestion()
                                            }
                                        } else {
                                            showLimitMessage = true
                                            withAnimation(.easeIn(duration: 0.2)) {
                                                limitMessageOpacity = 1.0
                                            }
                                            DispatchQueue.main.asyncAfter(deadline: .now() + 2) {
                                                withAnimation(.easeOut(duration: 0.2)) {
                                                    limitMessageOpacity = 0.0
                                                }
                                                DispatchQueue.main.asyncAfter(deadline: .now() + 0.2) {
                                                    showLimitMessage = false
                                                }
                                            }
                                        }
                                    }) {
                                        Image(systemName: "arrow.up.circle.fill")
                                            .font(.title2)
                                            .foregroundColor(SidebarType.ask.color)
                                            .symbolEffect(.bounce, value: isLoading)
                                    }
                                    .buttonStyle(.plain)
                                    .disabled(questionText.isEmpty || isLoading)
                                    .opacity(selectedText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ? 0.5 : 1.0)
                                }
                                
                                if showLimitMessage {
                                    Text(selectedText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ? "Please select some text first" : "Your limit for today is over, new limit comes tomorrow")
                                        .font(.caption)
                                        .foregroundColor(.white)
                                        .padding(8)
                                        .background(Color.black.opacity(0.8))
                                        .cornerRadius(6)
                                        .opacity(limitMessageOpacity)
                                }
                            }

                            if isLoading {
                                VStack(spacing: 8) {
                                    ProgressView("Working on your answer...")
                                        .progressViewStyle(LinearProgressViewStyle(tint: SidebarType.ask.color))
                                        .padding(.horizontal)
                                        .transition(.opacity)
                                }
                                .padding(.vertical, 12)
                            }

                            if !qaHistory.isEmpty {
                                VStack(alignment: .leading, spacing: 12) {
                                    Text("Previous Questions")
                                        .font(.headline)
                                        .foregroundColor(.secondary)
                                        .padding(.top, 8)

                                    ForEach(qaHistory) { item in
                                        QACard(item: item, isExpanded: expandedQAId == item.id) {
                                            withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                                                if expandedQAId == item.id {
                                                    expandedQAId = nil
                                                } else {
                                                    expandedQAId = item.id
                                                }
                                            }
                                        }
                                    }
                                }
                            }

                            if let error = error {
                                Text(error)
                                    .font(.footnote)
                                    .foregroundColor(.red)
                                    .padding()
                                    .background(
                                        RoundedRectangle(cornerRadius: 8)
                                            .fill(Color.red.opacity(0.1))
                                    )
                                    .padding(.top, 4)
                            }
                        }
                        .padding(.horizontal, 20)
                        .padding(.top, 20)

                    case .mindMap:
                        VStack(alignment: .leading, spacing: 16) {
                            Text("Coming Soon!")
                                .font(.title3)
                                .fontWeight(.bold)

                            Text("We're working on an awesome mind map visualization for your selected text. Stay tuned! 🚀")
                                .foregroundColor(.secondary)

                            Image(systemName: "brain.head.profile")
                                .font(.system(size: 60))
                                .foregroundColor(SidebarType.mindMap.color)
                                .frame(maxWidth: .infinity)
                                .padding(.top, 20)
                        }
                        .padding(.horizontal, 20)
                        .padding(.top, 40)

                    case .smartSearch:
                        VStack(alignment: .leading, spacing: 16) {
                            Text("Smart Search")
                                .font(.headline)
                                .foregroundColor(.secondary)

                            VStack(alignment: .leading, spacing: 8) {
                                HStack {
                                    TextField("Ask anything about the PDF...", text: $smartSearchText, onCommit: {
                                        if !smartSearchText.isEmpty && !isLoading {
                                            if aiBudgetManager.canUseAI() {
                                                Task {
                                                    await performSmartSearch()
                                                }
                                            } else {
                                                showLimitMessage = true
                                                withAnimation(.easeIn(duration: 0.2)) {
                                                    limitMessageOpacity = 1.0
                                                }
                                                DispatchQueue.main.asyncAfter(deadline: .now() + 2) {
                                                    withAnimation(.easeOut(duration: 0.2)) {
                                                        limitMessageOpacity = 0.0
                                                    }
                                                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.2) {
                                                        showLimitMessage = false
                                                    }
                                                }
                                            }
                                        }
                                    })
                                    .textFieldStyle(.plain)
                                    .padding(12)
                                    .background(
                                        RoundedRectangle(cornerRadius: 6)
                                            .fill(Color(NSColor.controlBackgroundColor))
                                    )

                                    Button(action: {
                                        if aiBudgetManager.canUseAI() {
                                            Task {
                                                await performSmartSearch()
                                            }
                                        } else {
                                            showLimitMessage = true
                                            withAnimation(.easeIn(duration: 0.2)) {
                                                limitMessageOpacity = 1.0
                                            }
                                            DispatchQueue.main.asyncAfter(deadline: .now() + 2) {
                                                withAnimation(.easeOut(duration: 0.2)) {
                                                    limitMessageOpacity = 0.0
                                                }
                                                DispatchQueue.main.asyncAfter(deadline: .now() + 0.2) {
                                                    showLimitMessage = false
                                                }
                                            }
                                        }
                                    }) {
                                        Image(systemName: "arrow.up.circle.fill")
                                            .font(.title2)
                                            .foregroundColor(SidebarType.smartSearch.color)
                                            .symbolEffect(.bounce, value: isLoading)
                                    }
                                    .buttonStyle(.plain)
                                    .disabled(smartSearchText.isEmpty || isLoading)
                                    .opacity(aiBudgetManager.canUseAI() ? 1.0 : 0.5)
                                }
                                
                                if showLimitMessage {
                                    Text("Your limit for today is over, new limit comes tomorrow")
                                        .font(.caption)
                                        .foregroundColor(.white)
                                        .padding(8)
                                        .background(Color.black.opacity(0.8))
                                        .cornerRadius(6)
                                        .opacity(limitMessageOpacity)
                                }
                            }

                            if isLoading {
                                VStack(spacing: 8) {
                                    ProgressView("Searching through the PDF...")
                                        .progressViewStyle(LinearProgressViewStyle(tint: SidebarType.smartSearch.color))
                                        .padding(.horizontal)
                                        .transition(.opacity)
                                }
                                .padding(.vertical, 12)
                            }

                            if !smartSearchHistory.isEmpty {
                                VStack(alignment: .leading, spacing: 12) {
                                    Text("Search History")
                                        .font(.headline)
                                        .foregroundColor(.secondary)
                                        .padding(.top, 8)

                                    ForEach(smartSearchHistory) { item in
                                        SmartSearchCard(item: item, isExpanded: expandedSmartSearchId == item.id) {
                                            withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                                                if expandedSmartSearchId == item.id {
                                                    expandedSmartSearchId = nil
                                                } else {
                                                    expandedSmartSearchId = item.id
                                                }
                                            }
                                        }
                                    }
                                }
                            }

                            if let error = error {
                                Text(error)
                                    .font(.footnote)
                                    .foregroundColor(.red)
                                    .padding()
                                    .background(
                                        RoundedRectangle(cornerRadius: 8)
                                            .fill(Color.red.opacity(0.1))
                                    )
                                    .padding(.top, 4)
                            }
                        }
                        .padding(.horizontal, 20)
                        .padding(.top, 20)
                    }
                }
            }
        }
        .frame(minWidth: 300, maxWidth: 400)
        .background(Color(NSColor.windowBackgroundColor))
    }
    
    private func generateNewSummary() async {
        await MainActor.run { isLoading = true }
        
        do {
            let result = try await openAIService.generateSummary(for: selectedText)
            let newItem = SummaryItem(
                text: selectedText,
                summary: result,
                timestamp: Date(),
                isExpanded: true
            )
            
            await MainActor.run {
                summaryHistory.insert(newItem, at: 0)
                expandedSummaryId = newItem.id
                isLoading = false
                error = nil
            }
        } catch {
            await MainActor.run {
                self.error = error.localizedDescription
                isLoading = false
            }
        }
    }
    
    private func askQuestion() async {
        await MainActor.run { isLoading = true }
        
        do {
            let answer = try await openAIService.askQuestion(for: selectedText, question: questionText)
            let newItem = QAItem(
                text: selectedText,
                question: questionText,
                answer: answer,
                timestamp: Date(),
                isExpanded: true
            )
            
            await MainActor.run {
                qaHistory.insert(newItem, at: 0)
                expandedQAId = newItem.id
                questionText = ""
                isLoading = false
                error = nil
            }
        } catch {
            await MainActor.run {
                self.error = error.localizedDescription
                isLoading = false
            }
        }
    }

    private func performSmartSearch() async {
        await MainActor.run { isLoading = true }
        
        do {
            if let pdfPath = pdfDocument.documentURL?.path {
                let answer = try await openAIService.getSmartAnswer(pdfPath: pdfPath, query: smartSearchText)
                let newItem = SmartSearchItem(
                    question: smartSearchText,
                    answer: answer,
                    timestamp: Date(),
                    isExpanded: true
                )
                
                await MainActor.run {
                    smartSearchHistory.insert(newItem, at: 0)
                    expandedSmartSearchId = newItem.id
                    smartSearchText = ""
                    isLoading = false
                    error = nil
                }
            } else {
                throw NSError(domain: "SmartSearch", code: -1, userInfo: [NSLocalizedDescriptionKey: "No PDF document loaded"])
            }
        } catch {
            await MainActor.run {
                self.error = error.localizedDescription
                isLoading = false
            }
        }
    }
}

struct SummaryCard: View {
    let item: SummarySidebarView.SummaryItem
    let isExpanded: Bool
    let onToggle: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            Button(action: onToggle) {
                HStack {
                    VStack(alignment: .leading, spacing: 2) {
                        Text(item.text.prefix(50) + "...")
                            .font(.system(size: 12, weight: .regular))
                            .foregroundColor(.gray)
                            .lineLimit(1)

                        Text(item.timestamp, style: .time)
                            .font(.caption2)
                            .foregroundColor(.gray.opacity(0.6))
                    }

                    Spacer()

                    Image(systemName: "chevron.right")
                        .font(.system(size: 12, weight: .semibold))
                        .foregroundColor(.gray.opacity(0.6))
                        .rotationEffect(.degrees(isExpanded ? 90 : 0))
                }
                .padding(10)
                .background(
                    RoundedRectangle(cornerRadius: 6)
                        .strokeBorder(Color.gray.opacity(0.2), style: StrokeStyle(lineWidth: 1, dash: [3]))
                )
            }
            .buttonStyle(.plain)

            if isExpanded {
                VStack(alignment: .leading, spacing: 8) {
                    Text("Original Text")
                        .font(.caption)
                        .foregroundColor(.secondary)

                    Text(item.text)
                        .font(.system(size: 13))
                        .foregroundColor(.primary)
                        .padding(10)
                        .background(
                            RoundedRectangle(cornerRadius: 6)
                                .fill(Color(NSColor.controlBackgroundColor))
                        )

                    Text("Summary")
                        .font(.caption)
                        .foregroundColor(.secondary)

                    Text(item.summary)
                        .font(.system(size: 13))
                        .foregroundColor(.primary)
                        .padding(10)
                        .background(
                            RoundedRectangle(cornerRadius: 6)
                                .fill(Color(NSColor.controlBackgroundColor))
                        )
                }
                .padding(10)
                .background(
                    RoundedRectangle(cornerRadius: 6)
                        .fill(Color(NSColor.windowBackgroundColor))
                )
                .transition(.move(edge: .top).combined(with: .opacity))
            }
        }
    }
}

struct QACard: View {
    let item: SummarySidebarView.QAItem
    let isExpanded: Bool
    let onToggle: () -> Void
    
    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            Button(action: onToggle) {
                HStack {
                    VStack(alignment: .leading, spacing: 2) {
                        Text(item.question)
                            .font(.system(size: 12, weight: .regular))
                            .foregroundColor(.gray)
                            .lineLimit(1)
                        
                        Text(item.timestamp, style: .time)
                            .font(.caption2)
                            .foregroundColor(.gray.opacity(0.6))
                    }
                    
                    Spacer()
                    
                    Image(systemName: "chevron.right")
                        .font(.system(size: 12, weight: .semibold))
                        .foregroundColor(.gray.opacity(0.6))
                        .rotationEffect(.degrees(isExpanded ? 90 : 0))
                }
                .padding(10)
                .background(
                    RoundedRectangle(cornerRadius: 6)
                        .strokeBorder(Color.gray.opacity(0.2), style: StrokeStyle(lineWidth: 1, dash: [3]))
                )
            }
            .buttonStyle(.plain)
            
            if isExpanded {
                VStack(alignment: .leading, spacing: 8) {
                    Text("Original Text")
                        .font(.caption)
                        .foregroundColor(.secondary)
                    
                    Text(item.text)
                        .font(.system(size: 13))
                        .foregroundColor(.primary)
                        .padding(10)
                        .background(
                            RoundedRectangle(cornerRadius: 6)
                                .fill(Color(NSColor.controlBackgroundColor))
                        )
                    
                    Text("Question")
                        .font(.caption)
                        .foregroundColor(.secondary)
                    
                    Text(item.question)
                        .font(.system(size: 13))
                        .foregroundColor(.primary)
                        .padding(10)
                        .background(
                            RoundedRectangle(cornerRadius: 6)
                                .fill(Color(NSColor.controlBackgroundColor))
                        )
                    
                    Text("Answer")
                        .font(.caption)
                        .foregroundColor(.secondary)
                    
                    Text(item.answer)
                        .font(.system(size: 13))
                        .foregroundColor(.primary)
                        .padding(10)
                        .background(
                            RoundedRectangle(cornerRadius: 6)
                                .fill(Color(NSColor.controlBackgroundColor))
                        )
                }
                .padding(10)
                .background(
                    RoundedRectangle(cornerRadius: 6)
                        .fill(Color(NSColor.windowBackgroundColor))
                )
                .transition(.move(edge: .top).combined(with: .opacity))
            }
        }
    }
}

struct SmartSearchCard: View {
    let item: SummarySidebarView.SmartSearchItem
    let isExpanded: Bool
    let onToggle: () -> Void
    
    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            Button(action: onToggle) {
                HStack {
                    VStack(alignment: .leading, spacing: 2) {
                        Text(item.question)
                            .font(.system(size: 12, weight: .regular))
                            .foregroundColor(.gray)
                            .lineLimit(1)
                        
                        Text(item.timestamp, style: .time)
                            .font(.caption2)
                            .foregroundColor(.gray.opacity(0.6))
                    }
                    
                    Spacer()
                    
                    Image(systemName: "chevron.right")
                        .font(.system(size: 12, weight: .semibold))
                        .foregroundColor(.gray.opacity(0.6))
                        .rotationEffect(.degrees(isExpanded ? 90 : 0))
                }
                .padding(10)
                .background(
                    RoundedRectangle(cornerRadius: 6)
                        .strokeBorder(Color.gray.opacity(0.2), style: StrokeStyle(lineWidth: 1, dash: [3]))
                )
            }
            .buttonStyle(.plain)
            
            if isExpanded {
                VStack(alignment: .leading, spacing: 8) {
                    Text("Question")
                        .font(.caption)
                        .foregroundColor(.secondary)
                    
                    Text(item.question)
                        .font(.system(size: 13))
                        .foregroundColor(.primary)
                        .padding(10)
                        .background(
                            RoundedRectangle(cornerRadius: 6)
                                .fill(Color(NSColor.controlBackgroundColor))
                        )
                    
                    Text("Answer")
                        .font(.caption)
                        .foregroundColor(.secondary)
                    
                    Text(item.answer)
                        .font(.system(size: 13))
                        .foregroundColor(.primary)
                        .padding(10)
                        .background(
                            RoundedRectangle(cornerRadius: 6)
                                .fill(Color(NSColor.controlBackgroundColor))
                        )
                }
                .padding(10)
                .background(
                    RoundedRectangle(cornerRadius: 6)
                        .fill(Color(NSColor.windowBackgroundColor))
                )
                .transition(.move(edge: .top).combined(with: .opacity))
            }
        }
    }
}

extension SidebarType {
    var title: String {
        switch self {
        case .summary:
            return "Summary"
        case .ask:
            return "Ask"
        case .mindMap:
            return "Mind Map"
        case .smartSearch:
            return "Search"
        }
    }

    var icon: String {
        switch self {
        case .summary:
            return "text.bubble.fill"
        case .ask:
            return "questionmark.bubble.fill"
        case .mindMap:
            return "brain.head.profile"
        case .smartSearch:
            return "magnifyingglass"
        }
    }

    var color: Color {
        switch self {
        case .summary:
            return Color(NSColor.systemBlue)
        case .ask:
            return Color(NSColor.systemPurple)
        case .mindMap:
            return Color(NSColor.systemOrange)
        case .smartSearch:
            return Color(NSColor.systemGreen)
        }
    }
}

struct SidebarTabView: View {
    @Binding var selectedTab: SidebarType

    var body: some View {
        HStack(spacing: 0) {
            ForEach(SidebarType.allCases, id: \.self) { tab in
                Button(action: {
                    withAnimation(.easeInOut(duration: 0.2)) {
                        selectedTab = tab
                    }
                }) {
                    VStack(spacing: 4) {
                        Image(systemName: tab.icon)
                            .font(.system(size: 16, weight: .medium))
                        Text(tab.title)
                            .font(.system(size: 12, weight: .medium))
                    }
                    .foregroundColor(selectedTab == tab ? tab.color : .gray)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 12)
                    .background(
                        VStack(spacing: 0) {
                            Spacer()
                            if selectedTab == tab {
                                Rectangle()
                                    .fill(tab.color)
                                    .frame(height: 2)
                            }
                        }
                    )
                }
                .buttonStyle(.plain)
            }
        }
        .padding(.horizontal, 8)
        .background(Color(NSColor.windowBackgroundColor))
    }
}
