# Releasing

A release is a tag `vX.Y.Z` on a commit of `main`, pushed by a maintainer. The tag starts one workflow, `release.yml`, which publishes that commit everywhere. Nothing else publishes: no script, no merge, no other workflow.

## Where a version goes

| Registry | Name | Who puts it there |
|---|---|---|
| GitHub releases | `vX.Y.Z` | `release.yml`, with the version's section of `CHANGELOG.md` as the notes |
| PlatformIO registry | `Alteriom/Alteriom_EByte_LoRa_E220` | `platformio-publish.yml`, called by `release.yml` |
| npm | `alteriom-ebyte-lora-e220` | `release.yml` |
| GitHub Packages | `@alteriom/alteriom-ebyte-lora-e220` | `release.yml`; a failure here does not fail the release |
| Arduino Library Manager | `Alteriom_EByte_LoRa_E220` | Arduino's own indexer, which reads new tags about once an hour. Nothing here publishes to it |

The documentation site and the wiki follow `main`, not the tag: `documentation.yml` and `update-wiki.yml` publish them when a document changes.

## Set up once

The release needs two credentials. Neither is ever written in a file.

**PlatformIO.** A member of the `Alteriom` organization on PlatformIO runs `pio account token` and saves the result as the repository secret `PLATFORMIO_AUTH_TOKEN` (Settings, Secrets and variables, Actions).

**npm.** Use trusted publishing, which needs no secret: on npmjs.com open the package `alteriom-ebyte-lora-e220`, Settings, Trusted publishing, GitHub Actions, and enter:

| Field | Value |
|---|---|
| Organization or user | `Alteriom` |
| Repository | `alteriom-ebyte-lora-e220-library` |
| Workflow filename | `release.yml` |
| Environment name | leave empty |

Allow `npm publish`. The fields are case sensitive and npm checks them only when a publish is attempted. [npm's documentation](https://docs.npmjs.com/trusted-publishers) says a new configuration that does not publish within two days expires, so set it up shortly before the first tag.

The other way is a token: a granular access token that may publish this package, saved as the repository secret `NPM_TOKEN`. npm limits such a token to 90 days, and every older "classic" token was revoked on 2025-12-09, so a token from an earlier release no longer works. When both exist, npm uses trusted publishing first.

**Check them.** Actions, "Check release credentials", Run workflow. It publishes nothing: it asks PlatformIO and npm whether they accept the tokens, and says so. `release.yml` runs the same check first on every tag.

## Release a version

1. **Changes are on `main`**, each with an entry under `## [Unreleased]` in `CHANGELOG.md`.
2. **Choose the number.** It must be above what every registry already holds, because no registry lets a version be published twice:
   - PlatformIO: <https://registry.platformio.org/libraries/alteriom/Alteriom_EByte_LoRa_E220>
   - npm: `npm view alteriom-ebyte-lora-e220 versions`
   - tags: `git ls-remote --tags origin`
3. **Prepare it on a branch.**
   ```bash
   scripts/update-version.sh X.Y.Z   # the four version files, the install lines, the changelog section
   scripts/validate-library.sh       # the release check, locally
   ```
   Read the new `## [X.Y.Z]` section of `CHANGELOG.md`: it becomes the release notes word for word. Open a pull request. Its **Release check** job must be green.
4. **Merge** the pull request.
5. **Tag the merge commit and push the tag.** This is the release.
   ```bash
   git fetch origin
   git tag vX.Y.Z <merge commit>
   git push origin vX.Y.Z
   ```
6. **Watch "Create Release"** in Actions. Its summary lists each registry and the result.
7. **Confirm each registry** shows the version before telling anyone to use it. PlatformIO lists a package a few minutes after accepting it, and Arduino Library Manager within an hour or two.

## What the release check checks

`scripts/validate-library.sh` runs on every pull request and push (the **Release check** job of `build-test.yml`) and again on the tag, before anything is created:

- the version is the same in `library.properties`, `library.json`, `package.json` and the header of `LoRa_E220.h`, and on a tag it is the tag;
- the install lines in `README.md` and the site name that version;
- `CHANGELOG.md` has a dated, non-empty section for it;
- the npm package and the PlatformIO package, built but not sent, each contain the sources, the wrapper headers, `includes/`, the examples and the manifests, and nothing else of the repository.

What goes into the PlatformIO package is the `export.include` list of `library.json`; for npm it is the `files` list of `package.json`. A new source file or folder must be added to both, and to `PACKAGE_MUST_HAVE` in the script.

## When a release run fails

`release.yml` creates nothing until the tests, the release check and the credential check have passed, so a failure there leaves every registry untouched.

- **A credential was refused, or a registry was down.** Fix the secret or wait, then use **Re-run failed jobs** on the run. Each publishing job first asks its registry whether it already holds the version and skips it if so, so a second run cannot publish twice.
- **The same, but the run is gone.** Actions, "Create Release" (or "PlatformIO Registry Publishing" for that registry alone), Run workflow, and choose the tag under "Use workflow from". Both refuse to run from a branch.
- **The fault is in the code or in a workflow file.** A tag run always uses the files of its tag, so it cannot be repaired. Fix `main` and release the next patch number. Do not move or reuse a tag: Arduino's indexer and the registries may already hold it.

## Things that went wrong before

- **PlatformIO holds a 1.1.6 with no source code.** It was published by hand on 2025-09-30 from a directory under `/tmp`. PlatformIO applies the repository's `.gitignore` when no `export` list is given, the rule `/tmp/` then matched every file, and four files were left: the README and three manifests. 1.1.6 was never tagged or published anywhere else. That is why `library.json` now lists what to export, why the release check opens the package, and why the release after 1.1.5 is 1.1.7.
- **Most tag runs between v1.1.1 and v1.1.6 failed half way**, leaving the registries on different versions. The checks now come before the first publish.
- **The repository was renamed** from `EByte_LoRa_E220_Series_Library`. GitHub redirects the old address, but the Arduino Library Manager registry still lists the old one. If a new tag does not appear there, open a pull request on `arduino/library-registry` that replaces the old address with the new one in `repositories.txt`.
