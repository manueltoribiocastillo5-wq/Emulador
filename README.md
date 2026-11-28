# Emulador PSP para iOS

Aplicación SwiftUI para organizar copias de juegos de PSP, ajustar los controles táctiles y preparar una pantalla de juego en horizontal. **La interfaz y la importación están implementadas; todavía no ejecuta juegos.** Para eso falta integrar y compilar un núcleo de emulación PSP compatible con iOS, como PPSSPP, y conectar su API con `EmulatorScreen`.

## Abrir el proyecto

1. Abre `Emulador.xcodeproj` en Xcode 15 o posterior.
2. Selecciona el destino **iOS Simulator** o un iPhone/iPad y configura tu equipo de firma si Xcode lo solicita.
3. Ejecuta el esquema `Emulador`.
4. Pulsa **Importar juego** y selecciona una copia propia en formato `.iso`, `.cso` o `.pbp`.
5. Abre el juego para ver la interfaz horizontal y los controles. Sin un núcleo conectado, la pantalla muestra un aviso y no inicia la emulación.

## Incluye

- Biblioteca local e importación mediante el selector seguro de Archivos; los juegos se copian al contenedor privado de la app.
- Pantalla de juego con proporción PSP 16:9, botones táctiles estilo PSP, cruceta y sticks.
- Ajustes persistentes para tamaño/opacidad de controles, vibración, FPS, filtrado, audio y frameskip.
- Orientación vertical para la biblioteca y horizontal admitida durante el juego; iOS cambia la orientación según la rotación del dispositivo.
- Diseño oscuro adaptable y estados vacíos/errores básicos.

## Próximo paso: ejecutar juegos

Esta base no contiene BIOS, firmware ni juegos, y no incluye código de emulación. Para ejecutar juegos hay que integrar un núcleo PSP que permita distribución en una app iOS, respetar sus licencias y requisitos de atribución, compilarlo para los destinos necesarios y conectar ciclo de vida, vídeo, audio, input, estados y métricas reales. El indicador de FPS se mantiene como `—` hasta que exista esa integración; no presenta valores simulados.

Usa únicamente copias de juegos que tengas derecho a utilizar. No se proporciona firmware ni contenido comercial.