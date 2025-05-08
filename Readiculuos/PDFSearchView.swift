import SwiftUI
import PDFKit

struct PDFSearchView: View {
    @Binding var searchText: String
    @Binding var showSearchField: Bool
    @Binding var currentSearchSelection: PDFSelection?
    let searchResults: [PDFSelection]
    let currentSearchIndex: Int
    let onSearchTextChange: () -> Void
    let onPreviousResult: () -> Void
    let onNextResult: () -> Void
    
    var body: some View {
        HStack {
            TextField("Search in PDF", text: $searchText)
                .textFieldStyle(RoundedBorderTextFieldStyle())
                .onChange(of: searchText) { _ in
                    onSearchTextChange()
                }
            
            if !searchResults.isEmpty {
                Text("\(currentSearchIndex + 1) of \(searchResults.count)")
                    .foregroundColor(.secondary)
                
                Button(action: onPreviousResult) {
                    Image(systemName: "chevron.up")
                }
                .disabled(currentSearchIndex <= 0)
                
                Button(action: onNextResult) {
                    Image(systemName: "chevron.down")
                }
                .disabled(currentSearchIndex >= searchResults.count - 1)
            }
            
            Button(action: { 
                showSearchField = false
                currentSearchSelection = nil
            }) {
                Image(systemName: "xmark")
            }
        }
        .padding(8)
        .background(Color(NSColor.windowBackgroundColor))
    }
} 