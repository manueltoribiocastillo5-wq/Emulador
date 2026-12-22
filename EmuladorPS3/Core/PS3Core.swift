import Foundation
import CoreGraphics

enum DualShock3Button: String, CaseIterable, Sendable {
    case dpadUp, dpadDown, dpadLeft, dpadRight
    case triangle, circle, square, cross
    case l1, l2, l3
    case r1, r2, r3
    case select, start, ps
}

enum AnalogStick: Sendable {
    case left
    case right
}

struct PS3CoreConfig: Sendable {
    var resolutionScale: Double = 1.0
    var bilinearFiltering: Bool = true
    var frameskip: Int = 0
    var audioEnabled: Bool = true
    var ppuDecoder: String = "Recompiler"
    var spuDecoder: String = "Recompiler"
}

enum PS3CoreState: Equatable, Sendable {
    case idle
    case running
    case paused
    case error(String)
}

@MainActor
protocol PS3CoreEngine: AnyObject {
    var state: PS3CoreState { get }
    var currentFPS: Double { get }
    func load(gameURL: URL, config: PS3CoreConfig) throws
    func start()
    func pause()
    func resume()
    func reset()
    func stop()
    func setButton(_ button: DualShock3Button, pressed: Bool)
    func setStick(_ stick: AnalogStick, position: CGPoint)
}

/// Implementación placeholder mientras se conecta un núcleo real (p. ej. RPCS3 / MoltenVK).
@MainActor
final class StubPS3Core: ObservableObject, PS3CoreEngine {
    @Published private(set) var state: PS3CoreState = .idle
    @Published private(set) var currentFPS: Double = 0.0
    @Published private(set) var lastInput: String = "Ninguna"

    private var loadedURL: URL?

    func load(gameURL: URL, config: PS3CoreConfig) throws {
        loadedURL = gameURL
        state = .paused
    }

    func start() {
        guard loadedURL != nil else { return }
        state = .running
    }

    func pause() {
        state = .paused
    }

    func resume() {
        guard loadedURL != nil else { return }
        state = .running
    }

    func reset() {
        guard loadedURL != nil else { return }
        currentFPS = 0.0
        state = .running
    }

    func stop() {
        loadedURL = nil
        currentFPS = 0.0
        state = .idle
    }

    func setButton(_ button: DualShock3Button, pressed: Bool) {
        lastInput = pressed ? button.rawValue.uppercased() : "—"
    }

    func setStick(_ stick: AnalogStick, position: CGPoint) {
        if abs(position.x) > 0.1 || abs(position.y) > 0.1 {
            let label = stick == .left ? "L-STICK" : "R-STICK"
            lastInput = String(format: "%@ (%.2f, %.2f)", label, position.x, position.y)
        }
    }
}
