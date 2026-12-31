#!/bin/bash
# Release check for the Alteriom EByte LoRa E220 library.
#
# Answers one question: if this commit were tagged, would every registry get a
# complete package of one and the same version? It publishes nothing.
#
# Usage: scripts/validate-library.sh [--tag vX.Y.Z] [--require-pio]
#
#   --tag vX.Y.Z    the tag about to be pushed: it must be "v" + the version in
#                   the manifests. On a tag run in GitHub Actions the tag is
#                   read from GITHUB_REF_NAME, so the option is not needed.
#   --require-pio   fail when PlatformIO Core is not installed instead of
#                   skipping the PlatformIO package check (CI passes it).
#
# Run by the "release-check" job of build-test.yml on every pull request and
# push, by release.yml (through build-test.yml) before anything is created,
# and by `npm publish` (prepublishOnly).

cd "$(dirname "$0")/.." || exit 1

TAG=""
REQUIRE_PIO=0
while [ $# -gt 0 ]; do
    case "$1" in
        --tag) TAG="$2"; shift 2 ;;
        --require-pio) REQUIRE_PIO=1; shift ;;
        -h|--help) sed -n '2,17p' "$0" | sed 's/^# \{0,1\}//'; exit 0 ;;
        *) echo "Unknown option: $1"; exit 2 ;;
    esac
done
if [ -z "$TAG" ] && [ "$GITHUB_REF_TYPE" = "tag" ]; then
    TAG="$GITHUB_REF_NAME"
fi

echo "🔍 Validating Alteriom EByte LoRa E220 Library..."
echo "================================================"

ERRORS=0
WARNINGS=0
fail() { echo "  ❌ $1"; ERRORS=$((ERRORS + 1)); }
warn() { echo "  ⚠️  $1"; WARNINGS=$((WARNINGS + 1)); }
pass() { echo "  ✅ $1"; }

# What every published package must contain, and what none may contain.
PACKAGE_MUST_HAVE=(
    "LoRa_E220.h"
    "LoRa_E220.cpp"
    "Alteriom_EByte_LoRa_E220.h"
    "EByte_LoRa_E220_library.h"
    "EByte_LoRa_E220.h"
    "includes/statesNaming.h"
    "examples/01_getConfiguration/01_getConfiguration.ino"
    "library.properties"
    "library.json"
    "keywords.txt"
    "README.md"
    "LICENSE.md"
    "CHANGELOG.md"
)
PACKAGE_MUST_NOT_HAVE='^(\.github/|scripts/|test/|test_simple/|resources/|docs/|wiki/|node_modules/|AGENTS\.md$|CLAUDE\.md$|\.npmrc$)'

# check_file_list <label> <file with one packaged path per line>
check_file_list() {
    local label="$1" list="$2" missing=0 f unwanted
    for f in "${PACKAGE_MUST_HAVE[@]}"; do
        if ! grep -qxF "$f" "$list"; then
            fail "$label package lacks $f"
            missing=1
        fi
    done
    unwanted=$(grep -E "$PACKAGE_MUST_NOT_HAVE" "$list" | head -5)
    if [ -n "$unwanted" ]; then
        fail "$label package carries files that are not the library: $(echo "$unwanted" | tr '\n' ' ')"
        missing=1
    fi
    if [ "$missing" -eq 0 ]; then
        pass "$label package: $(wc -l < "$list" | tr -d ' ') files, sources and examples present, nothing else"
    fi
}

echo "📁 Checking required files..."
REQUIRED_FILES=(
    "library.properties"
    "library.json"
    "package.json"
    "LoRa_E220.h"
    "LoRa_E220.cpp"
    "Alteriom_EByte_LoRa_E220.h"
    "EByte_LoRa_E220_library.h"
    "EByte_LoRa_E220.h"
    "includes/statesNaming.h"
    "CHANGELOG.md"
    "LICENSE.md"
    "README.md"
    "keywords.txt"
    "examples"
    "docs/releasing.md"
    ".github/workflows/build-test.yml"
    ".github/workflows/release.yml"
    ".github/workflows/platformio-publish.yml"
)
for file in "${REQUIRED_FILES[@]}"; do
    if [ -e "$file" ]; then
        pass "$file"
    else
        fail "$file (MISSING)"
    fi
