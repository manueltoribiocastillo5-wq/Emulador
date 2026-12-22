import Foundation
import Combine

@MainActor
final class GameLibrary: ObservableObject {
    @Published private(set) var games: [PS3Game] = []
    @Published var isDownloading = false
    @Published var downloadProgress: Double = 0.0 // 0.0 ... 1.0 (0% - 100%)
    @Published var downloadingFileName: String = ""

    private let fm = FileManager.default
    private let folder: URL
    private let catalog: URL
    private var activeTask: URLSessionDownloadTask?
    private var progressObservation: NSKeyValueObservation?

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

        try appendGame(
            name: url.deletingPathExtension().lastPathComponent,
            storedName: stored,
            fileExtension: ext
        )
    }

    func download(from urlString: String, completion: @escaping (Result<Void, Error>) -> Void) {
        let trimmed = urlString.trimmingCharacters(in: .whitespacesAndNewlines)
        guard let remoteURL = URL(string: trimmed),
              let scheme = remoteURL.scheme?.lowercased(),
              ["http", "https"].contains(scheme) else {
            completion(.failure(NSError(
                domain: "PS3Download",
                code: 2,
                userInfo: [NSLocalizedDescriptionKey: "Ingresa una URL válida que empiece con https:// o http://"]
            )))
            return
        }

        let ext = remoteURL.pathExtension.lowercased()
        guard PS3Game.supportedExtensions.contains(ext) else {
            completion(.failure(NSError(
                domain: "PS3Download",
                code: 3,
                userInfo: [NSLocalizedDescriptionKey: "La URL debe apuntar a un archivo .iso, .pkg o .bin"]
            )))
            return
        }

        cancelDownload()
        isDownloading = true
        downloadProgress = 0.0
        downloadingFileName = remoteURL.lastPathComponent

        let task = URLSession.shared.downloadTask(with: remoteURL) { [weak self] tempURL, response, error in
            Task { @MainActor in
                guard let self else { return }
                self.progressObservation?.invalidate()
                self.progressObservation = nil
                self.activeTask = nil
                self.isDownloading = false

                if let error {
                    self.downloadProgress = 0.0
                    completion(.failure(error))
                    return
                }

                if let http = response as? HTTPURLResponse, !(200...299).contains(http.statusCode) {
                    self.downloadProgress = 0.0
                    completion(.failure(NSError(
                        domain: "PS3Download",
                        code: http.statusCode,
                        userInfo: [NSLocalizedDescriptionKey: "Error del servidor (HTTP \(http.statusCode))."]
                    )))
                    return
                }

                guard let tempURL else {
                    self.downloadProgress = 0.0
                    completion(.failure(NSError(
                        domain: "PS3Download",
                        code: 4,
                        userInfo: [NSLocalizedDescriptionKey: "No se recibió el archivo descargado."]
                    )))
                    return
                }

                do {
                    let stored = UUID().uuidString + "-" + remoteURL.lastPathComponent
                    let dest = self.folder.appendingPathComponent(stored)
                    if self.fm.fileExists(atPath: dest.path) {
                        try self.fm.removeItem(at: dest)
                    }
                    try self.fm.moveItem(at: tempURL, to: dest)
                    try self.appendGame(
                        name: remoteURL.deletingPathExtension().lastPathComponent,
                        storedName: stored,
                        fileExtension: ext
                    )
                    self.downloadProgress = 1.0
                    completion(.success(()))
                } catch {
                    self.downloadProgress = 0.0
                    completion(.failure(error))
                }
            }
        }

        progressObservation = task.progress.observe(\.fractionCompleted, options: [.new]) { [weak self] progress, _ in
            Task { @MainActor in
                self?.downloadProgress = min(max(progress.fractionCompleted, 0.0), 1.0)
            }
        }

        activeTask = task
        task.resume()
    }

    func cancelDownload() {
        progressObservation?.invalidate()
        progressObservation = nil
        activeTask?.cancel()
        activeTask = nil
        isDownloading = false
        downloadProgress = 0.0
        downloadingFileName = ""
    }

    func remove(_ game: PS3Game) {
        games.removeAll { $0.id == game.id }
        try? fm.removeItem(at: folder.appendingPathComponent(game.storedName))
        try? save()
    }

    private func appendGame(name: String, storedName: String, fileExtension: String) throws {
        let game = PS3Game(name: name, storedName: storedName, fileExtension: fileExtension)
        games.append(game)
        games.sort { $0.name.localizedCaseInsensitiveCompare($1.name) == .orderedAscending }
        try save()
    }

    private func save() throws {
        try JSONEncoder().encode(games).write(to: catalog, options: .atomic)
    }
}
