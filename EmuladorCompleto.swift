import SwiftUI
import UniformTypeIdentifiers
import Combine

@main
struct EmuladorApp: App {
    var body: some Scene {
        WindowGroup {
            ContentView()
                .preferredColorScheme(.dark)
                .tint(.pspAccent)
        }
    }
}

struct PSPGame: Identifiable, Codable {
    var id = UUID()
    var name: String
    var storedName: String
    var fileExtension: String
}

@MainActor
final class GameLibrary: ObservableObject {
    @Published private(set) var games: [PSPGame] = []
    private let fm = FileManager.default
    private let folder: URL
    private let catalog: URL

    init() {
        let documents = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
        folder = documents.appendingPathComponent("PSPGames", isDirectory: true)
        catalog = documents.appendingPathComponent("psp-games.json")
        try? fm.createDirectory(at: folder, withIntermediateDirectories: true)
        if let data = try? Data(contentsOf: catalog),
           let saved = try? JSONDecoder().decode([PSPGame].self, from: data) {
            games = saved.filter { fm.fileExists(atPath: folder.appendingPathComponent($0.storedName).path) }
        }
    }

    func add(_ url: URL) throws {
        let ext = url.pathExtension.lowercased()
        guard ["iso", "cso", "pbp"].contains(ext) else {
            throw NSError(domain: "PSPImport", code: 1, userInfo: [NSLocalizedDescriptionKey: "Selecciona un archivo .iso, .cso o .pbp."])
        }
        let access = url.startAccessingSecurityScopedResource()
        defer { if access { url.stopAccessingSecurityScopedResource() } }
        let stored = UUID().uuidString + "-" + url.lastPathComponent
        try fm.copyItem(at: url, to: folder.appendingPathComponent(stored))
        let game = PSPGame(name: url.deletingPathExtension().lastPathComponent, storedName: stored, fileExtension: ext)
        games.append(game)
        games.sort { $0.name.localizedCaseInsensitiveCompare($1.name) == .orderedAscending }
        try save()
    }

    func remove(_ game: PSPGame) {
        games.removeAll { $0.id == game.id }
        try? fm.removeItem(at: folder.appendingPathComponent(game.storedName))
        try? save()
    }

    private func save() throws {
        try JSONEncoder().encode(games).write(to: catalog, options: .atomic)
    }
}

struct ContentView: View {
    @StateObject private var library = GameLibrary()
    @State private var importPresented = false
    @State private var settingsPresented = false
    @State private var errorMessage: String?

    private let gameTypes = ["iso", "cso", "pbp"].compactMap { UTType(filenameExtension: $0) }