done

echo ""
echo "🔢 Checking version consistency..."
VERSION_PROPERTIES=$(grep "^version=" library.properties | cut -d'=' -f2 | tr -d '\r')
VERSION_JSON=$(grep '"version"' library.json | head -1 | cut -d'"' -f4)
VERSION_PACKAGE=$(grep '"version"' package.json | head -1 | cut -d'"' -f4)
VERSION_HEADER=$(grep "VERSION:" LoRa_E220.h | head -1 | sed 's/.*VERSION: *//' | tr -d '\r ')

echo "  library.properties: $VERSION_PROPERTIES"
echo "  library.json:       $VERSION_JSON"
echo "  package.json:       $VERSION_PACKAGE"
echo "  LoRa_E220.h:        $VERSION_HEADER"

VERSION="$VERSION_PROPERTIES"
if [ "$VERSION_PROPERTIES" = "$VERSION_JSON" ] && [ "$VERSION_JSON" = "$VERSION_PACKAGE" ] && [ "$VERSION_PACKAGE" = "$VERSION_HEADER" ]; then
    pass "All versions match: $VERSION"
else
    fail "Version mismatch: run scripts/update-version.sh <x.y.z>"
fi
if echo "$VERSION" | grep -Eq '^[0-9]+\.[0-9]+\.[0-9]+$'; then
    pass "Version is x.y.z"
else
    fail "Version '$VERSION' is not x.y.z"
fi
if [ -n "$TAG" ]; then
    if [ "$TAG" = "v$VERSION" ]; then
        pass "Tag $TAG matches the version in the manifests"
    else
        fail "Tag $TAG does not match the version in the manifests (v$VERSION): the tag was put on the wrong commit, or the version was not bumped"
    fi
fi

STALE_INSTALL=$(grep -Hno 'Alteriom_EByte_LoRa_E220@\^[0-9][0-9.]*' README.md docs/home.md docs/quickstart.md docs/installation.md 2>/dev/null | grep -v "@^$VERSION\$")
if [ -z "$STALE_INSTALL" ]; then
    pass "The install lines of the README and the site name $VERSION"
else
    fail "Install lines name another version (scripts/update-version.sh rewrites them): $(echo "$STALE_INSTALL" | tr '\n' ' ')"
fi

echo ""
echo "🔗 Checking repository URLs..."
REPO_URL="https://github.com/Alteriom/alteriom-ebyte-lora-e220-library"
for manifest in library.properties library.json package.json; do
    if grep -q "$REPO_URL" "$manifest"; then
        pass "$manifest names $REPO_URL"
    else
        fail "$manifest does not name $REPO_URL"
    fi
done

echo ""
echo "📋 Checking Arduino Library Manager compliance..."
if grep -q "^name=Alteriom_EByte_LoRa_E220" library.properties; then
    pass "Library name correct"
else
    fail "Library name incorrect"
fi
if grep -q "^includes=Alteriom_EByte_LoRa_E220.h" library.properties; then
    pass "Main header specified correctly"
else
    fail "Main header not specified correctly"
fi
EXAMPLE_COUNT=$(find examples -name "*.ino" 2>/dev/null | wc -l | tr -d ' ')
if [ "$EXAMPLE_COUNT" -ge 5 ]; then
    pass "Examples directory contains $EXAMPLE_COUNT sketches (minimum 5)"
else
    fail "Examples directory contains only $EXAMPLE_COUNT sketches (minimum 5 required)"
fi

echo ""
echo "🏗️  Checking header file structure..."
if grep -q "#ifndef LoRa_E220_h" LoRa_E220.h && grep -q "#define LoRa_E220_h" LoRa_E220.h; then
    pass "Header guards present in LoRa_E220.h"
else
    fail "Header guards missing in LoRa_E220.h"
fi
if grep -q "Alteriom" LoRa_E220.h; then
    pass "Alteriom attribution present"
else
    warn "Alteriom attribution not found in header"
fi

