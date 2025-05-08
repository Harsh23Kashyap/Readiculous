import Foundation
import PDFKit

class OpenAIService: ObservableObject {
    static let shared = OpenAIService(apiKey: "sk-proj-0123456789abcdef0123456789abcdef")
    private let aiBudgetManager = AIBudgetManager.shared
    
    @Published var summary: String = ""
    @Published var isLoading: Bool = false
    @Published var error: String?
    
    private let apiKey: String
    private let baseURL = "https://api.openai.com/v1/chat/completions"
    private let maxRetries = 3
    private let retryDelay: TimeInterval = 1.0
    
    init(apiKey: String) {
        self.apiKey = apiKey
    }
    
    func askQuestion(for text: String, question: String) async throws -> String {
        guard aiBudgetManager.useAICall() else {
            throw AIError.budgetExceeded
        }
        
        await MainActor.run { isLoading = true }
        
        for attempt in 1...maxRetries {
            do {
                let prompt = """
                You are an expert in reading and analyzing PDF documents. I will provide you with a section of a PDF and a specific question related to that section. Your task is to provide a clear and concise answer to the question based on the provided text. Focus on extracting relevant information and context to answer the question accurately.
                
                Text: \(text)
                
                Question: \(question)
                """
                
                let requestBody: [String: Any] = [
                    "model": "gpt-3.5-turbo",
                    "messages": [
                        ["role": "user", "content": prompt]
                    ],
                    "temperature": 0.7,
                    "max_tokens": 500
                ]
                
                let jsonData = try JSONSerialization.data(withJSONObject: requestBody)
                
                guard let url = URL(string: baseURL) else {
                    throw NSError(domain: "OpenAIService", code: -1, userInfo: [NSLocalizedDescriptionKey: "Invalid URL"])
                }
                
                var request = URLRequest(url: url)
                request.httpMethod = "POST"
                request.setValue("application/json", forHTTPHeaderField: "Content-Type")
                request.setValue("Bearer \(apiKey)", forHTTPHeaderField: "Authorization")
                request.httpBody = jsonData
                
                let (data, response) = try await URLSession.shared.data(for: request)
                
                guard let httpResponse = response as? HTTPURLResponse else {
                    throw NSError(domain: "OpenAIService", code: -2, userInfo: [NSLocalizedDescriptionKey: "Invalid response"])
                }
                
                if httpResponse.statusCode == 200 {
                    let response = try JSONDecoder().decode(OpenAIResponse.self, from: data)
                    if let content = response.choices.first?.message.content {
                        await MainActor.run {
                            self.isLoading = false
                            self.error = nil
                        }
                        return content
                    } else {
                        throw NSError(domain: "OpenAIService", code: -3, userInfo: [NSLocalizedDescriptionKey: "No content in response"])
                    }
                } else {
                    throw NSError(domain: "OpenAIService", code: httpResponse.statusCode, userInfo: [NSLocalizedDescriptionKey: "HTTP Error: \(httpResponse.statusCode)"])
                }
            } catch {
                if attempt == maxRetries {
                    await MainActor.run {
                        self.error = error.localizedDescription
                        self.isLoading = false
                    }
                    throw error
                }
                try? await Task.sleep(nanoseconds: UInt64(retryDelay * Double(NSEC_PER_SEC)))
            }
        }
        
        throw NSError(domain: "OpenAIService", code: -4, userInfo: [NSLocalizedDescriptionKey: "Max retries exceeded"])
    }
    
