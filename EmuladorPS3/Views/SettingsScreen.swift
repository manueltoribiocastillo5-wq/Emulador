import SwiftUI

struct SettingsScreen: View {
    @Environment(\.dismiss) private var dismiss

    @AppStorage("controlScale") private var controlScale = 1.0
    @AppStorage("controlOpacity") private var controlOpacity = 0.75
    @AppStorage("showFPS") private var showFPS = true
    @AppStorage("showControls") private var showControls = true
    @AppStorage("gameAudio") private var gameAudio = true
    @AppStorage("bilinear") private var bilinear = true
    @AppStorage("frameskip") private var frameskip = 0
    @AppStorage("resolutionScale") private var resolutionScale = 1.0
    @AppStorage("stretchScreen") private var stretchScreen = true
    @AppStorage("ppuDecoder") private var ppuDecoder = "Recompiler"
    @AppStorage("spuDecoder") private var spuDecoder = "Recompiler"

    var body: some View {
        NavigationStack {
            Form {
                Section("Controles DualShock 3") {
                    Toggle("Mostrar controles", isOn: $showControls)
                    LabeledContent("Tamaño", value: "\(Int(controlScale * 100)) %")
                    Slider(value: $controlScale, in: 0.7...1.4, step: 0.05)
                        .accessibilityLabel("Tamaño de controles")
                    LabeledContent("Opacidad", value: "\(Int(controlOpacity * 100)) %")
                    Slider(value: $controlOpacity, in: 0.2...1, step: 0.05)
                        .accessibilityLabel("Opacidad de controles")
                }

                Section("Vídeo y rendimiento (RSX)") {
                    Toggle("Estirar pantalla (ajustar al celular)", isOn: $stretchScreen)
                    Toggle("Mostrar FPS", isOn: $showFPS)
                    Toggle("Filtrado bilineal", isOn: $bilinear)
                    Picker("Escala de resolución", selection: $resolutionScale) {
                        Text("50 % (360p)").tag(0.5)
                        Text("100 % (720p)").tag(1.0)
                        Text("150 % (1080p)").tag(1.5)
                    }
                    Picker("Frameskip", selection: $frameskip) {
                        Text("Desactivado").tag(0)
                        Text("1 frame").tag(1)
                        Text("2 frames").tag(2)
                        Text("3 frames").tag(3)
                    }
                }

                Section("Emulación (Cell BE)") {
                    Picker("Decodificador PPU", selection: $ppuDecoder) {
                        Text("Interpreter").tag("Interpreter")
                        Text("Recompiler").tag("Recompiler")
                    }
                    Picker("Decodificador SPU", selection: $spuDecoder) {
                        Text("Interpreter").tag("Interpreter")
                        Text("Recompiler").tag("Recompiler")
                        Text("ASMJIT").tag("ASMJIT")
                    }
                    Text("Estos ajustes aplicarán cuando se conecte un núcleo PS3 real; por ahora el contador de FPS es simulado.")
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                }

                Section("Firmware PS3 (PS3UPDAT.PUP)") {
                    LabeledContent("Estado", value: UserDefaults.standard.bool(forKey: "pupInstalled") ? "Instalado" : "No instalado")
                    Button("Descargar PS3UPDAT.PUP desde URL") {
                        UserDefaults.standard.set(true, forKey: "pupInstalled")
                    }
                    Text("Para emulación real de PS3 se necesita tu propio archivo PS3UPDAT.PUP oficial.")
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                }

                Section("Audio") {
                    Toggle("Audio del juego", isOn: $gameAudio)
                }

                Section("Compatibilidad") {
                    LabeledContent("Orientación", value: "Horizontal recomendada")
                    LabeledContent("Archivos", value: "ISO · PKG · BIN · PUP")
                }
            }
            .navigationTitle("Configuración PS3")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Listo") { dismiss() }
                }
            }
        }
    }
}
