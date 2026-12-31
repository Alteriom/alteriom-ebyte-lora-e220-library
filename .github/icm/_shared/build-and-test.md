---
verified_at: 2026-12-31
verified_commit: 994172aa78cfba21c1d286ae007e0ae7acb0605a
---

# Build, test, and what counts as evidence

What CI runs is `.github/workflows/build-test.yml`; read its steps rather than copying them anywhere.

## Run what CI runs

```bash
# compile a sketch against this checkout, as the matrix does (arduino-cli 1.0.4; install the cores first)
arduino-cli compile --fqbn arduino:avr:uno --library . examples/01_getConfiguration/01_getConfiguration.ino
arduino-cli compile --fqbn esp32:esp32:esp32 --library . examples/01_setConfiguration/01_setConfiguration.ino
arduino-cli compile --fqbn esp8266:esp8266:nodemcuv2 --library . examples/01_getConfiguration/01_getConfiguration.ino
pio test -e native                                      # the Unity tests in test/ (platformio.ini)
arduino-lint --library-manager update --compliance strict   # the layout and manifests, as the lint job does
```

The ESP32 and ESP8266 cores need their board-manager URLs (the "Install Arduino platforms" step). Use your own `arduino-cli` (CI installs 1.0.4 with `arduino/setup-arduino-cli`); `/bin/` is ignored for a local copy (`.gitignore`). `scripts/validate-library.sh` checks the manifests and the file layout before a release.

## What CI runs, and when

| Workflow, job | Runs | On |
|---|---|---|
| `build-test.yml` `arduino-compile-test` | the two `01_` sketches on `arduino:avr:uno`, `esp32:esp32:esp32`, `esp8266:esp8266:nodemcuv2` | push and pull request to `main`; called by `release.yml` |
| `build-test.yml` `platformio-test` | `pio test -e native` | same |
| `build-test.yml` `library-validation` | `arduino-lint`, strict, library-manager `update` | same |
| `build-test.yml` `release-check` | `scripts/validate-library.sh --require-pio`: versions, changelog, and the contents of the npm and PlatformIO packages ([release.md](release.md)) | same |
| `test-platformio.yml` | `library.json` validation and compilation for Uno, ESP32, ESP8266 under PlatformIO | push to `main` touching `library.json` or `LoRa_E220.*`; dispatch |
| `documentation.yml` | checks the Docsify site and deploys `docs/` to GitHub Pages | push to `main` touching `docs/**` or any `.md`; pull requests build only |
| `update-wiki.yml`, `wiki-integration.yml` | push pages to the repository wiki; generate wiki templates | push to `main` touching `docs/`, `README.md`, `examples/` |
| `release.yml`, `platformio-publish.yml`, `release-credentials.yml` | the release ([release.md](release.md)) | a `v*` tag starts `release.yml`, which calls the other two; each can be run by hand |
| `arduino-submission.yml` | reports whether Arduino's registry lists the repository | dispatch; a published release |
| `icm-check.yml` | the workspace files compile to the ICM standard | changes to the entry files or `.github/icm/`; weekly with `--strict` |

CodeQL runs as GitHub's default setup, weekly, not from a workflow here.

## Evidence

- **The native test compiles the library itself.** `test/library_source.cpp` includes `LoRa_E220.cpp` on top of the minimal Arduino core in `test/native_shim/` (`platformio.ini`, `env:native`), and `test/test_lora_e220.cpp` drives it against a fake module on the UART. The fake answers register reads and writes, at once, late (`answerDelayMs`) or not at all, on a simulated clock. A green `pio test -e native` proves the configuration, register-read and register-write logic and what a failed response holds, not radio behaviour, a real module's timing or a platform `#if`.
- What does prove a change: every sketch it touches compiling for AVR, ESP32 and ESP8266 (more boards if it touches a platform `#if`), `arduino-lint` clean, and for behaviour on the air a run on a module with the serial output and the module variant (E220-400T22D, -900T30D, ...). Say which of these you have; if there is no module run, say so.
