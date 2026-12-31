# Installation Guide

## Prerequisites

- A supported board: Arduino (AVR), ESP32, ESP8266, STM32, SAMD or Raspberry Pi Pico
- An EByte LoRa E220 module
- Arduino IDE 2.x, or PlatformIO

## PlatformIO

Add the library to `platformio.ini`:

```ini
[env:your_board]
platform = your_platform
board = your_board
framework = arduino
lib_deps =
    Alteriom/Alteriom_EByte_LoRa_E220@^1.1.6
```

To build against an exact release, name its tag instead:

```ini
lib_deps =
    https://github.com/Alteriom/alteriom-ebyte-lora-e220-library.git#v1.1.5
```

> Version 1.1.6 on the PlatformIO registry was published without its source files. Use a later version, or a tag as above.

## Arduino IDE

### Library Manager

1. Open **Tools** → **Manage Libraries**
2. Search for `Alteriom_EByte_LoRa_E220`
3. Click **Install**

### From a release

1. Open the [releases](https://github.com/Alteriom/alteriom-ebyte-lora-e220-library/releases) and download the source archive (ZIP) of a version
2. In the Arduino IDE: **Sketch** → **Include Library** → **Add .ZIP Library**

### With git

```bash
cd ~/Documents/Arduino/libraries/
git clone https://github.com/Alteriom/alteriom-ebyte-lora-e220-library.git Alteriom_EByte_LoRa_E220
```

## npm

The same files are published to npm for tooling that fetches Arduino libraries that way:

```bash
npm install alteriom-ebyte-lora-e220
```

## Verification

1. Restart the Arduino IDE
2. Open **File** → **Examples** → **Alteriom_EByte_LoRa_E220** → `01_getConfiguration`
3. Compile it for your board

In a sketch, include the library with:

```cpp
#include "Alteriom_EByte_LoRa_E220.h"
```

## Next Steps

- [Quick Start Guide](quickstart.md) - Get up and running in 5 minutes
- [Wiring Guide](wiring.md) - Connect your E220 module
- [Examples Library](examples.md) - Explore code examples

## Troubleshooting

1. **Library not found**: check the Arduino libraries folder (`Documents/Arduino/libraries/` on Windows and macOS, `~/Arduino/libraries/` on Linux)
2. **`LoRa_E220.h: No such file` with PlatformIO and version 1.1.6**: that registry version has no source files, see the note above
3. **Two E220 libraries installed**: this fork and the original `EByte LoRa E220 library` define the same class; keep one
