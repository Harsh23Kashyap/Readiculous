import Foundation

class AIBudgetManager: ObservableObject {
    static let shared = AIBudgetManager()
    
    @Published var remainingCalls: Int {
        didSet {
            UserDefaults.standard.set(remainingCalls, forKey: "aiRemainingCalls")
            UserDefaults.standard.set(Date(), forKey: "lastResetDate")
        }
    }
    
    private let maxDailyCalls = 10
    
    private init() {
        // Check if we need to reset the counter (new day)
        if let lastResetDate = UserDefaults.standard.object(forKey: "lastResetDate") as? Date {
            if !Calendar.current.isDateInToday(lastResetDate) {
                // Reset for new day
                remainingCalls = maxDailyCalls
            } else {
                // Use saved value
                remainingCalls = UserDefaults.standard.integer(forKey: "aiRemainingCalls")
                if remainingCalls == 0 {
                    remainingCalls = maxDailyCalls
                }
            }
        } else {
            // First time setup
            remainingCalls = maxDailyCalls
        }
    }
    
    func useAICall() -> Bool {
        guard remainingCalls > 0 else { return false }
        remainingCalls -= 1
        return true
    }
    
    func canUseAI() -> Bool {
        return remainingCalls > 0
    }
    
    func resetForNewDay() {
        remainingCalls = maxDailyCalls
    }
} 