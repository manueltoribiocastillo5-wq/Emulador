import SwiftUI

struct GameScreen: View {
    let game: PS3Game
    let gameURL: URL

    @Environment(\.dismiss) private var dismiss
    @StateObject private var core = StubPS3Core()
    @State private var isPaused = false
    @State private var isEditingControls = false
    @State private var leftPadOffset: CGSize = .zero
    @State private var rightPadOffset: CGSize = .zero

    @AppStorage("controlScale") private var controlScale = 1.0
    @AppStorage("controlOpacity") private var controlOpacity = 0.75
    @AppStorage("showFPS") private var showFPS = true
    @AppStorage("showControls") private var showControls = true
    @AppStorage("resolutionScale") private var resolutionScale = 1.0
    @AppStorage("stretchScreen") private var stretchScreen = true
    @AppStorage("bilinear") private var bilinear = true
    @AppStorage("frameskip") private var frameskip = 0
    @AppStorage("gameAudio") private var gameAudio = true
    @AppStorage("ppuDecoder") private var ppuDecoder = "Recompiler"
    @AppStorage("spuDecoder") private var spuDecoder = "Recompiler"

    var body: some View {
        GeometryReader { geo in
            ZStack {
                Color.black.ignoresSafeArea()

                // Pantalla principal (estirada a pantalla completa o 16:9 ajustada)
                ZStack {
                    Color(red: 0.02, green: 0.028, blue: 0.05)
                    VStack(spacing: 10) {
                        Image(systemName: "gamecontroller.fill")
                            .font(.system(size: 36))
                            .foregroundStyle(Color.ps3Accent)
                        Text("Motor PS3 (RSX/Cell) no conectado")
                            .font(.headline)
                        Text("La biblioteca y los controles DualShock 3 están listos. Última entrada: \(core.lastInput)")
                            .font(.caption)
                            .foregroundStyle(.white.opacity(0.65))
                            .multilineTextAlignment(.center)
                            .frame(maxWidth: 380)
                    }
                    .padding()
                }
                .aspectRatio(stretchScreen ? nil : (16 / 9), contentMode: stretchScreen ? .fill : .fit)
                .frame(
                    width: stretchScreen ? geo.size.width : nil,
                    height: stretchScreen ? geo.size.height : nil
                )
                .ignoresSafeArea(edges: stretchScreen ? .all : [])

                if showControls {
                    VStack {
                        Spacer(minLength: 4)
                        dualShock3Controls
                            .padding(.horizontal, 16)
                            .padding(.bottom, 10)
                    }
                }

                // Barra superior (título, FPS y pausa)
                VStack {
                    HStack {
                        Text(game.name)
                            .lineLimit(1)
                        Spacer()
                        if showFPS {
                            Text(String(format: "FPS %.0f", core.currentFPS))
                        }
                        Button {
                            isEditingControls.toggle()
                        } label: {
                            Image(systemName: isEditingControls ? "checkmark.circle.fill" : "hand.draw.fill")
                                .font(.title3)
                        }
                        .accessibilityLabel(isEditingControls ? "Guardar controles" : "Mover controles")
                        Button {
                            isPaused = true
                            core.pause()
                        } label: {
                            Image(systemName: "pause.circle.fill")
                                .font(.title3)
                        }
                        .accessibilityLabel("Pausar")
                    }
                    .font(.caption.monospaced().bold())
                    .foregroundStyle(.white.opacity(0.85))
                    .padding(14)
                    Spacer()
                }

                if isPaused {
                    pauseOverlay
                }
            }
            .frame(width: geo.size.width, height: geo.size.height)
        }
        .onAppear {
            let config = PS3CoreConfig(
                resolutionScale: resolutionScale,
                bilinearFiltering: bilinear,
                frameskip: frameskip,
                audioEnabled: gameAudio,
                ppuDecoder: ppuDecoder,
                spuDecoder: spuDecoder
            )
            try? core.load(gameURL: gameURL, config: config)
            core.start()
        }
        .onDisappear {
            core.stop()
        }
        .toolbar(.hidden, for: .navigationBar)
        .statusBarHidden()
        .persistentSystemOverlays(.hidden)
    }

    private var dualShock3Controls: some View {
        VStack(spacing: 10) {
            // Gatillos L1/L2 y R1/R2
            HStack {
                HStack(spacing: 6) {
                    shoulderButton("L2", button: .l2)
                    shoulderButton("L1", button: .l1)
                }
                Spacer()
                HStack(spacing: 6) {
                    shoulderButton("R1", button: .r1)
                    shoulderButton("R2", button: .r2)
                }
            }
            .scaleEffect(controlScale)

            // Controles principales
            HStack(alignment: .bottom) {
                VStack(spacing: 8) {
                    // D-Pad
                    VStack(spacing: 2) {
                        padButton("▲", button: .dpadUp)
                        HStack(spacing: 2) {
                            padButton("◀", button: .dpadLeft)
                            Circle()
                                .fill(.white.opacity(0.05))
                                .frame(width: 34, height: 34)
                            padButton("▶", button: .dpadRight)
                        }
                        padButton("▼", button: .dpadDown)
                    }
                    HStack(spacing: 8) {
                        AnalogStickView(label: "L3", opacity: controlOpacity) { pos in
                            core.setStick(.left, position: pos)
                        } onPress: { pressed in
                            core.setButton(.l3, pressed: pressed)
                        }
                    }
                }
                .scaleEffect(controlScale)

                Spacer()

                // Select / PS / Start
                HStack(spacing: 8) {
                    metaButton("SEL", button: .select)
                    metaButton("PS", button: .ps, accent: true)
                    metaButton("STA", button: .start)
                }
                .padding(.bottom, 10)

                Spacer()

                VStack(spacing: 8) {
                    // Botones de acción
                    VStack(spacing: 2) {
                        padButton("△", button: .triangle)
                        HStack(spacing: 2) {
                            padButton("□", button: .square)
                            Circle()
                                .fill(.clear)
                                .frame(width: 34, height: 34)
                            padButton("○", button: .circle)
                        }
                        padButton("×", button: .cross)
                    }
                    AnalogStickView(label: "R3", opacity: controlOpacity) { pos in
                        core.setStick(.right, position: pos)
                    } onPress: { pressed in
                        core.setButton(.r3, pressed: pressed)
                    }
                }
                .scaleEffect(controlScale)
            }
        }
    }

