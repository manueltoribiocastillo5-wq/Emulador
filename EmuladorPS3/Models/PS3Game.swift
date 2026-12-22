import Foundation

struct PS3Game: Identifiable, Codable, Hashable {
    var id = UUID()
    var name: String
    var storedName: String
    var fileExtension: String

    static let supportedExtensions = ["iso", "pkg", "bin"]
}
