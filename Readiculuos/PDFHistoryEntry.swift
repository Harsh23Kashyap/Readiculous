// PDFHistoryEntry.swift
import Foundation

struct PDFHistoryEntry: Identifiable, Codable, Equatable {
    let id: UUID
    let fileURL: URL
    let fileName: String
    let lastViewedPage: Int
    let totalPages: Int
    let timestamp: Date

    init(id: UUID = UUID(), fileURL: URL, fileName: String, lastViewedPage: Int, totalPages: Int, timestamp: Date) {
        self.id = id
        self.fileURL = fileURL
        self.fileName = fileName
        self.lastViewedPage = lastViewedPage
        self.totalPages = totalPages
        self.timestamp = timestamp
    }
}
