import SwiftUI
import PDFKit

struct RecentPDFsView: View {
    let recentPDFs: [PDFHistoryEntry]
    @Binding var hoveredEntryID: UUID?
    let onPDFSelected: (URL) -> Void
    let onEntryRemoved: (PDFHistoryEntry) -> Void
    @StateObject private var aiBudgetManager = AIBudgetManager.shared
    @StateObject private var themeManager = ThemeManager.shared
    
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            if !recentPDFs.isEmpty {
                Text("Last 5 Opened PDFs")
                    .font(.title)
                    .padding(.horizontal)

                ForEach(recentPDFs) { entry in
                    Button {
                        onPDFSelected(entry.fileURL)
                    } label: {
                        HStack {
                            Text(entry.fileName)
                                .fontWeight(.semibold)
                            Spacer()
                            RecentPDFProgressBar(entry: entry, hoveredEntryID: $hoveredEntryID)
                            Text(entry.timestamp.formatted(date: .abbreviated, time: .shortened))
                                .font(.caption2)
                                .foregroundColor(.gray)
                            Button(action: {
                                onEntryRemoved(entry)
                            }) {
                                Image(systemName: "xmark.circle.fill")
                                    .foregroundColor(.secondary)
                                    .imageScale(.small)
                                    .padding(.leading, 8)
                                    .accessibilityLabel("Remove \(entry.fileName) from recent PDFs")
                            }
                            .buttonStyle(BorderlessButtonStyle())
                        }
                        .padding(.horizontal)
                    }
                    .buttonStyle(PlainButtonStyle())
                }
            }
            
            // AI Budget Section
            VStack(alignment: .leading, spacing: 12) {
                Text("AI Budget")
                    .font(.title)
                    .padding(.horizontal)
                
                VStack(alignment: .leading, spacing: 8) {
                    HStack {
                        Text("\(aiBudgetManager.remainingCalls) calls remaining today")
                            .font(.headline)
                            .foregroundColor(themeManager.currentTheme.textColor)
                        
                        Spacer()
                        
                        Text("Resets daily at midnight")
                            .font(.caption)
                            .foregroundColor(themeManager.currentTheme.secondaryTextColor)
                    }
                    .padding(.horizontal)
                    
                    GeometryReader { geometry in
                        ZStack(alignment: .leading) {
                            // Background
                            RoundedRectangle(cornerRadius: 6)
                                .fill(themeManager.currentTheme.secondaryColor.opacity(0.2))
                                .frame(height: 12)
                            
                            // Progress
                            RoundedRectangle(cornerRadius: 6)
                                .fill(themeManager.currentTheme.primaryColor)
                                .frame(width: geometry.size.width * CGFloat(aiBudgetManager.remainingCalls) / 10, height: 12)
                        }
                    }
                    .frame(height: 12)
                    .padding(.horizontal)
                    
                    HStack {
                        Text("0")
                            .font(.caption)
                            .foregroundColor(themeManager.currentTheme.secondaryTextColor)
                        Spacer()
                        Text("10")
                            .font(.caption)
                            .foregroundColor(themeManager.currentTheme.secondaryTextColor)
                    }
                    .padding(.horizontal)
                }
                .padding(.vertical, 8)
                .background(
                    RoundedRectangle(cornerRadius: 12)
                        .fill(themeManager.currentTheme.backgroundColor)
                        .shadow(color: Color.black.opacity(0.1), radius: 4, x: 0, y: 2)
                )
                .padding(.horizontal)
            }
        }
    }
}

struct RecentPDFProgressBar: View {
    let entry: PDFHistoryEntry
    @Binding var hoveredEntryID: UUID?

    var body: some View {
        ZStack(alignment: .leading) {
            Capsule()
                .frame(width: 100, height: 6)
                .opacity(0.3)
                .foregroundColor(.gray)
            Capsule()
                .frame(width: 100 * CGFloat(entry.lastViewedPage + 1) / CGFloat(entry.totalPages), height: 6)
                .foregroundColor(.green)
            if hoveredEntryID == entry.id {
                Text("Page \(entry.lastViewedPage + 1) of \(entry.totalPages)")
                    .font(.caption2)
                    .padding(4)
                    .background(Color(NSColor.windowBackgroundColor).opacity(0.95))
                    .cornerRadius(6)
                    .shadow(radius: 2)
                    .offset(y: -24)
                    .transition(.opacity)
            }
        }
        .frame(height: 6)
        .onHover { hovering in
            hoveredEntryID = hovering ? entry.id : nil
        }
    }
} 