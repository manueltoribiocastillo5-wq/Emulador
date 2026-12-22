<p align="center">
  <img src="assets/logo.jpg" alt="Logo Emulador PS3" width="140" />
</p>

# Emulador PS3

Proyecto de desarrollo de una interfaz y arquitectura modular para un emulador de **PlayStation 3 (PS3)** multiplataforma (Windows, macOS, Linux, Android y iPhone/iOS).

<p align="center">
  <img src="assets/preview.jpg" alt="Vista previa Emulador PS3 XMB" width="100%" />
</p>

> ⚠️ **Aviso importante y estado del proyecto:**
> Actualmente este repositorio contiene la **interfaz en SwiftUI (iOS)**, la **vista previa web interactiva** (`preview/index.html`) y el protocolo base `PS3Core`. **El núcleo de emulación real (Cell BE + RSX) todavía está en desarrollo**, por lo que aún no existen instaladores compilados (`.exe`, `.apk`, `.ipa`, `.dmg`, `.AppImage`) listos para ejecutar juegos comerciales.

## ⚠️ Requisitos mínimos recomendados (para emulación real de PS3)

Emular PlayStation 3 requiere una cantidad considerable de CPU, RAM y soporte de gráficos modernos (Vulkan/Metal):

| Plataforma | CPU | RAM | Gráficos (GPU) | Sistema operativo | Almacenamiento |
| --- | --- | --- | --- | --- | --- |
| **Windows** | 64-bit, 4–6 núcleos con AVX2 (ej. Intel Core i5 / Ryzen 5) | 8 GB mínimo (16 GB rec.) | GPU compatible con Vulkan | Windows 10 / 11 (64-bit) | 10 GB+ libres |
| **macOS** | Apple Silicon (M1 o superior) o Intel AVX2 | 8 GB mínimo (16 GB rec.) | Metal / MoltenVK | macOS 13+ | 10 GB+ libres |
| **Linux** | 64-bit, 4–6 núcleos con AVX2 | 8 GB mínimo (16 GB rec.) | GPU compatible con Vulkan | Distribución 64-bit moderna | 10 GB+ libres |
| **Android** | Snapdragon 8 Gen 1 / Dimensity 9000 o similar | 8 GB mínimo (12 GB rec.) | Vulkan 1.1+ | Android 11+ (64-bit) | 10 GB+ libres |
| **iPhone (iOS)** | Chip A15 Bionic o superior | 6 GB+ (limitado por iOS) | Metal | iOS 17+ | 10 GB+ libres |

> **Nota para móviles (iPhone y Android):** La emulación nativa de PS3 en teléfonos está fuertemente limitada por el calor, la memoria RAM disponible y las restricciones de compilación JIT (especialmente en iOS).

## Plataformas y descargas

- **Vista previa web interactiva (funciona en celular y PC):** [`preview/index.html`](preview/index.html)
- **iPhone / iPad (código fuente SwiftUI):** Carpeta `EmuladorPS3/` + `project.yml` (compilar en Mac con XcodeGen y Xcode).
- **Windows / macOS / Linux / Android:** Próximamente en la pestaña **Releases** de este repositorio cuando se integre un núcleo de emulación real (p. ej. RPCS3 / Vulkan / MoltenVK).

## Características actuales

- **Biblioteca de juegos**: Importación de archivos `.iso`, `.pkg` y `.bin`, persistencia en JSON y eliminación mediante menú contextual.
- **Descarga por URL**: Barra de progreso en tiempo real del `0%` al `100%` con opción para cancelar.
- **Firmware PS3 (`PS3UPDAT.PUP`)**: Sección en Configuración para gestionar y descargar tu propio archivo oficial `.pup`.
- **Controles DualShock 3 movibles y ajustables**: D-Pad, `△ ○ □ ×`, `L1/L2/L3`, `R1/R2/R3`, `SEL`, `PS`, `STA` y dos sticks analógicos arrastrables. Puedes ajustar tamaño, opacidad y mover cualquier grupo de botones.
- **Modo horizontal y Estirar pantalla**: Ajuste para llenar la pantalla del celular detrás de los controles.
- **Menú de pausa y configuración PS3**: Escala de resolución, filtrado bilineal, frameskip, decodificador PPU/SPU y audio.

## Estructura del proyecto

```text
EmuladorPS3/
├── EmuladorPS3App.swift        # Punto de entrada SwiftUI
├── Core/
│   └── PS3Core.swift           # Protocolo del motor y tipos DualShock 3
├── Models/
│   ├── PS3Game.swift           # Modelo de juego PS3
│   └── GameLibrary.swift       # Biblioteca y descarga por URL (0-100%)
├── Theme/
│   └── Color+PS3.swift         # Paleta de colores
└── Views/
    ├── ContentView.swift       # Biblioteca principal y barra de descarga
    ├── GameScreen.swift        # Pantalla horizontal y controles DualShock 3
    └── SettingsScreen.swift    # Ajustes PS3, estirar pantalla y firmware PUP
preview/
└── index.html                  # Vista previa web interactiva
project.yml                     # Configuración para XcodeGen
```

## Cómo compilar en Mac (Xcode)

1. Instala [XcodeGen](https://github.com/yonaskolb/XcodeGen) (`brew install xcodegen`).
2. Ejecuta `xcodegen generate` en la raíz del repositorio.
3. Abre `EmuladorPS3.xcodeproj` en Xcode, selecciona tu equipo de firma y compila para iOS.

## Autor

Desarrollador independiente.
