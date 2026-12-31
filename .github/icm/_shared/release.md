---
verified_at: 2026-12-31
verified_commit: 994172aa78cfba21c1d286ae007e0ae7acb0605a
---

# Releasing — a person tags, the workflows publish

The procedure a person follows, with the credentials and the repair of a failed run, is [docs/releasing.md](../../../docs/releasing.md). This file is what an agent needs beside it.

## The version

Four files carry it and must agree: `library.properties` (`version=`), `library.json`, `package.json` and the header comment of `LoRa_E220.h` (`VERSION:`). `scripts/update-version.sh <x.y.z>` rewrites all four, the install lines of `README.md`, `docs/home.md`, `docs/quickstart.md` and `docs/installation.md`, and turns the "Unreleased" section of `CHANGELOG.md` into the dated section of that version (Keep a Changelog, Semantic Versioning, as its header says). `CHANGELOG.md` at the root is the only changelog: the release notes are its section for the version, and the site and the wiki get a copy when they are built. The tag is `v<x.y.z>` on the commit of `main` that carries that version.

## The release check

`scripts/validate-library.sh [--tag vX.Y.Z] [--require-pio]` publishes nothing and fails when a tag on this commit would go wrong: the four files disagree (or differ from the tag), an install line names another version, the changelog has no dated, non-empty section for the version, or the npm or PlatformIO package, built but not sent, lacks a source file or carries anything else of the repository. It runs as the `release-check` job of `build-test.yml` on every pull request and push, again on the tag before anything is created, and as `prepublishOnly` of `npm publish`.

What each package contains is a list, not a default: `export.include` in `library.json` for PlatformIO, `files` in `package.json` for npm. A new source file or folder goes into both and into `PACKAGE_MUST_HAVE` of the script.

## What a tag starts

A `v*` tag pushed by a person starts one workflow, `.github/workflows/release.yml`:

1. `tag`: the tag is `vX.Y.Z` and its commit is on `main`.
2. `tests` (`build-test.yml`, with the release check) and `credentials` (`release-credentials.yml`: PlatformIO accepts `PLATFORMIO_AUTH_TOKEN`; npm accepts `NPM_TOKEN` when that secret exists).
3. `release`: the GitHub release, with the version's section of `CHANGELOG.md` as its notes.
4. In parallel: npm as the unscoped `alteriom-ebyte-lora-e220` (trusted publishing bound to the file name `release.yml`, or the secret `NPM_TOKEN`); the PlatformIO registry as owner `Alteriom` through `platformio-publish.yml` (it compiles on three boards, checks the archive and publishes that archive); GitHub Packages as `@alteriom/alteriom-ebyte-lora-e220`, whose failure does not fail the run.

Each publishing job first asks its registry for the version and skips it when it is there, so "Re-run failed jobs" repairs a run. `release.yml` and `platformio-publish.yml` can also be run by hand from the tag ("Use workflow from", Tags) and refuse a branch. `release-credentials.yml` can be run by hand at any time. A tag run uses the workflow files of its tag: a fault in the code or in a workflow is fixed on `main` and released as the next patch number, never by moving a tag.

`arduino-submission.yml` only reports whether Arduino's registry lists the repository. The wiki and the site follow `main` (`update-wiki.yml`, `documentation.yml`), not the tag.

## Where each registry stands (read 2026-12-31)

| Registry | Latest | Read with |
|---|---|---|
| Tags | v1.1.5 | `git ls-remote --tags origin` |
| GitHub releases | v1.1.5; drafts named v1.1.6 and v1.1.0 exist without a tag of their own | `gh api repos/Alteriom/alteriom-ebyte-lora-e220-library/releases` |
| PlatformIO | 1.1.6, published 2025-09-30 by hand, and it holds no source code: four files, 15,990 bytes unpacked (the README and three manifests) | `https://api.registry.platformio.org/v3/packages/alteriom/library/Alteriom_EByte_LoRa_E220` |
| npm (unscoped) | 1.1.5 | `npm view alteriom-ebyte-lora-e220 versions` |
| GitHub Packages (scoped) | needs a token to read | the repository's Packages page |
| Arduino Library Manager | 1.1.5, listed under the repository's old address | `repositories.txt` of `arduino/library-registry`; the IDE's Library Manager |

So the release after 1.1.5 is 1.1.7: PlatformIO already has a 1.1.6, and a registry never takes the same version twice.

## Things that are easy to get wrong

- **A package can be published empty.** Without `export` in `library.json`, PlatformIO applies the repository's `.gitignore` to the package, and its rule `/tmp/` matches every file when the checkout is under `/tmp`: that is how 1.1.6 lost its sources. Keep the `export.include` list, and never pack or publish around the release check.
- **npm tokens expire.** A token that can publish lives 90 days at most and every "classic" token was revoked on 2025-12-09; a secret from an earlier release is dead. Trusted publishing is tied to the workflow file name `release.yml` and to the `repository` field of `package.json`: renaming either breaks the npm job.
- **The repository was renamed** from `Alteriom/EByte_LoRa_E220_Series_Library`. GitHub redirects the old name, Pages does not, and Arduino's registry still lists the old address (`docs/ARDUINO_LIBRARY_SUBMISSION.md`).
- **The scoped name in `package.json` is the GitHub Packages one** (`.npmrc` points `@alteriom` at GitHub's registry); the npm job of `release.yml` rewrites it to the unscoped name in its own checkout.
- **Old tag runs are gone.** GitHub no longer keeps the runs of the 2025 tags, and most of them failed half way. The proof that the pipeline works is the release check on `main` and, for the credentials, a run of `release-credentials.yml` by a person.
