//
//  PDFHistoryManager.swift
//  Readiculuos
//
//  Created by Harsh Kashyap on 5/4/25.
//

// PDFHistoryManager.swift
import Foundation

class PDFHistoryManager {
    static let shared = PDFHistoryManager()
    private let key = "recentPDFs"

    func save(entry: PDFHistoryEntry) {
        var entries = load()
        if let index = entries.firstIndex(where: { $0.fileURL == entry.fileURL }) {
            entries.remove(at: index)
        }
        entries.insert(entry, at: 0)
        if entries.count > 5 { entries.removeLast() }
        if let data = try? JSONEncoder().encode(entries) {
            UserDefaults.standard.set(data, forKey: key)
        }
    }

    func load() -> [PDFHistoryEntry] {
        guard let data = UserDefaults.standard.data(forKey: key),
              let entries = try? JSONDecoder().decode([PDFHistoryEntry].self, from: data) else {
            return []
        }
        return entries
    }

    func remove(entry: PDFHistoryEntry) {
        var entries = load()
        entries.removeAll { $0.fileURL == entry.fileURL }
        if let data = try? JSONEncoder().encode(entries) {
            UserDefaults.standard.set(data, forKey: key)
        }
    }

    func saveAll(entries: [PDFHistoryEntry]) {
        if let data = try? JSONEncoder().encode(entries) {
            UserDefaults.standard.set(data, forKey: key)
        }
    }
}
