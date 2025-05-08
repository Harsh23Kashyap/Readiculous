import SwiftUI

enum AppTheme: String, CaseIterable, Identifiable {
    case defaultTheme = "Default"
    case vaporwave = "Vaporwave"
    case cyberpunk = "Cyberpunk"
    case retro = "Retro"
    case neon = "Neon"
    
    var id: String { rawValue }
    
    var primaryColor: Color {
        switch self {
        case .defaultTheme: return .accentColor
        case .vaporwave: return Color(red: 0.98, green: 0.31, blue: 0.78)
        case .cyberpunk: return Color(red: 0.0, green: 0.98, blue: 0.6)
        case .retro: return Color(red: 0.95, green: 0.77, blue: 0.06)
        case .neon: return Color(red: 0.0, green: 0.98, blue: 1.0)
        }
    }
    
    var secondaryColor: Color {
        switch self {
        case .defaultTheme: return .secondary
        case .vaporwave: return Color(red: 0.0, green: 0.98, blue: 0.98)
        case .cyberpunk: return Color(red: 0.98, green: 0.0, blue: 0.6)
        case .retro: return Color(red: 0.98, green: 0.4, blue: 0.0)
        case .neon: return Color(red: 0.98, green: 0.0, blue: 0.98)
        }
    }
    
    var backgroundColor: Color {
        switch self {
        case .defaultTheme: return Color(NSColor.windowBackgroundColor)
        case .vaporwave: return Color(red: 0.1, green: 0.1, blue: 0.2)
        case .cyberpunk: return Color(red: 0.05, green: 0.05, blue: 0.1)
        case .retro: return Color(red: 0.95, green: 0.95, blue: 0.9)
        case .neon: return Color(red: 0.05, green: 0.05, blue: 0.1)
        }
    }
    
    var textColor: Color {
        switch self {
        case .defaultTheme: return .primary
        case .vaporwave: return .white
        case .cyberpunk: return .white
        case .retro: return Color(red: 0.2, green: 0.2, blue: 0.2)
        case .neon: return .white
        }
    }
    
    var secondaryTextColor: Color {
        switch self {
        case .defaultTheme: return .secondary
        case .vaporwave: return Color(red: 0.8, green: 0.8, blue: 1.0)
        case .cyberpunk: return Color(red: 0.8, green: 1.0, blue: 0.8)
        case .retro: return Color(red: 0.4, green: 0.3, blue: 0.2)
        case .neon: return Color(red: 0.8, green: 0.8, blue: 1.0)
        }
    }
    
    var toolbarIconColor: Color {
        switch self {
        case .defaultTheme: return .accentColor
        case .vaporwave: return Color(red: 0.98, green: 0.31, blue: 0.78)
        case .cyberpunk: return Color(red: 0.0, green: 0.98, blue: 0.6)
        case .retro: return .black
        case .neon: return Color(red: 0.0, green: 0.98, blue: 1.0)
        }
    }
    
    var icon: String {
        "paintpalette"
    }
}

class ThemeManager: ObservableObject {
    static let shared = ThemeManager()
    
    @Published var currentTheme: AppTheme {
        didSet {
            UserDefaults.standard.set(currentTheme.rawValue, forKey: "selectedTheme")
        }
    }
    
    private init() {
        if let savedTheme = UserDefaults.standard.string(forKey: "selectedTheme"),
           let theme = AppTheme(rawValue: savedTheme) {
            currentTheme = theme
        } else {
            currentTheme = .defaultTheme
        }
    }
} 