    func generateSummary(for text: String) async throws -> String {
        guard aiBudgetManager.useAICall() else {
            throw AIError.budgetExceeded
        }
        
        await MainActor.run { isLoading = true }
        
        for attempt in 1...maxRetries {
            do {
                let prompt = """
                You are an expert in reading and summarizing PDF documents. I will provide you with a section of a PDF. Your task is to extract the core ideas and summarize it in a concise and informative way. Focus on identifying key points, main arguments, and relevant context, while avoiding unnecessary repetition or minor details. Keep the tone professional and clear. 
                Make sure you only give a summary of the text, not the entire text.
                
                \(text)
                """
                
                let requestBody: [String: Any] = [
                    "model": "gpt-3.5-turbo",
                    "messages": [
                        ["role": "user", "content": prompt]
                    ],
                    "temperature": 0.7,
                    "max_tokens": 500
                ]
                
                let jsonData = try JSONSerialization.data(withJSONObject: requestBody)
                
                guard let url = URL(string: baseURL) else {
                    throw NSError(domain: "OpenAIService", code: -1, userInfo: [NSLocalizedDescriptionKey: "Invalid URL"])
                }
                
                var request = URLRequest(url: url)
                request.httpMethod = "POST"
                request.setValue("application/json", forHTTPHeaderField: "Content-Type")
                request.setValue("Bearer \(apiKey)", forHTTPHeaderField: "Authorization")
                request.httpBody = jsonData
                
                let (data, response) = try await URLSession.shared.data(for: request)
                
                guard let httpResponse = response as? HTTPURLResponse else {
                    throw NSError(domain: "OpenAIService", code: -2, userInfo: [NSLocalizedDescriptionKey: "Invalid response"])
                }
                
                if httpResponse.statusCode == 200 {
                    let response = try JSONDecoder().decode(OpenAIResponse.self, from: data)
                    if let content = response.choices.first?.message.content {
                        await MainActor.run {
                            self.summary = content
                            self.isLoading = false
                            self.error = nil
                        }
                        return content
                    } else {
                        throw NSError(domain: "OpenAIService", code: -3, userInfo: [NSLocalizedDescriptionKey: "No content in response"])
                    }
                } else {
                    throw NSError(domain: "OpenAIService", code: httpResponse.statusCode, userInfo: [NSLocalizedDescriptionKey: "HTTP Error: \(httpResponse.statusCode)"])
                }
            } catch {
                if attempt == maxRetries {
                    await MainActor.run {
                        self.error = error.localizedDescription
                        self.isLoading = false
                    }
                    throw error
                }
                try? await Task.sleep(nanoseconds: UInt64(retryDelay * Double(NSEC_PER_SEC)))
            }
        }
        
        throw NSError(domain: "OpenAIService", code: -4, userInfo: [NSLocalizedDescriptionKey: "Max retries exceeded"])
    }
    