    var body: some View {
        NavigationStack {
            ZStack {
                Color.pspBackground.ignoresSafeArea()
                ScrollView {
                    VStack(alignment: .leading, spacing: 22) {
                        HStack(spacing: 14) {
                            Image(systemName: "gamecontroller.fill")
                                .font(.title2).foregroundStyle(.white)
                                .frame(width: 52, height: 52)
                                .background(.purple.gradient, in: RoundedRectangle(cornerRadius: 16))
                            VStack(alignment: .leading) {
                                Text("EMULADOR PSP").font(.caption.bold()).tracking(1.5).foregroundStyle(.purple)
                                Text("Mis juegos").font(.largeTitle.bold())
                            }
                        }
                        Text("Importa copias propias desde Archivos.")
                            .foregroundStyle(.secondary)
                        Button { importPresented = true } label: {
                            Label("Importar juego", systemImage: "plus")
                                .font(.headline).frame(maxWidth: .infinity).padding()
                                .background(.purple.gradient, in: RoundedRectangle(cornerRadius: 16))
                        }
                        .buttonStyle(.plain)

                        if library.games.isEmpty {
                            VStack(spacing: 12) {
                                Image(systemName: "opticaldisc").font(.system(size: 38)).foregroundStyle(.purple)
                                Text("Tu biblioteca está vacía").font(.title3.bold())
                                Text("Formatos admitidos: ISO, CSO y PBP")
                                    .font(.subheadline).foregroundStyle(.secondary)
                            }
                            .frame(maxWidth: .infinity).padding(.vertical, 40)
                            .background(Color.pspCard, in: RoundedRectangle(cornerRadius: 20))
                        } else {
                            Text("BIBLIOTECA · \(library.games.count)").font(.caption.bold()).tracking(1.2).foregroundStyle(.secondary)
                            ForEach(library.games) { game in
                                NavigationLink {
                                    GameScreen(game: game)
                                } label: {
                                    HStack(spacing: 14) {
                                        Image(systemName: "opticaldisc.fill").font(.title2).foregroundStyle(.purple)
                                            .frame(width: 48, height: 48).background(.purple.opacity(0.13), in: RoundedRectangle(cornerRadius: 12))
                                        VStack(alignment: .leading) {
                                            Text(game.name).font(.headline).lineLimit(1)
                                            Text(game.fileExtension.uppercased() + " · PSP").font(.caption).foregroundStyle(.secondary)
                                        }
                                        Spacer()
                                        Image(systemName: "play.fill").foregroundStyle(.white)
                                    }
                                    .padding(14).background(Color.pspCard, in: RoundedRectangle(cornerRadius: 16))
                                }
                                .buttonStyle(.plain)
                                .contextMenu {
                                    Button("Eliminar", systemImage: "trash", role: .destructive) { library.remove(game) }
                                }
                            }
                        }
                        Text("Usa solo juegos que tengas derecho a utilizar.")
                            .font(.footnote).foregroundStyle(.tertiary).frame(maxWidth: .infinity)
                    }
                    .padding(22).frame(maxWidth: 700).frame(maxWidth: .infinity)
                }
            }
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button { settingsPresented = true } label: { Image(systemName: "slider.horizontal.3") }
                        .accessibilityLabel("Configuración")
                }
            }
            .sheet(isPresented: $settingsPresented) { SettingsScreen() }
            .fileImporter(isPresented: $importPresented, allowedContentTypes: gameTypes, allowsMultipleSelection: false) { result in
                do {
                    if let url = try result.get().first { try library.add(url) }
                } catch { errorMessage = error.localizedDescription }
            }
            .alert("No se pudo importar", isPresented: Binding(get: { errorMessage != nil }, set: { if !$0 { errorMessage = nil } })) {
                Button("Aceptar", role: .cancel) { errorMessage = nil }
            } message: { Text(errorMessage ?? "Inténtalo de nuevo.") }
        }
    }
}

struct GameScreen: View {
    let game: PSPGame
    @AppStorage("controlScale") private var controlScale = 1.0
    @AppStorage("controlOpacity") private var controlOpacity = 0.75
    @AppStorage("showFPS") private var showFPS = true
    @AppStorage("showControls") private var showControls = true

    var body: some View {
        GeometryReader { geo in
            ZStack {
                Color.black.ignoresSafeArea()
                VStack(spacing: 0) {
                    ZStack {
                        Color(red: 0.025, green: 0.03, blue: 0.05)
                        VStack(spacing: 10) {
                            Image(systemName: "gamecontroller").font(.system(size: 36)).foregroundStyle(.purple)
                            Text("Motor de emulación no conectado").font(.headline)
                            Text("La biblioteca y la interfaz están listas. Para jugar hay que integrar un núcleo PSP compatible con iOS.")
                                .font(.caption).foregroundStyle(.white.opacity(0.6)).multilineTextAlignment(.center).frame(maxWidth: 360)
                        }.padding()
                    }
                    .aspectRatio(16 / 9, contentMode: .fit).padding(.horizontal, 18).padding(.top, 40)
                    Spacer(minLength: 4)
                    if showControls {
                        HStack {
                            VStack(spacing: 3) {
                                pad("▲")
                                HStack(spacing: 3) { pad("◀"); pad("●", faint: true); pad("▶") }
                                pad("▼")
                            }
                            .scaleEffect(controlScale)
                            Spacer()
                            VStack(spacing: 4) {
                                HStack(spacing: 4) { pad("△"); pad("○") }
                                HStack(spacing: 4) { pad("□"); pad("×") }
                            }
                            .scaleEffect(controlScale)
                        }
                        .padding(.horizontal, 20).padding(.bottom, 12)
                    }
                }
                VStack {
                    HStack {
                        Text(game.name).lineLimit(1)
                        Spacer()
                        if showFPS { Text("FPS —") }
                    }
                    .font(.caption.monospaced().bold()).foregroundStyle(.white.opacity(0.8)).padding(14)
                    Spacer()
                }
                .allowsHitTesting(false)
            }
            .frame(width: geo.size.width, height: geo.size.height)
        }
        .toolbar(.hidden, for: .navigationBar)
        .statusBarHidden()
        .persistentSystemOverlays(.hidden)
    }

