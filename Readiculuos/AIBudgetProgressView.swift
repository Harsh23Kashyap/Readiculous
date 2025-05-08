import SwiftUI

struct AIBudgetProgressView: View {
    @StateObject private var themeManager = ThemeManager.shared
    @StateObject private var aiBudgetManager = AIBudgetManager.shared
    @State private var showBudgetInfo = false
    
    var body: some View {
        Button(action: { showBudgetInfo.toggle() }) {
            Label {
                Text("\(aiBudgetManager.remainingCalls)")
                    .font(.subheadline)
                    .foregroundColor(themeManager.currentTheme.textColor)
            } icon: {
                Image(systemName: "creditcard.fill")
                    .foregroundColor(themeManager.currentTheme.toolbarIconColor)
            }
        }
        .buttonStyle(PlainButtonStyle())
        .help("AI calls remaining today")
        .popover(isPresented: $showBudgetInfo) {
            VStack(spacing: 12) {
                Text("AI Budget")
                    .font(.headline)
                    .foregroundColor(themeManager.currentTheme.textColor)
                
                // Progress bar
                VStack(spacing: 8) {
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
                    
                    HStack {
                        Text("0")
                            .font(.caption)
                            .foregroundColor(themeManager.currentTheme.secondaryTextColor)
                        Spacer()
                        Text("10")
                            .font(.caption)
                            .foregroundColor(themeManager.currentTheme.secondaryTextColor)
                    }
                }
                .frame(width: 200)
                
                Text("\(aiBudgetManager.remainingCalls) calls remaining today")
                    .font(.subheadline)
                    .foregroundColor(themeManager.currentTheme.secondaryTextColor)
                
                Text("Resets daily at midnight")
                    .font(.caption)
                    .foregroundColor(themeManager.currentTheme.secondaryTextColor)
            }
            .padding()
            .frame(width: 240)
            .background(themeManager.currentTheme.backgroundColor)
        }
    }
} 