import SwiftUI

extension Color {
    init(_ colorName: String) {
        switch colorName.lowercased() {
        case "blue":
            self = .blue
        case "green":
            self = .green
        case "orange":
            self = .orange
        case "purple":
            self = .purple
        case "pink":
            self = .pink
        case "red":
            self = .red
        case "yellow":
            self = .yellow
        case "indigo":
            self = .indigo
        default:
            self = .blue
        }
    }
}

