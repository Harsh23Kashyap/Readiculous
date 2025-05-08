import SwiftUI

struct AIBudgetButton: ToolbarContent {
    @StateObject private var themeManager = ThemeManager.shared
    @StateObject private var aiBudgetManager = AIBudgetManager.shared
    @State private var showBudgetInfo = false
    
    var body: some ToolbarContent {
        ToolbarItem(placement: .automatic) {
            Button(action: { showBudgetInfo.toggle() }) {
                Label {
                    Text("\(aiBudgetManager.remainingCalls) AI")
                        .foregroundColor(themeManager.currentTheme.textColor)
                } icon: {
                    Image(systemName: "brain")
                        .foregroundColor(themeManager.currentTheme.toolbarIconColor)
                }
            }
            .help("AI calls remaining today")
            .popover(isPresented: $showBudgetInfo) {
                VStack(spacing: 8) {
                    Text("AI Budget")
                        .font(.headline)
                        .foregroundColor(themeManager.currentTheme.textColor)
                    
                    Text("\(aiBudgetManager.remainingCalls) calls remaining today")
                        .font(.subheadline)
                        .foregroundColor(themeManager.currentTheme.secondaryTextColor)
                    
                    Text("Resets daily at midnight")
                        .font(.caption)
                        .foregroundColor(themeManager.currentTheme.secondaryTextColor)
                }
                .padding()
                .frame(width: 200)
                .background(themeManager.currentTheme.backgroundColor)
            }
        }
    }
} 