    private var pauseOverlay: some View {
        ZStack {
            Color.black.opacity(0.65).ignoresSafeArea()
            VStack(spacing: 16) {
                Text("Juego en pausa")
                    .font(.title2.bold())
                Text(game.name)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                    .lineLimit(1)

                VStack(spacing: 10) {
                    Button {
                        isPaused = false
                        core.resume()
                    } label: {
                        Label("Reanudar", systemImage: "play.fill")
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(Color.ps3Accent.gradient, in: RoundedRectangle(cornerRadius: 14))
                    }
                    .buttonStyle(.plain)

                    Button {
                        core.reset()
                        isPaused = false
                    } label: {
                        Label("Reiniciar", systemImage: "arrow.counterclockwise")
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(Color.ps3Card, in: RoundedRectangle(cornerRadius: 14))
                    }
                    .buttonStyle(.plain)

                    Button(role: .destructive) {
                        core.stop()
                        dismiss()
                    } label: {
                        Label("Salir a la biblioteca", systemImage: "xmark.circle")
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(Color.ps3Card, in: RoundedRectangle(cornerRadius: 14))
                    }
                    .buttonStyle(.plain)
                }
                .frame(maxWidth: 260)
            }
            .padding(28)
            .background(Color.ps3Background, in: RoundedRectangle(cornerRadius: 24))
            .padding(24)
        }
    }

    private func padButton(_ label: String, button: DualShock3Button) -> some View {
        Text(label)
            .font(.system(size: 16, weight: .bold, design: .rounded))
            .foregroundStyle(.white.opacity(0.92))
            .frame(width: 40, height: 40)
            .background(.white.opacity(controlOpacity * 0.28), in: Circle())
            .overlay(Circle().stroke(.white.opacity(controlOpacity * 0.55), lineWidth: 1))
            .gesture(
                DragGesture(minimumDistance: 0)
                    .onChanged { _ in core.setButton(button, pressed: true) }
                    .onEnded { _ in core.setButton(button, pressed: false) }
            )
            .accessibilityLabel("Control \(label)")
    }

    private func shoulderButton(_ label: String, button: DualShock3Button) -> some View {
        Text(label)
            .font(.caption.bold())
            .foregroundStyle(.white.opacity(0.92))
            .frame(width: 48, height: 28)
            .background(.white.opacity(controlOpacity * 0.26), in: RoundedRectangle(cornerRadius: 8))
            .overlay(RoundedRectangle(cornerRadius: 8).stroke(.white.opacity(controlOpacity * 0.5), lineWidth: 1))
            .gesture(
                DragGesture(minimumDistance: 0)
                    .onChanged { _ in core.setButton(button, pressed: true) }
                    .onEnded { _ in core.setButton(button, pressed: false) }
            )
            .accessibilityLabel("Botón \(label)")
    }

    private func metaButton(_ label: String, button: DualShock3Button, accent: Bool = false) -> some View {
        Text(label)
            .font(.caption2.bold())
            .foregroundStyle(.white.opacity(0.9))
            .padding(.horizontal, 10)
            .padding(.vertical, 6)
            .background(
                (accent ? Color.ps3Accent : .white).opacity(controlOpacity * (accent ? 0.55 : 0.24)),
                in: Capsule()
            )
            .gesture(
                DragGesture(minimumDistance: 0)
                    .onChanged { _ in core.setButton(button, pressed: true) }
                    .onEnded { _ in core.setButton(button, pressed: false) }
            )
            .accessibilityLabel("Botón \(label)")
    }
}

private struct AnalogStickView: View {
    let label: String
    let opacity: Double
    let onChange: (CGPoint) -> Void
    let onPress: (Bool) -> Void

    @State private var knobOffset: CGSize = .zero
    private let radius: CGFloat = 28

    var body: some View {
        ZStack {
            Circle()
                .fill(.white.opacity(opacity * 0.12))
                .overlay(Circle().stroke(.white.opacity(opacity * 0.4), lineWidth: 1))
                .frame(width: radius * 2, height: radius * 2)

            Circle()
                .fill(.white.opacity(opacity * 0.35))
                .frame(width: 28, height: 28)
                .overlay(Text(label).font(.system(size: 8, weight: .bold)).foregroundStyle(.white.opacity(0.85)))
                .offset(knobOffset)
        }
        .gesture(
            DragGesture(minimumDistance: 0)
                .onChanged { value in
                    let dx = value.translation.width
                    let dy = value.translation.height
                    let dist = sqrt(dx * dx + dy * dy)
                    let clamped = min(dist, radius)
                    let angle = atan2(dy, dx)
                    let x = cos(angle) * clamped
                    let y = sin(angle) * clamped
                    knobOffset = CGSize(width: x, height: y)
                    onChange(CGPoint(x: x / radius, y: y / radius))
                }
                .onEnded { _ in
                    knobOffset = .zero
                    onChange(.zero)
                }
        )
        .onLongPressGesture(minimumDuration: 0.25, pressing: { pressing in
            onPress(pressing)
        }, perform: {})
    }
}
