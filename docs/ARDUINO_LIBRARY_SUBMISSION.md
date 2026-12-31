# Arduino Library Manager

## Where the library stands

The library is listed in Arduino Library Manager as `Alteriom_EByte_LoRa_E220`. Nothing in this repository publishes to it: Arduino's indexer reads the repository about once an hour and adds every new tag whose `library.properties` passes its checks. A release therefore reaches Library Manager by itself, an hour or two after the tag ([Releasing](releasing.md)).

For a tag to be accepted:

- `library.properties` carries the version of the tag, and that version was never indexed before;
- the library passes `arduino-lint` in Library Manager mode. The `library-validation` job of `build-test.yml` runs it on every pull request, so a problem shows before a tag does.

## The registry still names the old repository

The registry file [`repositories.txt`](https://github.com/arduino/library-registry/blob/main/repositories.txt) lists this library under the name the repository had before it was renamed, `Alteriom/EByte_LoRa_E220_Series_Library`. GitHub redirects that address, so indexing may keep working, but the entry should be corrected:

1. Fork [arduino/library-registry](https://github.com/arduino/library-registry).
2. In `repositories.txt`, replace `https://github.com/Alteriom/EByte_LoRa_E220_Series_Library` with `https://github.com/Alteriom/alteriom-ebyte-lora-e220-library`.
3. Open a pull request. A bot checks it and merges it when the change is valid.

## Checking a release

- In the Arduino IDE: **Tools** → **Manage Libraries**, search `Alteriom_EByte_LoRa_E220`, and look at the versions offered.
- With the CLI: `arduino-cli lib update-index && arduino-cli lib search Alteriom_EByte_LoRa_E220`.
- The workflow "Arduino Library Registry Submission" (Actions, Run workflow) prints whether the registry lists the repository.

If a tag does not appear after a few hours, the usual causes are a version in `library.properties` that differs from the tag, a version that was already indexed, or a lint error.
