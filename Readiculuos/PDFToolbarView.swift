import SwiftUI
import PDFKit

struct HighlighterIcon: View {
    @Binding var color: Color?
    let themeManager: ThemeManager
    
    var body: some View {
        Image(systemName: "highlighter")
            .font(.title3)
            .foregroundColor(color ?? themeManager.currentTheme.toolbarIconColor)
    }
}

struct PDFToolbarView: ToolbarContent {
    @StateObject private var themeManager = ThemeManager.shared
    @StateObject private var aiBudgetManager = AIBudgetManager.shared
    @Binding var showSummarySidebar: Bool
    @Binding var sidebarType: SidebarType
    @Binding var showThumbnailsSidebar: Bool
    @Binding var showSearchField: Bool
    @Binding var isFilePickerPresented: Bool
    @Binding var hasUnsavedChanges: Bool
    @Binding var selectedHighlightColor: Color?
    let onClose: () -> Void
    let onSave: () -> Void
    let streakCount: Int
    let showStreakInfo: Bool
    let onStreakInfoToggle: (Bool) -> Void
    let selectedText: String
    
    var body: some ToolbarContent {
        ToolbarItem(placement: .primaryAction) {
            Button(action: onClose) {
                Label {
                    Text("Close PDF")
                        .foregroundColor(themeManager.currentTheme.textColor)
                } icon: {
                    Image(systemName: "xmark")
                        .foregroundColor(themeManager.currentTheme.toolbarIconColor)
                }
            }
        }
        
        ToolbarItem(placement: .automatic) {
            Menu {
                Button(action: { 
                    withAnimation {
                        selectedHighlightColor = .pink
                    }
                }) {
                    Circle()
                        .fill(Color(red: 1.0, green: 0.8, blue: 0.8))
                        .frame(width: 20, height: 20)
                        .padding(4)
                }
                Button(action: { 
                    withAnimation {
                        selectedHighlightColor = .yellow
                    }
                }) {
                    Circle()
                        .fill(Color(red: 1.0, green: 0.95, blue: 0.7))
                        .frame(width: 20, height: 20)
                        .padding(4)
                }
                Button(action: { 
                    withAnimation {
                        selectedHighlightColor = .green
                    }
                }) {
                    Circle()
                        .fill(Color(red: 0.8, green: 0.95, blue: 0.8))
                        .frame(width: 20, height: 20)
                        .padding(4)
                }
                Button(action: { 
                    withAnimation {
                        selectedHighlightColor = .blue
                    }
                }) {
                    Circle()
                        .fill(Color(red: 0.8, green: 0.9, blue: 1.0))
                        .frame(width: 20, height: 20)
                        .padding(4)
                }
                Divider()
                Button(action: { 
                    withAnimation {
                        selectedHighlightColor = nil
                    }
                }) {
                    Image(systemName: "highlighter.slash")
                        .foregroundColor(themeManager.currentTheme.textColor)
                        .frame(width: 20, height: 20)
                        .padding(4)
                }
            } label: {
                Label {
                    Text("Highlight")
                        .foregroundColor(themeManager.currentTheme.textColor)
                } icon: {
                    HighlighterIcon(color: $selectedHighlightColor, themeManager: themeManager)
                }
            }
            .disabled(selectedText.isEmpty)
            .opacity(selectedText.isEmpty ? 0.5 : 1.0)
            .help("Highlight selected text")
        }
        
        ToolbarItem(placement: .automatic) {
            Button(action: {
                withAnimation(.easeInOut(duration: 0.2)) {
                    if showSummarySidebar {
                        showSummarySidebar = false
                    } else {
                        showSummarySidebar = true
                        // Always start with smart search tab
                        sidebarType = .smartSearch
                    }
                }
            }) {
                Label {
                    Text("AI Tools")
                        .foregroundColor(themeManager.currentTheme.textColor)
                } icon: {
                    Image(systemName: "sparkles")
                        .font(.title3)
                        .foregroundColor(themeManager.currentTheme.toolbarIconColor)
                }
            }
            .help("Toggle AI tools sidebar")
            .disabled(!aiBudgetManager.canUseAI())
            .opacity(aiBudgetManager.canUseAI() ? 1.0 : 0.5)
        }
        
        ToolbarItem(placement: .automatic) {
            Button(action: { isFilePickerPresented = true }) {
                Label {
                    Text("Open PDF")
                        .foregroundColor(themeManager.currentTheme.textColor)
                } icon: {
                    Image(systemName: "doc")
                        .foregroundColor(themeManager.currentTheme.toolbarIconColor)
                }
            }
        }
        
        ToolbarItem(placement: .automatic) {
            Button(action: { showThumbnailsSidebar.toggle() }) {
                Label {
                    Text("Thumbnails")
                        .foregroundColor(themeManager.currentTheme.textColor)
                } icon: {
                    Image(systemName: "sidebar.right")
                        .font(.title3)
                        .foregroundColor(themeManager.currentTheme.toolbarIconColor)
                }
            }
            .help("Show page thumbnails")
        }
        
        ToolbarItem(placement: .automatic) {
            Button(action: { showSearchField.toggle() }) {
                Label {
                    Text("Search")
                        .foregroundColor(themeManager.currentTheme.textColor)
                } icon: {
                    Image(systemName: "magnifyingglass")
                        .foregroundColor(themeManager.currentTheme.toolbarIconColor)
                }
            }
            .help("Search in PDF")
        }
        
        ToolbarItem(placement: .automatic) {
            Button(action: onSave) {
                Label {
                    Text("Save")
                        .foregroundColor(themeManager.currentTheme.textColor)
                } icon: {
                    Image(systemName: "square.and.arrow.down")
                        .foregroundColor(themeManager.currentTheme.toolbarIconColor)
                }
            }
            .help("Save PDF")
            .disabled(!hasUnsavedChanges)
            .opacity(hasUnsavedChanges ? 1.0 : 0.5)
        }
    }
}

struct HomeToolbarView: ToolbarContent {
    @StateObject private var themeManager = ThemeManager.shared
    let streakCount: Int
    @Binding var showStreakInfo: Bool
    let onStreakInfoToggle: (Bool) -> Void
    
    var body: some ToolbarContent {
        ToolbarItem(placement: .automatic) {
            Button(action: { onStreakInfoToggle(!showStreakInfo) }) {
                Label {
                    Text("\(streakCount) Day Streak")
                        .foregroundColor(themeManager.currentTheme.textColor)
                } icon: {
                    Image(systemName: "flame.fill")
                        .foregroundColor(themeManager.currentTheme.toolbarIconColor)
                }
            }
            .popover(isPresented: $showStreakInfo) {
                VStack(alignment: .leading, spacing: 8) {
                    Text("Reading Streak")
                        .font(.headline)
                        .foregroundColor(themeManager.currentTheme.textColor)
                    
                    Text("You've been reading for \(streakCount) days in a row! Keep up the great work! 🎉")
                        .font(.subheadline)
                        .foregroundColor(themeManager.currentTheme.secondaryTextColor)
                }
                .padding()
                .frame(width: 200)
                .background(themeManager.currentTheme.backgroundColor)
            }
        }
    }
} 
 