import SwiftUI

struct SettingsView: View {
    @Environment(\.dismiss) private var dismiss
    @AppStorage("controlScale") private var controlScale = 1.0
    @AppStorage("controlOpacity") private var controlOpacity = 0.78
    @AppStorage("showFPS") private var showFPS = true
    @AppStorage("showTouchControls") private var showTouchControls = true
    @AppStorage("hapticsEnabled") private var hapticsEnabled = true
    @AppStorage("audioEnabled") private var audioEnabled = true
    @AppStorage("bilinearFiltering") private var bilinearFiltering = true
    @AppStorage("frameskip") private var frameskip = 0

    var body: some View {
        NavigationStack {
            Form {
                Section("Controles táctiles") {
                    Toggle("Mostrar controles", isOn: $showTouchControls)
                    VStack(alignment: .leading, spacing: 8) {
                        HStack {
                            Label("Tamaño", systemImage: "arrow.up.left.and.arrow.down.right")
                            Spacer()
                            Text("\(Int(controlScale * 100)) %").foregroundStyle(.secondary).monospacedDigit()
                        }
                        Slider(value: $controlScale, in: 0.70...1.35, step: 0.05)
                            .accessibilityLabel("Tamaño de los controles")
                    }
                    VStack(alignment: .leading, spacing: 8) {
                        HStack {
                            Label("Opacidad", systemImage: "circle.lefthalf.filled")
                            Spacer()
                            Text("\(Int(controlOpacity * 100)) %").foregroundStyle(.secondary).monospacedDigit()
                        }
                        Slider(value: $controlOpacity, in: 0.25...1.0, step: 0.05)
                            .accessibilityLabel("Opacidad de los controles")
                    }
                    Toggle("Vibración", isOn: $hapticsEnabled)
                }

                Section("Pantalla y rendimiento") {
                    Toggle("Mostrar FPS", isOn: $showFPS)
                    Toggle("Filtrado bilineal", isOn: $bilinearFiltering)
                    Picker("Frameskip", selection: $frameskip) {
                        Text("Desactivado").tag(0)
                        Text("1 frame").tag(1)
                        Text("2 frames").tag(2)
                        Text("3 frames").tag(3)
                    }
                    Text("Estas opciones se aplicarán al conectar el núcleo de emulación. El FPS aparecerá cuando el núcleo informe una medición real.")
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                }

                Section("Audio") {
                    Toggle("Audio del juego", isOn: $audioEnabled)
                }

                Section {
                    LabeledContent("Orientación durante el juego", value: "Horizontal al girar el dispositivo")
                    LabeledContent("Formatos", value: "ISO · CSO · PBP")
                } header: {
                    Text("Emulador")
                } footer: {
                    Text("La app no incluye juegos, firmware ni núcleo PSP. Importa únicamente contenido que tengas derecho a utilizar.")
                }
            }
            .scrollContentBackground(.hidden)
            .background(Color.appBackground)
            .navigationTitle("Configuración")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Listo") { dismiss() }
                }
            }
        }
        .tint(.appAccent)
        .preferredColorScheme(.dark)
    }
}
