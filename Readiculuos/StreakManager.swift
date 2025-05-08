import Foundation

class StreakManager: ObservableObject {
    static let shared = StreakManager()
    @Published private(set) var streakCount: Int = 0
    @Published private(set) var lastOpened: Date?

    private let streakKey = "streakCount"
    private let lastOpenedKey = "lastOpenedDate"

    init() {
        load()
        updateStreakIfNeeded()
    }

    func updateStreakIfNeeded() {
        let today = Calendar.current.startOfDay(for: Date())
        let last = lastOpened.map { Calendar.current.startOfDay(for: $0) }

        if last == nil || last! < today {
            if let last = last, Calendar.current.isDate(last, inSameDayAs: today.addingTimeInterval(-86400)) {
                streakCount += 1
            } else {
                streakCount = 1
            }
            lastOpened = today
            save()
        }
    }

    private func load() {
        streakCount = UserDefaults.standard.integer(forKey: streakKey)
        if let lastDate = UserDefaults.standard.object(forKey: lastOpenedKey) as? Date {
            lastOpened = lastDate
        }
    }

    private func save() {
        UserDefaults.standard.set(streakCount, forKey: streakKey)
        UserDefaults.standard.set(lastOpened, forKey: lastOpenedKey)
    }
}