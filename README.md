# Emulador PS3

Proyecto de desarrollo de una aplicación en SwiftUI para un emulador de **PlayStation 3 (PS3)** en iOS.

## Descripción

Interfaz moderna y modular preparada para gestionar una biblioteca de juegos de PS3 (`.iso`, `.pkg`, `.bin`), configurar parámetros gráficos/de rendimiento y ofrecer controles táctiles **DualShock 3** completos mientras se conecta un núcleo de emulación real (por ejemplo, RPCS3 / MoltenVK).

> **Nota técnica:** La emulación nativa de PlayStation 3 (arquitectura Cell BE + RSX) en iOS está limitada actualmente por restricciones de memoria, JIT y compilación de shaders. Este proyecto deja lista la app, los controles y la arquitectura de puente (`PS3Core`) para futuras integraciones o streaming.

## Características actuales

- **Biblioteca de juegos**: Importación de archivos `.iso`, `.pkg` y `.bin`, persistencia en JSON y eliminación mediante menú contextual.
- **Controles DualShock 3**: D-Pad, botones `△ ○ □ ×`, gatillos `L1/L2/L3` y `R1/R2/R3`, `Select`, `Start`, `PS` y dos sticks analógicos interactivos.
- **Menú de pausa**: Pausa, reinicio y salida desde la pantalla de juego.
- **Configuración PS3**: Escala y opacidad de controles, indicador de FPS, escala de resolución, filtrado bilineal, frameskip, decodificador PPU/SPU y audio.
- **Arquitectura `PS3Core`**: Protocolo desacoplado listo para conectar un motor de emulación real en Objective-C/C++/Swift.

## Estructura del proyecto

```text
EmuladorPS3/
├── EmuladorPS3App.swift        # Punto de entrada SwiftUI
├── Core/
│   └── PS3Core.swift           # Protocolo del motor y tipos de entrada DualShock 3
├── Models/
│   ├── PS3Game.swift           # Modelo de juego PS3
│   └── GameLibrary.swift       # Gestión y persistencia de la biblioteca
├── Theme/
│   └── Color+PS3.swift         # Paleta de colores
└── Views/
    ├── ContentView.swift       # Biblioteca principal
    ├── GameScreen.swift        # Pantalla de juego y controles DualShock 3
    └── SettingsScreen.swift    # Ajustes de controles, vídeo, emulación y audio
project.yml                     # Configuración para XcodeGen
```

## Cómo compilar en Mac (Xcode)

1. Instala [XcodeGen](https://github.com/yonaskolb/XcodeGen) (`brew install xcodegen`).
2. Ejecuta `xcodegen generate` en la raíz del repositorio.
3. Abre `EmuladorPS3.xcodeproj` en Xcode, selecciona tu equipo de firma y compila para iOS.

## Estado del proyecto

🚧 En desarrollo (interfaz y arquitectura listas; núcleo de emulación pendiente de integración).

## Autor

Desarrollador independiente.
