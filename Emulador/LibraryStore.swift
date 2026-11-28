import Foundation
import UniformTypeIdentifiers
import Combine

struct GameItem: Identifiable, Codable, Equatable {
    let id: UUID
    let name: String
    let fileName: String
    let fileExtension: String

    init(id: UUID = UUID(), name: String, fileName: String, fileExtension: String) {
        self.id = id
        self.name = name
        self.fileName = fileName
        self.fileExtension = fileExtension
    }
}

@MainActor
final class GameLibraryStore: ObservableObject {
    @Published private(set) var games: [GameItem] = []

    static let supportedTypes: [UTType] = [
        UTType(filenameExtension: "iso") ?? .data,
        UTType(filenameExtension: "cso") ?? .data,
        UTType(filenameExtension: "pbp") ?? .data
    ]

    private let fileManager = FileManager.default
    private let gamesDirectory: URL
    private let catalogURL: URL

    init() {
        let documents = fileManager.urls(for: .documentDirectory, in: .userDomainMask)[0]
        gamesDirectory = documents.appendingPathComponent("Games", isDirectory: true)
        catalogURL = documents.appendingPathComponent("games.json")
        try? fileManager.createDirectory(at: gamesDirectory, withIntermediateDirectories: true)
        loadCatalog()
    }

    func importGame(from sourceURL: URL) throws {
        let hasAccess = sourceURL.startAccessingSecurityScopedResource()
        defer { if hasAccess { sourceURL.stopAccessingSecurityScopedResource() } }

        let ext = sourceURL.pathExtension.lowercased()
        guard ["iso", "cso", "pbp"].contains(ext) else {
            throw ImportError.unsupportedFormat
        }

        let originalName = sourceURL.deletingPathExtension().lastPathComponent
        let safeName = originalName.isEmpty ? "Juego PSP" : originalName
        let uniqueName = "\(UUID().uuidString)-\(sourceURL.lastPathComponent)"
        let destination = gamesDirectory.appendingPathComponent(uniqueName)
        try fileManager.copyItem(at: sourceURL, to: destination)

        let item = GameItem(name: safeName, fileName: uniqueName, fileExtension: ext)
        games.append(item)
        games.sort { $0.name.localizedCaseInsensitiveCompare($1.name) == .orderedAscending }
        do {
            try saveCatalog()
        } catch {
            games.removeAll { $0.id == item.id }
            try? fileManager.removeItem(at: destination)
            throw error
        }
    }

    func remove(_ game: GameItem) {
        games.removeAll { $0.id == game.id }
        try? fileManager.removeItem(at: gamesDirectory.appendingPathComponent(game.fileName))
        try? saveCatalog()
    }

    func fileURL(for game: GameItem) -> URL {
        gamesDirectory.appendingPathComponent(game.fileName)
    }

    private func loadCatalog() {
        guard let data = try? Data(contentsOf: catalogURL),
              let stored = try? JSONDecoder().decode([GameItem].self, from: data) else { return }
        games = stored.filter { fileManager.fileExists(atPath: gamesDirectory.appendingPathComponent($0.fileName).path) }
    }

    private func saveCatalog() throws {
        let data = try JSONEncoder().encode(games)
        try data.write(to: catalogURL, options: .atomic)
    }

    enum ImportError: LocalizedError {
        case unsupportedFormat
        var errorDescription: String? {
            switch self {
            case .unsupportedFormat: return "Formato no compatible. Selecciona un archivo .iso, .cso o .pbp."
            }
        }
    }
}
