//
//  DropZone.swift
//  Readiculuos
//
//  Created by Harsh Kashyap on 5/4/25.
//

// DropZoneView.swift
import SwiftUI

struct DropZoneView: View {
    @Binding var isTargeted: Bool
    @Binding var isFilePickerPresented: Bool // Binding to control file picker presentation

    // Array of possible system icon names
    private let iconNames = ["doc.fill", "folder.fill", "tray.fill", "archivebox.fill", "envelope.fill"]

    // Function to randomly select an icon name
    private func randomIconName() -> String {
        return iconNames.randomElement() ?? "doc.fill"
    }

    var body: some View {
        VStack(spacing: 20) {
            // Use a randomly selected icon name
            Image(systemName: randomIconName())
                .font(.system(size: 60))
                .foregroundColor(.gray)

            Text("Drag & Drop PDF here")
                .font(.title2)
                .foregroundColor(.gray)

            Text("or")
                .font(.body)
                .foregroundColor(.gray)

            Text("Click the Open button in the toolbar")
                .font(.body)
                .foregroundColor(.gray)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(
            RoundedRectangle(cornerRadius: 12)
                .fill(isTargeted ? Color.gray.opacity(0.1) : Color.clear)
                .overlay(
                    RoundedRectangle(cornerRadius: 12)
                        .stroke(style: StrokeStyle(lineWidth: 2, dash: [5]))
                        .foregroundColor(.gray.opacity(0.5))
                )
        )
        .padding(40)
        .contentShape(Rectangle()) // Make the entire area tappable
        .onTapGesture {
            isFilePickerPresented = true // Open the file picker when tapped
        }
    }
}