echo ""
echo "📝 Checking the changelog..."
# CHANGELOG.md at the root is the only changelog: the release notes, the
# documentation site and the wiki are all made from it.
if [ -e docs/CHANGELOG.md ]; then
    fail "docs/CHANGELOG.md exists: the changelog is CHANGELOG.md at the root, and the site gets its copy at build time"
fi
CHANGELOG_HEADING=$(grep -m1 "^## \[$VERSION\]" CHANGELOG.md)
if [ -z "$CHANGELOG_HEADING" ]; then
    fail "CHANGELOG.md has no section for version $VERSION"
else
    if echo "$CHANGELOG_HEADING" | grep -Eq "^## \[$VERSION\] - [0-9]{4}-[0-9]{2}-[0-9]{2}$"; then
        pass "CHANGELOG.md has a dated section for version $VERSION"
    else
        fail "CHANGELOG.md heading for $VERSION is not '## [$VERSION] - YYYY-MM-DD': $CHANGELOG_HEADING"
    fi
    NOTES=$(awk -v v="$VERSION" 'index($0, "## [" v "]") == 1 {flag=1; next} /^## \[/ {flag=0} flag' CHANGELOG.md | grep -c '[^[:space:]]')
    if [ "$NOTES" -gt 0 ]; then
        pass "The $VERSION section has $NOTES lines for the release notes"
    else
        fail "The $VERSION section of CHANGELOG.md is empty: the release would have no notes"
    fi
fi

echo ""
echo "⚙️  Checking the workflows..."
if command -v python3 >/dev/null 2>&1 && python3 -c "import yaml" 2>/dev/null; then
    for workflow in .github/workflows/*.yml; do
        if python3 -c "import sys, yaml; yaml.safe_load(open(sys.argv[1]))" "$workflow" 2>/dev/null; then
            pass "$(basename "$workflow") is valid YAML"
        else
            fail "$(basename "$workflow") has YAML syntax errors"
        fi
    done
else
    warn "python3 with PyYAML not available, skipping YAML validation"
fi

echo ""
echo "📦 Checking what each registry would receive..."
WORK=$(mktemp -d)
trap 'rm -rf "$WORK"' EXIT

if command -v npm >/dev/null 2>&1 && command -v node >/dev/null 2>&1; then
    if npm pack --dry-run --json --ignore-scripts > "$WORK/npm.json" 2> "$WORK/npm.err"; then
        node -e 'const p = JSON.parse(require("fs").readFileSync(process.argv[1], "utf8"));
                 for (const f of p[0].files) console.log(f.path);' "$WORK/npm.json" > "$WORK/npm.txt"
        check_file_list "npm" "$WORK/npm.txt"
    else
        fail "npm pack --dry-run failed: $(tail -3 "$WORK/npm.err" | tr '\n' ' ')"
    fi
else
    warn "npm not available, skipping the npm package check"
fi

if command -v pio >/dev/null 2>&1; then
    mkdir -p "$WORK/pio"
    if pio pkg pack --output "$WORK/pio/" > "$WORK/pio.log" 2>&1; then
        tar -tzf "$WORK"/pio/*.tar.gz | sed 's|^\./||' | grep -v '/$' > "$WORK/pio.txt"
        check_file_list "PlatformIO" "$WORK/pio.txt"
    else
        fail "pio pkg pack failed: $(tail -3 "$WORK/pio.log" | tr '\n' ' ')"
    fi
elif [ "$REQUIRE_PIO" -eq 1 ]; then
    fail "PlatformIO Core is not installed and --require-pio was given"
else
    warn "PlatformIO Core not installed, skipping the PlatformIO package check (pip install platformio)"
fi

echo ""
echo "📊 Validation Results"
echo "===================="
if [ "$ERRORS" -eq 0 ] && [ "$WARNINGS" -eq 0 ]; then
    echo "🎉 SUCCESS: the release check passes for version $VERSION."
elif [ "$ERRORS" -eq 0 ]; then
    echo "✅ PASSED: no errors, $WARNINGS warnings (a check was skipped, see above)."
else
    echo "❌ FAILED: $ERRORS errors and $WARNINGS warnings."
    echo "Fix the errors above before a tag is pushed."
    exit 1
fi
echo ""
echo "Releasing is described in docs/releasing.md."
exit 0
