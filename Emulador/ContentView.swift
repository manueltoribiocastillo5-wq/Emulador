import SwiftUI
import UniformTypeIdentifiers

struct ContentView: View {
    @StateObject private var library = GameLibraryStore()
    @State private var showingImporter = false
    @State private var showingSettings = false
    @State private var importError: String?

    var body: some View {
        NavigationStack {
            ZStack {
                Color.appBackground.ignoresSafeArea()
                ScrollView {
                    VStack(alignment: .leading, spacing: 24) {
                        header
                        importButton

                        if library.games.isEmpty {
                            emptyState
                        } else {
                            VStack(alignment: .leading, spacing: 14) {
                                HStack {
                                    Text("TU BIBLIOTECA")
                                        .font(.caption.weight(.bold))
                                        .tracking(1.5)
                                        .foregroundStyle(.secondary)
                                    Spacer()
                                    Text("\(library.games.count) juegos")
                                        .font(.caption)
                                        .foregroundStyle(.secondary)
                                }
                                ForEach(library.games) { game in
                                    NavigationLink {
                                        EmulatorScreen(game: game)
                                    } label: {
                                        GameRow(game: game)
                                    }
                                    .buttonStyle(.plain)
                                    .contextMenu {
                                        Button(role: .destructive) {
                                            library.remove(game)
                                        } label: {
                                            Label("Eliminar de la biblioteca", systemImage: "trash")
                                        }
                                    }
                                }
                            }
                        }

                        Text("Importa únicamente juegos que tengas derecho a usar.")
                            .font(.footnote)
                            .foregroundStyle(.tertiary)
                            .frame(maxWidth: .infinity, alignment: .center)
                            .padding(.top, 8)
                    }
                    .padding(22)
                    .frame(maxWidth: 760)
                    .frame(maxWidth: .infinity)
                }
            }
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        showingSettings = true
                    } label: {
                        Image(systemName: "slider.horizontal.3")
                            .font(.headline)
                    }
                    .accessibilityLabel("Configuración")
                }
            }
            .sheet(isPresented: $showingSettings) {
                SettingsView()
            }
            .fileImporter(
                isPresented: $showingImporter,
                allowedContentTypes: GameLibraryStore.supportedTypes,
                allowsMultipleSelection: false
            ) { result in
                do {
                    guard let url = try result.get().first else { return }
                    try library.importGame(from: url)
                } catch {
                    importError = error.localizedDescription
                }
            }
            .alert("No se pudo importar", isPresented: Binding(
                get: { importError != nil },
                set: { if !$0 { importError = nil } }
            )) {
                Button("Aceptar", role: .cancel) { importError = nil }
            } message: {
                Text(importError ?? "Inténtalo de nuevo.")
            }
        }
        .tint(.appAccent)
    }

    private var header: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(spacing: 12) {
                Image(systemName: "gamecontroller.fill")
                    .font(.title2)
                    .foregroundStyle(.white)
                    .frame(width: 52, height: 52)
                    .background(LinearGradient(colors: [.appAccent, .blue], startPoint: .topLeading, endPoint: .bottomTrailing), in: RoundedRectangle(cornerRadius: 16))
                VStack(alignment: .leading, spacing: 3) {
                    Text("EMULADOR")
                        .font(.caption.weight(.heavy))
                        .tracking(2)
                        .foregroundStyle(.appAccent)
                    Text("PSP Library")
                        .font(.largeTitle.bold())
                }
                Spacer()
            }
            Text("Tus juegos, listos para una nueva partida.")
                .font(.subheadline)
                .foregroundStyle(.secondary)
        }
        .padding(.top, 12)
    }

    private var importButton: some View {
        Button { showingImporter = true } label: {
            Label("Importar juego", systemImage: "plus")
                .font(.headline.weight(.semibold))
                .frame(maxWidth: .infinity)
                .padding(.vertical, 17)
                .foregroundStyle(.white)
                .background(LinearGradient(colors: [.appAccent, Color(red: 0.35, green: 0.32, blue: 0.95)], startPoint: .leading, endPoint: .trailing), in: RoundedRectangle(cornerRadius: 17))
        }
    }

    private var emptyState: some View {
        VStack(spacing: 14) {
            Image(systemName: "rectangle.stack.badge.plus")
                .font(.system(size: 38, weight: .light))
                .foregroundStyle(.appAccent)
            Text("Tu biblioteca está vacía")
                .font(.title3.bold())
            Text("Añade una copia propia de un juego PSP (.iso, .cso o .pbp) desde la app Archivos.")
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
                .frame(maxWidth: 340)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 42)
        .background(Color.appCard, in: RoundedRectangle(cornerRadius: 22))
    }
}

private struct GameRow: View {
    let game: GameItem

    var body: some View {
        HStack(spacing: 15) {
            ZStack {
                RoundedRectangle(cornerRadius: 13).fill(Color.appAccent.opacity(0.16))
                Image(systemName: "opticaldisc")
                    .font(.title2)
                    .foregroundStyle(.appAccent)
            }
            .frame(width: 54, height: 54)
            VStack(alignment: .leading, spacing: 5) {
                Text(game.name).font(.headline).lineLimit(1)
                Text(game.fileExtension.uppercased() + " · PSP")
                    .font(.caption.weight(.medium))
                    .foregroundStyle(.secondary)
            }
            Spacer()
            Image(systemName: "play.fill")
                .font(.caption)
                .foregroundStyle(.white)
                .frame(width: 36, height: 36)
                .background(Color.appAccent, in: Circle())
        }
        .padding(13)
        .background(Color.appCard, in: RoundedRectangle(cornerRadius: 17))
        .contentShape(RoundedRectangle(cornerRadius: 17))
    }
}

extension Color {
    static let appBackground = Color(red: 0.055, green: 0.065, blue: 0.10)
    static let appCard = Color(red: 0.105, green: 0.12, blue: 0.17)
    static let appAccent = Color(red: 0.40, green: 0.36, blue: 1.0)
}
