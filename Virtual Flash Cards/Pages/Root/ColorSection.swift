import SwiftUI
import SwiftData
import PencilKit

struct ColorSection: Identifiable {
    let id = UUID()
    var sectionName: String
    var colors: [UIColor]
}