import SwiftUI
import PDFKit
import UniformTypeIdentifiers

struct ContentView: View {
    @State private var pdfDocument: PDFDocument?
    @State private var isFilePickerPresented = false
    @State private var isDropTargeted = false
    @State private var recentPDFs: [PDFHistoryEntry] = PDFHistoryManager.shared.load()
    @State private var currentPageIndex: Int? = nil
    @State private var hoveredEntryID: UUID? = nil
    @StateObject private var streakManager = StreakManager.shared
    @StateObject private var themeManager = ThemeManager.shared
    @State private var showStreakInfo = false
    @State private var showSummarySidebar = false
    @State private var selectedText = ""
    @State private var sidebarType: SidebarType = .summary
    @State private var windowWidth: CGFloat = 800
    @State private var showThumbnailsSidebar = false
    @State private var showSearchField = false
    @State private var searchText = ""
    @State private var searchResults: [PDFSelection] = []
    @State private var currentSearchIndex = 0
    @State private var currentSearchSelection: PDFSelection?
    @State private var showSaveAlert = false
    @State private var hasUnsavedChanges = false
    @State private var pageOrder: [Int] = []
    @State private var selectedHighlightColor: Color? = nil

    var body: some View {
        ZStack {
            if let pdfDocument = pdfDocument {
                VStack(spacing: 0) {
                    if showSearchField {
                        PDFSearchView(
                            searchText: $searchText,
                            showSearchField: $showSearchField,
                            currentSearchSelection: $currentSearchSelection,
                            searchResults: searchResults,
                            currentSearchIndex: currentSearchIndex,
                            onSearchTextChange: performSearch,
                            onPreviousResult: navigateToPreviousResult,
                            onNextResult: navigateToNextResult
                        )
                    }
                    
                    HStack(spacing: 16) {
                        if showThumbnailsSidebar {
                            ThumbnailsSidebarView(
                                document: pdfDocument,
                                currentPageIndex: $currentPageIndex,
                                pageOrder: $pageOrder,
                                hasUnsavedChanges: $hasUnsavedChanges
                            )
                            .transition(.move(edge: .leading))
                        }
                        
                        PDFKitView(
                            document: pdfDocument,
                            currentPage: $currentPageIndex,
                            selectedText: $selectedText,
                            showSummarySidebar: $showSummarySidebar,
                            sidebarType: $sidebarType,
                            currentSearchSelection: $currentSearchSelection,
                            selectedHighlightColor: $selectedHighlightColor
                        )
                        .frame(width: 800)
                    
                    if showSummarySidebar {
                            SummarySidebarView(
                                selectedText: selectedText,
                                pdfDocument: pdfDocument,
                                showSummarySidebar: $showSummarySidebar
                            )
                            .transition(.move(edge: .trailing))
                    }
                }
                    .frame(width: calculateTotalWidth())
                .animation(.easeInOut, value: showSummarySidebar)
                    .animation(.easeInOut, value: showThumbnailsSidebar)
                .transition(.opacity)
                    .onChange(of: showSummarySidebar) { _ in
                        updateWindowSize()
                    }
                    .onChange(of: showThumbnailsSidebar) { _ in
                        updateWindowSize()
                    }
                }
            } else {
                VStack(alignment: .leading, spacing: 24) {
                    RecentPDFsView(
                        recentPDFs: recentPDFs,
                        hoveredEntryID: $hoveredEntryID,
                        onPDFSelected: loadPDF,
                        onEntryRemoved: removeEntry
                    )

                    DropZoneView(isTargeted: $isDropTargeted, isFilePickerPresented: $isFilePickerPresented)
                        .onDrop(of: [.pdf], isTargeted: $isDropTargeted) { providers in
                            loadPDF(from: providers)
                            return true
                        }
                }
            }
        }
        .onAppear {
            streakManager.updateStreakIfNeeded()
        }
        .toolbar {
            if pdfDocument != nil {
                PDFToolbarView(
                    showSummarySidebar: $showSummarySidebar,
                    sidebarType: $sidebarType,
                    showThumbnailsSidebar: $showThumbnailsSidebar,
                    showSearchField: $showSearchField,
                    isFilePickerPresented: $isFilePickerPresented,
                    hasUnsavedChanges: $hasUnsavedChanges,
                    selectedHighlightColor: $selectedHighlightColor,
                    onClose: closePDF,
                    onSave: savePDF,
                    streakCount: streakManager.streakCount,
                    showStreakInfo: showStreakInfo,
                    onStreakInfoToggle: { showStreakInfo = $0 },
                    selectedText: selectedText
                )
                ThemeButton()
                        } else {
                HomeToolbarView(
                    streakCount: streakManager.streakCount,
                    showStreakInfo: $showStreakInfo,
                    onStreakInfoToggle: { newValue in
                        showStreakInfo = newValue
                    }
                )
                ThemeButton()
            }
        }
        .fileImporter(
            isPresented: $isFilePickerPresented,
            allowedContentTypes: [.pdf],
            allowsMultipleSelection: false
        ) { result in
            switch result {
            case .success(let urls):
                if let url = urls.first {
                    loadPDF(from: url)
                }
            case .failure(let error):
                print("Error selecting file: \(error.localizedDescription)")
            }
        }
        .alert("Save Changes?", isPresented: $showSaveAlert) {
            Button("Save") {
                savePDF()
                performClosePDF()
            }
            Button("Don't Save") {
                performClosePDF()
            }
            Button("Cancel", role: .cancel) {
                showSaveAlert = false
            }
        } message: {
            Text("Do you want to save the changes to the PDF before closing?")
        }
        .tint(themeManager.currentTheme.primaryColor)
        .background(themeManager.currentTheme.backgroundColor)
        .foregroundColor(themeManager.currentTheme.textColor)
    }

