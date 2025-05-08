//
//  PDFKitView.swift
//  Readiculuos
//
//  Created by Harsh Kashyap on 5/4/25.
//

// PDFKitView.swift
import SwiftUI
import PDFKit

struct PDFKitView: NSViewRepresentable {
    let document: PDFDocument
    @Binding var currentPage: Int?
    @Binding var selectedText: String
    @Binding var showSummarySidebar: Bool
    @Binding var sidebarType: SidebarType
    @Binding var currentSearchSelection: PDFSelection?
    @Binding var selectedHighlightColor: Color?

    func makeCoordinator() -> Coordinator {
        Coordinator(self)
    }

    func makeNSView(context: Context) -> PDFView {
        let pdfView = PDFView()
        pdfView.document = document
        pdfView.autoScales = true
        pdfView.displayMode = .singlePage
        pdfView.displayBox = .mediaBox
        
        // Set up selection handling
        pdfView.delegate = context.coordinator

        // Go to the last viewed page
        let pageIndex = currentPage ?? 0
        if let page = document.page(at: pageIndex) {
            pdfView.go(to: page)
        }

        // Listen for page changes
        NotificationCenter.default.addObserver(
            context.coordinator,
            selector: #selector(Coordinator.pageChanged(_:)),
            name: .PDFViewPageChanged,
            object: pdfView
        )
        
        // Listen for selection changes
        NotificationCenter.default.addObserver(
            context.coordinator,
            selector: #selector(Coordinator.selectionChanged(_:)),
            name: .PDFViewSelectionChanged,
            object: pdfView
        )

        context.coordinator.pdfView = pdfView
        context.coordinator.document = document
        context.coordinator.currentPage = $currentPage

        return pdfView
    }

    func updateNSView(_ nsView: PDFView, context: Context) {
        if let pageIndex = currentPage {
            nsView.go(to: document.page(at: pageIndex) ?? document.page(at: 0)!)
        }
        
        // Handle search result highlighting
        if let selection = currentSearchSelection {
            nsView.setCurrentSelection(selection, animate: true)
            nsView.scrollSelectionToVisible(nil)
            
            // Clear previous highlights
            nsView.clearSelection()
            
            // Add highlight annotation
            if let page = selection.pages.first {
                let highlight = PDFAnnotation(bounds: selection.bounds(for: page), forType: .highlight, withProperties: nil)
                highlight.color = .yellow.withAlphaComponent(0.3)
                page.addAnnotation(highlight)
                
                // Remove highlight after animation
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
                    page.removeAnnotation(highlight)
                }
            }
        }
        
        // Handle text highlighting
        if let color = selectedHighlightColor,
           let selection = nsView.currentSelection,
           let page = selection.pages.first {
            
            // Check if the selection already has a highlight
            let bounds = selection.bounds(for: page)
            let existingAnnotations = page.annotations.filter { annotation in
                annotation.type == PDFAnnotationSubtype.highlight.rawValue && annotation.bounds.intersects(bounds)
            }
            
            if existingAnnotations.isEmpty {
                // Only add highlight if there isn't one already
                let highlight = PDFAnnotation(bounds: bounds, forType: .highlight, withProperties: nil)
                
                // Use lighter colors with lower opacity
                let nsColor: NSColor
                switch color {
                case .pink:
                    nsColor = NSColor(red: 1.0, green: 0.8, blue: 0.8, alpha: 0.2)
                case .yellow:
                    nsColor = NSColor(red: 1.0, green: 0.95, blue: 0.7, alpha: 0.2)
                case .green:
                    nsColor = NSColor(red: 0.8, green: 0.95, blue: 0.8, alpha: 0.2)
                case .blue:
                    nsColor = NSColor(red: 0.8, green: 0.9, blue: 1.0, alpha: 0.2)
                default:
                    nsColor = NSColor(color).withAlphaComponent(0.2)
                }
                
                highlight.color = nsColor
                
                // Set the annotation to be saved
                highlight.shouldDisplay = true
                highlight.shouldPrint = true
                
                // Add the highlight to the page
                page.addAnnotation(highlight)
                
                // Ensure the document is marked as modified
                document.write(to: document.documentURL ?? URL(fileURLWithPath: ""))
            }
            
            selectedHighlightColor = nil // Reset the color after highlighting
        }
    }

    class Coordinator: NSObject, PDFViewDelegate {
        var parent: PDFKitView
        weak var pdfView: PDFView?
        weak var document: PDFDocument?
        var currentPage: Binding<Int?>?

        init(_ parent: PDFKitView) {
            self.parent = parent
        }

        @objc func pageChanged(_ notification: Notification) {
            if let pdfView = notification.object as? PDFView {
                parent.currentPage = pdfView.currentPage.map { parent.document.index(for: $0) }
            }
        }
        
        @objc func selectionChanged(_ notification: Notification) {
            if let pdfView = notification.object as? PDFView,
               let selection = pdfView.currentSelection {
            parent.selectedText = selection.string ?? ""
            }
        }
    }
}