    private func pad(_ label: String, faint: Bool = false) -> some View {
        Text(label).font(.system(size: 18, weight: .bold, design: .rounded))
            .foregroundStyle(.white.opacity(faint ? 0.25 : 0.9))
            .frame(width: 43, height: 43)
            .background(.white.opacity(faint ? 0.04 : controlOpacity * 0.28), in: Circle())
            .overlay(Circle().stroke(.white.opacity(faint ? 0.08 : controlOpacity * 0.55), lineWidth: 1))
            .accessibilityLabel("Control \(label)")
    }
}

struct SettingsScreen: View {
    @Environment(\.dismiss) private var dismiss
    @AppStorage("controlScale") private var controlScale = 1.0
    @AppStorage("controlOpacity") private var controlOpacity = 0.75
    @AppStorage("showFPS") private var showFPS = true
    @AppStorage("showControls") private var showControls = true
    @AppStorage("gameAudio") private var gameAudio = true
    @AppStorage("bilinear") private var bilinear = true
    @AppStorage("frameskip") private var frameskip = 0

    var body: some View {
        NavigationStack {
            Form {
                Section("Controles") {
                    Toggle("Mostrar controles", isOn: $showControls)
                    LabeledContent("Tamaño", value: "\(Int(controlScale * 100)) %")
                    Slider(value: $controlScale, in: 0.7...1.4, step: 0.05).accessibilityLabel("Tamaño de controles")
                    LabeledContent("Opacidad", value: "\(Int(controlOpacity * 100)) %")
                    Slider(value: $controlOpacity, in: 0.2...1, step: 0.05).accessibilityLabel("Opacidad de controles")
                }
                Section("Pantalla y rendimiento") {
                    Toggle("Mostrar FPS", isOn: $showFPS)
                    Toggle("Filtrado bilineal", isOn: $bilinear)
                    Picker("Frameskip", selection: $frameskip) {
                        Text("Desactivado").tag(0)
                        Text("1 frame").tag(1)
                        Text("2 frames").tag(2)
                        Text("3 frames").tag(3)
                    }
                    Text("Los FPS y estos ajustes funcionarán con un núcleo PSP integrado; por ahora el valor de FPS no es una medición real.")
                        .font(.footnote).foregroundStyle(.secondary)
                }
                Section("Audio") { Toggle("Audio del juego", isOn: $gameAudio) }
                Section("Compatibilidad") {
                    LabeledContent("Orientación", value: "Gira el iPhone para jugar en horizontal")
                    LabeledContent("Archivos", value: "ISO · CSO · PBP")
                }
            }
            .navigationTitle("Configuración")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar { ToolbarItem(placement: .topBarTrailing) { Button("Listo") { dismiss() } } }
        }
    }
}

extension Color {
    static let pspBackground = Color(red: 0.055, green: 0.065, blue: 0.10)
    static let pspCard = Color(red: 0.105, green: 0.12, blue: 0.17)
    static let pspAccent = Color(red: 0.42, green: 0.36, blue: 1.0)
}
