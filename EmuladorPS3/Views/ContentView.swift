import SwiftUI
import UniformTypeIdentifiers

struct ContentView: View {
    @StateObject private var library = GameLibrary()
    @State private var importPresented = false
    @State private var settingsPresented = false
    @State private var urlPresented = false
    @State private var downloadURLText = ""
    @State private var errorMessage: String?

    private let gameTypes = PS3Game.supportedExtensions.compactMap { UTType(filenameExtension: $0) }

    var body: some View {
        NavigationStack {
            ZStack {
                Color.ps3Background.ignoresSafeArea()
                ScrollView {
                    VStack(alignment: .leading, spacing: 22) {
                        HStack(spacing: 14) {
                            Image(systemName: "gamecontroller.fill")
                                .font(.title2)
                                .foregroundStyle(.white)
                                .frame(width: 52, height: 52)
                                .background(Color.ps3Accent.gradient, in: RoundedRectangle(cornerRadius: 16))
                            VStack(alignment: .leading) {
                                Text("EMULADOR PS3")
                                    .font(.caption.bold())
                                    .tracking(1.5)
                                    .foregroundStyle(Color.ps3Accent)
                                Text("Mis juegos")
                                    .font(.largeTitle.bold())
                            }
                        }

                        Text("Importa copias propias desde Archivos o descárgalas desde una URL directa.")
                            .foregroundStyle(.secondary)

                        HStack(spacing: 12) {
                            Button {
                                importPresented = true
                            } label: {
                                Label("Importar", systemImage: "plus")
                                    .font(.headline)
                                    .frame(maxWidth: .infinity)
                                    .padding()
                                    .background(Color.ps3Accent.gradient, in: RoundedRectangle(cornerRadius: 16))
                            }
                            .buttonStyle(.plain)

                            Button {
                                downloadURLText = ""
                                urlPresented = true
                            } label: {
                                Label("Desde URL", systemImage: "arrow.down.circle.fill")
                                    .font(.headline)
                                    .frame(maxWidth: .infinity)
                                    .padding()
                                    .background(Color.ps3Card, in: RoundedRectangle(cornerRadius: 16))
                                    .overlay(
                                        RoundedRectangle(cornerRadius: 16)
                                            .stroke(Color.ps3Accent.opacity(0.45), lineWidth: 1)
                                    )
                            }
                            .buttonStyle(.plain)
                            .disabled(library.isDownloading)
                        }

                        if library.isDownloading {
                            VStack(alignment: .leading, spacing: 10) {
                                HStack {
                                    Text("Descargando \(library.downloadingFileName)")
                                        .font(.subheadline.bold())
                                        .lineLimit(1)
                                    Spacer()
                                    Text("\(Int(library.downloadProgress * 100))%")
                                        .font(.subheadline.monospacedDigit().bold())
                                        .foregroundStyle(Color.ps3Accent)
                                }
                                ProgressView(value: library.downloadProgress, total: 1.0)
                                    .tint(Color.ps3Accent)
                                Button("Cancelar descarga", role: .destructive) {
                                    library.cancelDownload()
                                }
                                .font(.caption.bold())
                            }
                            .padding(16)
                            .background(Color.ps3Card, in: RoundedRectangle(cornerRadius: 16))
                        }

                        if library.games.isEmpty {
                            VStack(spacing: 12) {
                                Image(systemName: "opticaldisc")
                                    .font(.system(size: 38))
                                    .foregroundStyle(Color.ps3Accent)
                                Text("Tu biblioteca está vacía")
                                    .font(.title3.bold())
                                Text("Formatos admitidos: ISO, PKG y BIN (EBOOT.BIN)")
                                    .font(.subheadline)
                                    .foregroundStyle(.secondary)
                            }
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 40)
                            .background(Color.ps3Card, in: RoundedRectangle(cornerRadius: 20))
                        } else {
                            Text("BIBLIOTECA · \(library.games.count)")
                                .font(.caption.bold())
                                .tracking(1.2)
                                .foregroundStyle(.secondary)

                            ForEach(library.games) { game in
                                NavigationLink {
                                    GameScreen(game: game, gameURL: library.url(for: game))
                                } label: {
                                    HStack(spacing: 14) {
                                        Image(systemName: "opticaldisc.fill")
                                            .font(.title2)
                                            .foregroundStyle(Color.ps3Accent)
                                            .frame(width: 48, height: 48)
                                            .background(Color.ps3Accent.opacity(0.14), in: RoundedRectangle(cornerRadius: 12))
                                        VStack(alignment: .leading) {
                                            Text(game.name)
                                                .font(.headline)
                                                .lineLimit(1)
                                            Text(game.fileExtension.uppercased() + " · PS3")
                                                .font(.caption)
                                                .foregroundStyle(.secondary)
                                        }
                                        Spacer()
                                        Image(systemName: "play.fill")
                                            .foregroundStyle(.white)
                                    }
                                    .padding(14)
                                    .background(Color.ps3Card, in: RoundedRectangle(cornerRadius: 16))
                                }
                                .buttonStyle(.plain)
                                .contextMenu {
                                    Button("Eliminar", systemImage: "trash", role: .destructive) {
                                        library.remove(game)
                                    }
                                }
                            }
                        }

                        Text("Usa solo juegos que tengas derecho a utilizar.")
                            .font(.footnote)
                            .foregroundStyle(.tertiary)
                            .frame(maxWidth: .infinity)
                    }
                    .padding(22)
                    .frame(maxWidth: 700)
                    .frame(maxWidth: .infinity)
                }
            }
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        settingsPresented = true
                    } label: {
                        Image(systemName: "slider.horizontal.3")
                    }
                    .accessibilityLabel("Configuración")
                }
            }
            .sheet(isPresented: $settingsPresented) {
                SettingsScreen()
            }
            .fileImporter(
                isPresented: $importPresented,
                allowedContentTypes: gameTypes.isEmpty ? [.data] : gameTypes,
                allowsMultipleSelection: false
            ) { result in
                do {
                    if let url = try result.get().first {
                        try library.add(url)
                    }
                } catch {
                    errorMessage = error.localizedDescription
                }
            }
            .alert("Descargar desde URL", isPresented: $urlPresented) {
                TextField("https://ejemplo.com/juego.iso", text: $downloadURLText)
                    .textInputAutocapitalization(.never)
                    .autocorrectionDisabled()
                Button("Descargar") {
                    library.download(from: downloadURLText) { result in
                        if case .failure(let error) = result {
                            errorMessage = error.localizedDescription
                        }
                    }
                }
                Button("Cancelar", role: .cancel) {}
            } message: {
                Text("Pega un enlace directo a un archivo .iso, .pkg o .bin que tengas derecho a usar.")
            }
            .alert(
                "No se pudo completar",
                isPresented: Binding(get: { errorMessage != nil }, set: { if !$0 { errorMessage = nil } })
            ) {
                Button("Aceptar", role: .cancel) { errorMessage = nil }
            } message: {
                Text(errorMessage ?? "Inténtalo de nuevo.")
            }
        }
    }
}
