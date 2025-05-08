import SwiftUI

struct ThemeButton: ToolbarContent {
    @StateObject private var themeManager = ThemeManager.shared
    @State private var showThemeSelector = false
    
    var body: some ToolbarContent {
        ToolbarItem(placement: .automatic) {
            Button(action: { showThemeSelector.toggle() }) {
                Label {
                    Text("Theme")
                        .foregroundColor(themeManager.currentTheme.textColor)
                } icon: {
                    Image(systemName: themeManager.currentTheme.icon)
                        .font(.title3)
                        .foregroundColor(themeManager.currentTheme.toolbarIconColor)
                }
            }
            .help("Change app theme")
            .popover(isPresented: $showThemeSelector) {
                ThemeSelectorView()
                   
                    .frame(width: 280, height: 160)
                    .padding(12)
                    .background(themeManager.currentTheme.backgroundColor)
            }
            .background(themeManager.currentTheme.backgroundColor)
        }
    }
}

struct ThemeSelectorView: View {
    @StateObject private var themeManager = ThemeManager.shared
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text("Choose Your Vibe")
                    .font(.subheadline)
                    .foregroundColor(themeManager.currentTheme.textColor)
                Spacer()
                Button(action: { dismiss() }) {
                    Image(systemName: "xmark.circle.fill")
                        .foregroundColor(themeManager.currentTheme.secondaryTextColor)
                }
                .buttonStyle(PlainButtonStyle())
            }
            
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 8) {
                    ForEach(AppTheme.allCases) { theme in
                        ThemeCard(
                            theme: theme,
                            isSelected: themeManager.currentTheme == theme,
                            onSelect: {
                                withAnimation(.spring()) {
                                    themeManager.currentTheme = theme
                                }
                            }
                        )
                    }
                }
                .padding(.vertical, 4)
            }
        }
        .background(themeManager.currentTheme.backgroundColor)
    }
     
}

struct ThemeCard: View {
    let theme: AppTheme
    let isSelected: Bool
    let onSelect: () -> Void
    
    var body: some View {
        Button(action: onSelect) {
            VStack(spacing: 6) {
                Image(systemName: theme.icon)
                    .font(.system(size: 18))
                    .foregroundColor(theme.primaryColor)
                
                Text(theme.rawValue)
                    .font(.caption)
                    .foregroundColor(theme.textColor)
                
                HStack(spacing: 4) {
                    Circle()
                        .fill(theme.primaryColor)
                        .frame(width: 6, height: 6)
                    Circle()
                        .fill(theme.secondaryColor)
                        .frame(width: 6, height: 6)
                }
            }
            .frame(width: 70, height: 80)
            .background(
                RoundedRectangle(cornerRadius: 10)
                    .fill(theme.backgroundColor)
                    .shadow(color: theme.primaryColor.opacity(0.2), radius: 4, x: 0, y: 2)
            )
            .overlay(
                RoundedRectangle(cornerRadius: 10)
                    .stroke(isSelected ? theme.primaryColor : Color.clear, lineWidth: 1.5)
            )
        }
        .buttonStyle(PlainButtonStyle())
    }
} 