    private func loadPDF(from providers: [NSItemProvider]) {
        guard let provider = providers.first else { return }
        provider.loadItem(forTypeIdentifier: UTType.pdf.identifier, options: nil) { item, error in
            if let url = item as? URL {
                DispatchQueue.main.async {
                    loadPDF(from: url)
                }
            }
        }
    }

    private func loadPDF(from url: URL) {
        if let document = PDFDocument(url: url) {
            self.pdfDocument = document

            if let matched = recentPDFs.first(where: { $0.fileURL == url }) {
                self.currentPageIndex = matched.lastViewedPage
            } else {
                self.currentPageIndex = nil
            }
        }
    }

    private func closePDF() {
        if hasUnsavedChanges {
            showSaveAlert = true
        } else {
            performClosePDF()
        }
    }
    
    private func performClosePDF() {
        if let doc = pdfDocument,
           let url = doc.documentURL,
           let currentPage = doc.page(at: currentPageIndex ?? 0) {

            let currentIndex = doc.index(for: currentPage)
            let entry = PDFHistoryEntry(
                fileURL: url,
                fileName: url.lastPathComponent,
                lastViewedPage: currentIndex,
                totalPages: doc.pageCount,
                timestamp: Date()
            )
            PDFHistoryManager.shared.save(entry: entry)
            recentPDFs = PDFHistoryManager.shared.load()
        }

        withAnimation(.easeInOut(duration: 0.2)) {
            self.pdfDocument = nil
            self.hasUnsavedChanges = false
            self.pageOrder = []
            // Clear search-related state
            self.searchText = ""
            self.searchResults = []
            self.currentSearchIndex = 0
            self.currentSearchSelection = nil
            self.showSearchField = false
            // Clear selected text
            self.selectedText = ""
        }
    }

