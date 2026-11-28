import SwiftUI

struct EmulatorScreen: View {
    let game: GameItem
    @AppStorage("controlScale") private var controlScale = 1.0
    @AppStorage("controlOpacity") private var controlOpacity = 0.78
    @AppStorage("showFPS") private var showFPS = true
    @AppStorage("showTouchControls") private var showTouchControls = true
    @AppStorage("hapticsEnabled") private var hapticsEnabled = true

    var body: some View {
        GeometryReader { proxy in
            ZStack {
                Color.black.ignoresSafeArea()
                VStack(spacing: 0) {
                    gameDisplay
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                    if showTouchControls {
                        controlDeck
                            .frame(height: min(proxy.size.height * 0.36, 230))
                            .padding(.horizontal, 22)
                            .padding(.bottom, 8)
                    }
                }
                VStack {
                    HStack {
                        Text(game.name).lineLimit(1)
                        Spacer()
                        if showFPS { Text("FPS  —") }
                    }
                    .font(.caption.monospaced().weight(.semibold))
                    .foregroundStyle(.white.opacity(0.78))
                    .padding(.horizontal, 16)
                    .padding(.top, 8)
                    Spacer()
                }
                .allowsHitTesting(false)
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
        .toolbar(.hidden, for: .navigationBar)
        .statusBarHidden()
        .persistentSystemOverlays(.hidden)
    }

    private var gameDisplay: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 10).fill(Color(red: 0.025, green: 0.03, blue: 0.045))
            VStack(spacing: 12) {
                Image(systemName: "gamecontroller")
                    .font(.system(size: 34, weight: .light))
                    .foregroundStyle(Color.appAccent)
                Text("Núcleo PSP no conectado")
                    .font(.headline)
                    .foregroundStyle(.white)
                Text("La interfaz está preparada. La emulación se activará al integrar un núcleo compatible.")
                    .font(.caption)
                    .foregroundStyle(.white.opacity(0.55))
                    .multilineTextAlignment(.center)
                    .frame(maxWidth: 360)
            }
            .padding()
        }
        .aspectRatio(16 / 9, contentMode: .fit)
        .padding(.horizontal, 22)
        .padding(.top, 36)
    }

    private var controlDeck: some View {
        HStack(alignment: .center, spacing: 0) {
            VStack(spacing: 8) {
                ControlButton(label: "", symbol: "arrowtriangle.up.fill", size: 38, opacity: controlOpacity)
                HStack(spacing: 8) {
                    ControlButton(label: "", symbol: "arrowtriangle.left.fill", size: 38, opacity: controlOpacity)
                    ControlButton(label: "", symbol: "circle.fill", size: 38, opacity: controlOpacity, isGhost: true)
                    ControlButton(label: "", symbol: "arrowtriangle.right.fill", size: 38, opacity: controlOpacity)
                }
                ControlButton(label: "", symbol: "arrowtriangle.down.fill", size: 38, opacity: controlOpacity)
            }
            .scaleEffect(controlScale)
            Spacer(minLength: 10)
            VStack(spacing: 8) {
                HStack(spacing: 8) {
                    ControlButton(label: "△", symbol: nil, size: 42, opacity: controlOpacity)
                    ControlButton(label: "○", symbol: nil, size: 42, opacity: controlOpacity)
                }
                HStack(spacing: 8) {
                    ControlButton(label: "□", symbol: nil, size: 42, opacity: controlOpacity)
                    ControlButton(label: "×", symbol: nil, size: 42, opacity: controlOpacity)
                }
            }
            .scaleEffect(controlScale)
        }
        .padding(.vertical, 8)
    }
}

private struct ControlButton: View {
    let label: String
    let symbol: String?
    let size: CGFloat
    let opacity: Double
    var isGhost = false

    var body: some View {
        Button {} label: {
            Group {
                if let symbol {
                    Image(systemName: symbol).font(.system(size: 12, weight: .black))
                } else {
                    Text(label).font(.system(size: 23, weight: .medium, design: .rounded))
                }
            }
            .foregroundStyle(.white.opacity(isGhost ? 0.28 : 0.95))
            .frame(width: size, height: size)
            .background(.white.opacity(isGhost ? 0.07 : opacity * 0.30), in: Circle())
            .overlay(Circle().strokeBorder(.white.opacity(isGhost ? 0.08 : opacity * 0.6), lineWidth: 1.2))
        }
        .buttonStyle(.plain)
        .accessibilityLabel(label.isEmpty ? (symbol ?? "control") : label)
    }
}
