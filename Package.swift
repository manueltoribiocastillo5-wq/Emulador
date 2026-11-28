// swift-tools-version: 5.9
import PackageDescription

let package = Package(
    name: "Emulador",
    platforms: [.iOS(.v16)],
    products: [
        .iOSApplication(name: "Emulador", targets: ["Emulador"], bundleIdentifier: "com.manuel.Emulador", teamIdentifier: "", displayVersion: "1.0", bundleVersion: "1", appIcon: .placeholder(icon: .gameController), accentColor: .presetColor(.purple), supportedDeviceFamilies: [.phone, .pad], supportedInterfaceOrientations: [.portrait, .landscapeLeft, .landscapeRight])
    ],
    targets: [
        .executableTarget(name: "Emulador", path: "Emulador")
    ]
)