    private func savePDF() {
        guard let document = pdfDocument,
              let url = document.documentURL,
              !pageOrder.isEmpty else { return }
        
        // Create a new PDF document with reordered pages
        let newDocument = PDFDocument()
        
        // Add pages in the new order
        for pageIndex in pageOrder {
            if let page = document.page(at: pageIndex) {
                newDocument.insert(page, at: newDocument.pageCount)
            }
        }
        
        // Save the new document
        if newDocument.write(to: url) {
            // Update the current document with the new one
            self.pdfDocument = newDocument
            self.hasUnsavedChanges = false
            
            // Show success feedback and close
            let alert = NSAlert()
            alert.messageText = "🎉 PDF Saved!"
            alert.informativeText = "Your document is safe and sound. ✨"
            alert.alertStyle = .informational
            alert.addButton(withTitle: "Cool")
            alert.beginSheetModal(for: NSApplication.shared.windows.first!) { _ in
                // Close the PDF and return to home screen
                self.performClosePDF()
            }
        } else {
            // Show error feedback
            let alert = NSAlert()
            alert.messageText = "Oops! 😬"
            alert.informativeText = "Couldn't save the PDF. Give it another shot. 🔄"
            alert.alertStyle = .warning
            alert.addButton(withTitle: "Got it")
            alert.runModal()
        }
    }

    private func removeEntry(_ entry: PDFHistoryEntry) {
        recentPDFs.removeAll { $0.id == entry.id }
        PDFHistoryManager.shared.saveAll(entries: recentPDFs)
    }

    private func calculateTotalWidth() -> CGFloat {
        var width: CGFloat = 800
        if showThumbnailsSidebar {
            width += 200
        }
        if showSummarySidebar {
            width += 400
        }
        return width
    }
    
    private func updateWindowSize() {
        if let window = NSApplication.shared.windows.first {
            let newWidth = calculateTotalWidth()
            let newFrame = NSRect(
                x: window.frame.origin.x,
                y: window.frame.origin.y,
                width: newWidth,
                height: window.frame.height
            )
            window.setFrame(newFrame, display: true, animate: true)
        }
    }

    private func performSearch() {
        guard let document = pdfDocument, !searchText.isEmpty else {
            searchResults = []
            currentSearchIndex = 0
            currentSearchSelection = nil
            return
        }
        
        searchResults = document.findString(searchText, withOptions: .caseInsensitive)
        currentSearchIndex = 0
        
        if let firstResult = searchResults.first {
            highlightAndNavigateTo(selection: firstResult)
        }
    }
    
    private func navigateToPreviousResult() {
        guard currentSearchIndex > 0 else { return }
        currentSearchIndex -= 1
        highlightAndNavigateTo(selection: searchResults[currentSearchIndex])
    }
    
    private func navigateToNextResult() {
        guard currentSearchIndex < searchResults.count - 1 else { return }
        currentSearchIndex += 1
        highlightAndNavigateTo(selection: searchResults[currentSearchIndex])
    }
    
    private func highlightAndNavigateTo(selection: PDFSelection) {
        if let page = selection.pages.first {
            currentPageIndex = pdfDocument?.index(for: page)
            currentSearchSelection = selection
        }
    }
}
//
//struct RecentPDFProgressBar: View {
//    let entry: PDFHistoryEntry
//    @Binding var hoveredEntryID: UUID?
//
//    var body: some View {
//        ZStack(alignment: .leading) {
//            Capsule()
//                .frame(width: 100, height: 6)
//                .opacity(0.3)
//                .foregroundColor(.gray)
//            Capsule()
//                .frame(width: 100 * CGFloat(entry.lastViewedPage + 1) / CGFloat(entry.totalPages), height: 6)
//                .foregroundColor(.green)
//            if hoveredEntryID == entry.id {
//                Text("Page \(entry.lastViewedPage + 1) of \(entry.totalPages)")
//                    .font(.caption2)
//                    .padding(4)
//                    .background(Color(NSColor.windowBackgroundColor).opacity(0.95))
//                    .cornerRadius(6)
//                    .shadow(radius: 2)
//                    .offset(y: -24)
//                    .transition(.opacity)
//            }
//        }
//        .frame(height: 6)
//        .onHover { hovering in
//            hoveredEntryID = hovering ? entry.id : nil
//        }
//    }
//}

class NonInteractivePDFView: PDFView {
    override func mouseDown(with event: NSEvent) {
        // Prevent default mouse handling
        superview?.mouseDown(with: event)
    }
    