    func getSmartAnswer(pdfPath: String, query: String) async throws -> String {
        guard aiBudgetManager.useAICall() else {
            throw AIError.budgetExceeded
        }
        
        await MainActor.run { isLoading = true }
        
        for attempt in 1...maxRetries {
            do {
                let process = Process()
                process.executableURL = URL(fileURLWithPath: "/Users/Harsh/Projects/Dennis Labs/DietNerd/Github/DietNerdV2/dietnerd-backend/myenv/bin/python")
                
                // Get the absolute path to the project directory
                let projectPath = FileManager.default.currentDirectoryPath
                let pythonPath = URL(fileURLWithPath: #file).deletingLastPathComponent().path
                process.arguments = ["-c", """
                import sys
                import os
                # Ensure the project path is added to the system path
                project_path = os.path.abspath('\(projectPath)')
                python_path = os.path.abspath('\(pythonPath)')
                
                if project_path not in sys.path:
                    sys.path.append(project_path)
                try:
                    os.chdir(python_path)
                    from semantic_search import get_answer_from_pdf
                    print(get_answer_from_pdf('\(pdfPath)', '\(query)'))
                except ModuleNotFoundError as e:
                    print(f"ModuleNotFoundError: {e}")
                """]
                
                let pipe = Pipe()
                process.standardOutput = pipe
                process.standardError = pipe
                
                try process.run()
                process.waitUntilExit()
                
                let data = pipe.fileHandleForReading.readDataToEndOfFile()
                let output = String(data: data, encoding: .utf8)?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
                
                if process.terminationStatus == 0 {
                    return output
                } else {
                    throw NSError(domain: "SmartSearch", code: Int(process.terminationStatus), userInfo: [NSLocalizedDescriptionKey: "Technical difficulties encountered. Please try again later."])
                }
            } catch {
                if attempt == maxRetries {
                    throw error
                }
                try await Task.sleep(nanoseconds: UInt64(retryDelay * 1_000_000_000))
            }
        }
        
        throw NSError(domain: "SmartSearch", code: -1, userInfo: [NSLocalizedDescriptionKey: "Failed to get answer after \(maxRetries) attempts"])
    }
    
    func getSummary(for pdf: PDFDocument) async throws -> String {
        guard aiBudgetManager.useAICall() else {
            throw AIError.budgetExceeded
        }
        
        let projectPath = "/Users/Harsh/Projects/Readiculous/Readiculuos"
        let pdfPath = pdf.documentURL?.path ?? ""
        
        let process = Process()
        process.executableURL = URL(fileURLWithPath: "/usr/bin/python3")
        process.arguments = [
            "\(projectPath)/semantic_search.py",
            "summarize",
            pdfPath
        ]
        
        let outputPipe = Pipe()
        process.standardOutput = outputPipe
        
        try process.run()
        process.waitUntilExit()
        
        let outputData = outputPipe.fileHandleForReading.readDataToEndOfFile()
        guard let output = String(data: outputData, encoding: .utf8) else {
            throw AIError.invalidResponse
        }
        
        return output.trimmingCharacters(in: .whitespacesAndNewlines)
    }
    
    func getAnswer(for question: String, in pdf: PDFDocument) async throws -> String {
        guard aiBudgetManager.useAICall() else {
            throw AIError.budgetExceeded
        }
        
        let projectPath = "/Users/Harsh/Projects/Readiculous/Readiculuos"
        let pdfPath = pdf.documentURL?.path ?? ""
        
        let process = Process()
        process.executableURL = URL(fileURLWithPath: "/usr/bin/python3")
        process.arguments = [
            "\(projectPath)/semantic_search.py",
            "ask",
            pdfPath,
            question
        ]
        
        let outputPipe = Pipe()
        process.standardOutput = outputPipe
        
        try process.run()
        process.waitUntilExit()
        
        let outputData = outputPipe.fileHandleForReading.readDataToEndOfFile()
        guard let output = String(data: outputData, encoding: .utf8) else {
            throw AIError.invalidResponse
        }
        
        return output.trimmingCharacters(in: .whitespacesAndNewlines)
    }
    
    func getSmartAnswer(for question: String, in pdf: PDFDocument) async throws -> String {
        guard aiBudgetManager.useAICall() else {
            throw AIError.budgetExceeded
        }
        
        let projectPath = "/Users/Harsh/Projects/Readiculous/Readiculuos"
        let pdfPath = pdf.documentURL?.path ?? ""
        
        let process = Process()
        process.executableURL = URL(fileURLWithPath: "/usr/bin/python3")
        process.arguments = [
            "\(projectPath)/semantic_search.py",
            "smart_ask",
            pdfPath,
            question
        ]
        
        let outputPipe = Pipe()
        process.standardOutput = outputPipe
        
        try process.run()
        process.waitUntilExit()
        
        let outputData = outputPipe.fileHandleForReading.readDataToEndOfFile()
        guard let output = String(data: outputData, encoding: .utf8) else {
            throw AIError.invalidResponse
        }
        
        return output.trimmingCharacters(in: .whitespacesAndNewlines)
    }
    
    func getMindMap(for pdf: PDFDocument) async throws -> String {
        guard aiBudgetManager.useAICall() else {
            throw AIError.budgetExceeded
        }
        
        let projectPath = "/Users/Harsh/Projects/Readiculous/Readiculuos"
        let pdfPath = pdf.documentURL?.path ?? ""
        
        let process = Process()
        process.executableURL = URL(fileURLWithPath: "/usr/bin/python3")
        process.arguments = [
            "\(projectPath)/semantic_search.py",
            "mindmap",
            pdfPath
        ]
        
        let outputPipe = Pipe()
        process.standardOutput = outputPipe
        
        try process.run()
        process.waitUntilExit()
        
        let outputData = outputPipe.fileHandleForReading.readDataToEndOfFile()
        guard let output = String(data: outputData, encoding: .utf8) else {
            throw AIError.invalidResponse
        }
        
        return output.trimmingCharacters(in: .whitespacesAndNewlines)
    }
}

struct OpenAIResponse: Codable {
    let choices: [Choice]
    
    struct Choice: Codable {
        let message: Message
    }
    
    struct Message: Codable {
        let content: String
    }
}

struct OpenAIError: Codable {
    let error: ErrorMessage
    
    struct ErrorMessage: Codable {
        let message: String
    }
} 

enum AIError: Error {
    case invalidResponse
    case apiError(String)
    case budgetExceeded
} 
