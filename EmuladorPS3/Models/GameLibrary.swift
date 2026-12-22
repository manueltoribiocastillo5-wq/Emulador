import Foundation
import Combine

@MainActor
final class GameLibrary: ObservableObject {
    @Published private(set) var games: [PS3Game] = []

    private let fm = FileManager.default
    private let folder: URL
    private let catalog: URL

    init() {
        let documents = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
        folder = documents.appendingPathComponent("PS3Games", isDirectory: true)
        catalog = documents.appendingPathComponent("ps3-games.json")
        try? fm.createDirectory(at: folder, withIntermediateDirectories: true)

        if let data = try? Data(contentsOf: catalog),
           let saved = try? JSONDecoder().decode([PS3Game].self, from: data) {
            games = saved.filter { fm.fileExists(atPath: folder.appendingPathComponent($0.storedName).path) }
        }
    }

    func url(for game: PS3Game) -> URL {
        folder.appendingPathComponent(game.storedName)
    }

    func add(_ url: URL) throws {
        let ext = url.pathExtension.lowercased()
        guard PS3Game.supportedExtensions.contains(ext) else {
            throw NSError(
                domain: "PS3Import",
                code: 1,
                userInfo: [NSLocalizedDescriptionKey: "Selecciona un archivo .iso, .pkg o .bin (EBOOT.BIN)."]
            )
        }

        let access = url.startAccessingSecurityScopedResource()
        defer { if access { url.stopAccessingSecurityScopedResource() } }

        let stored = UUID().uuidString + "-" + url.lastPathComponent
        try fm.copyItem(at: url, to: folder.appendingPathComponent(stored))

        let game = PS3Game(
            name: url.deletingPathExtension().lastPathComponent,
            storedName: stored,
            fileExtension: ext
        )
        games.append(game)
        games.sort { $0.name.localizedCaseInsensitiveCompare($1.name) == .orderedAscending }
        try save()
    }

    func remove(_ game: PS3Game) {
        games.removeAll { $0.id == game.id }
        try? fm.removeItem(at: folder.appendingPathComponent(game.storedName))
        try? save()
    }

    private func save() throws {
        try JSONEncoder().encode(games).write(to: catalog, options: .atomic)
    }
}