    override func mouseDragged(with event: NSEvent) {
        // Prevent default mouse handling
        superview?.mouseDragged(with: event)
    }
    
    override func mouseUp(with event: NSEvent) {
        // Prevent default mouse handling
        superview?.mouseUp(with: event)
    }
}

struct PDFThumbnailView: NSViewRepresentable {
    let page: PDFPage
    
    func makeNSView(context: Context) -> NonInteractivePDFView {
        let pdfView = NonInteractivePDFView()
        pdfView.document = page.document
        pdfView.go(to: page)
        pdfView.autoScales = true
        pdfView.displayMode = .singlePage
        pdfView.displayBox = .mediaBox
        pdfView.backgroundColor = .clear
        return pdfView
    }
    
    func updateNSView(_ nsView: NonInteractivePDFView, context: Context) {
        nsView.go(to: page)
    }
}

struct ThumbnailsSidebarView: View {
    let document: PDFDocument
    @Binding var currentPageIndex: Int?
    @State private var draggedPageIndex: Int?
    @Binding var pageOrder: [Int]
    @Binding var hasUnsavedChanges: Bool

    var body: some View {
        ScrollView {
            LazyVStack(spacing: 8) {
                ForEach(pageOrder.isEmpty ? Array(0..<document.pageCount) : pageOrder, id: \.self) { index in
                    if let page = document.page(at: index) {
                        PDFThumbnailView(page: page)
                            .frame(height: 100)
                            .overlay(
                                RoundedRectangle(cornerRadius: 4)
                                    .stroke(currentPageIndex == index ? Color.accentColor : Color.clear, lineWidth: 2)
                            )
                            .padding(.horizontal, 8)
                            .contentShape(Rectangle())
                            .onTapGesture {
                                currentPageIndex = index
                            }
                            .onDrag {
                                draggedPageIndex = index
                                return NSItemProvider(object: String(index) as NSString)
                            }
                            .onDrop(of: [.text], delegate: DropViewDelegate(
                                item: index,
                                items: $pageOrder,
                                draggedItem: $draggedPageIndex,
                                document: document,
                                hasUnsavedChanges: $hasUnsavedChanges
                            ))
                            .opacity(draggedPageIndex == index ? 0.5 : 1.0)
                    }
                }
            }
            .padding(.vertical, 8)
        }
        .frame(width: 200)
        .background(Color(NSColor.windowBackgroundColor))
        .onAppear {
            // Initialize page order
            if pageOrder.isEmpty {
                pageOrder = Array(0..<document.pageCount)
            }
        }
    }
}

struct DropViewDelegate: DropDelegate {
    let item: Int
    @Binding var items: [Int]
    @Binding var draggedItem: Int?
    let document: PDFDocument
    @Binding var hasUnsavedChanges: Bool
    
    func performDrop(info: DropInfo) -> Bool {
        guard let draggedItem = draggedItem else { return false }
        
        if draggedItem != item {
            let from = items.firstIndex(of: draggedItem)!
            let to = items.firstIndex(of: item)!
            
            DispatchQueue.main.async {
                withAnimation {
                    if items[to] != draggedItem {
                        items.move(fromOffsets: IndexSet(integer: from),
                                 toOffset: to > from ? to + 1 : to)
                        hasUnsavedChanges = true
                    }
                }
            }
        }
        
        DispatchQueue.main.async {
            self.draggedItem = nil
        }
        return true
    }
    
    func dropEntered(info: DropInfo) {
        guard let draggedItem = draggedItem else { return }
        
        if draggedItem != item {
            let from = items.firstIndex(of: draggedItem)!
            let to = items.firstIndex(of: item)!
            
            DispatchQueue.main.async {
                withAnimation {
                    if items[to] != draggedItem {
                        items.move(fromOffsets: IndexSet(integer: from),
                                 toOffset: to > from ? to + 1 : to)
                        hasUnsavedChanges = true
                    }
                }
            }
        }
    }
    
    func dropUpdated(info: DropInfo) -> DropProposal? {
        return DropProposal(operation: .move)
    }
}
