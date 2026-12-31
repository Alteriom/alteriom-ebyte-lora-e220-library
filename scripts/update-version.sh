#!/bin/bash
# Prepare a version of the Alteriom EByte LoRa E220 library.
#
# Usage: scripts/update-version.sh <x.y.z>
#
# Writes the version into the four files that carry it (library.properties,
# library.json, package.json, the header comment of LoRa_E220.h) and into the
# install lines of the README and the site, and turns the
# "Unreleased" section of CHANGELOG.md into the section of that version, dated
# today. It commits nothing, tags nothing and publishes nothing: the steps that
# follow are in docs/releasing.md.

set -e
cd "$(dirname "$0")/.."

if [ $# -ne 1 ]; then
    echo "Usage: $0 <x.y.z>"
    echo "Example: $0 1.1.7"
    exit 1
fi

NEW_VERSION=$1
if ! echo "$NEW_VERSION" | grep -Eq '^[0-9]+\.[0-9]+\.[0-9]+$'; then
    echo "❌ '$NEW_VERSION' is not a version of the form x.y.z (no leading v)"
    exit 1
fi

echo "Updating version to $NEW_VERSION..."

sed -i "s/^version=.*/version=$NEW_VERSION/" library.properties
sed -i "s/\"version\": \"[^\"]*\"/\"version\": \"$NEW_VERSION\"/" library.json
sed -i "s/\"version\": \"[^\"]*\"/\"version\": \"$NEW_VERSION\"/" package.json
sed -i "s/VERSION: .*/VERSION: $NEW_VERSION/" LoRa_E220.h


# The install lines of the README and the site name the version too.
INSTALL_DOCS="README.md docs/home.md docs/quickstart.md docs/installation.md"
for doc in $INSTALL_DOCS; do
    if [ -f "$doc" ]; then sed -i -E "s/(Alteriom_EByte_LoRa_E220@\\^)[0-9]+\\.[0-9]+\\.[0-9]+/\\1$NEW_VERSION/g" "$doc"; fi
done

echo "Version written to library.properties, library.json, package.json, LoRa_E220.h and the install lines"

TODAY=$(date +%Y-%m-%d)
if grep -q "^## \[$NEW_VERSION\]" CHANGELOG.md; then
    echo "CHANGELOG.md already has a section for $NEW_VERSION: left as it is"
elif grep -q "^## \[Unreleased\]" CHANGELOG.md; then
    # Keep an empty "Unreleased" heading on top for the next change.
    awk -v v="$NEW_VERSION" -v d="$TODAY" '
        /^## \[Unreleased\]/ && !done { print; print ""; print "## [" v "] - " d; done = 1; next }
        { print }' CHANGELOG.md > CHANGELOG.md.new
    mv CHANGELOG.md.new CHANGELOG.md
    echo "CHANGELOG.md: the Unreleased entries are now section [$NEW_VERSION] - $TODAY"
else
    echo "⚠️  CHANGELOG.md has no Unreleased section: add '## [$NEW_VERSION] - $TODAY' and its entries by hand"
fi

echo ""
echo "Next steps (docs/releasing.md):"
echo "1. Read the [$NEW_VERSION] section of CHANGELOG.md: it becomes the release notes"
echo "2. Run scripts/validate-library.sh"
echo "3. Commit on a branch and open a pull request; its 'Release check' job must be green"
echo "4. After the merge, a person tags the merge commit: git tag v$NEW_VERSION <commit> && git push origin v$NEW_VERSION"
