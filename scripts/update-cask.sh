#!/bin/bash
# Points Casks/chute.rb at a Chute release.
#
#   scripts/update-cask.sh           the newest version in the appcast
#   scripts/update-cask.sh 1.3.0     a version you name
#
# Nothing is changed unless the download is signed by Chute's team, notarized,
# and the version it says it is. Runs on macOS only.
set -euo pipefail

feed="https://download.chute.life/macos/appcast.xml"
team="FYT366469V"
root="$(cd "$(dirname "$0")/.." && pwd)"
cask="${root}/Casks/chute.rb"

fail()
{
  echo "error: $*" >&2
  exit 1
}

work="$(mktemp -d)"
trap 'rm -rf "${work}"' EXIT

version="${1:-}"
if [[ -z "${version}" ]]
then
  curl -fsSL -o "${work}/appcast.xml" "${feed}" || fail "could not read the appcast"
  sed -n 's/.*sparkle:shortVersionString="\([^"]*\)".*/\1/p' "${work}/appcast.xml" >"${work}/versions"
  version="$(sort -t. -k1,1n -k2,2n -k3,3n "${work}/versions" | tail -1)"
fi
[[ "${version}" =~ ^[0-9]+(\.[0-9]+)+$ ]] || fail "not a version: '${version}'"

url="https://download.chute.life/macos/${version}/ChuteMac.${version}.zip"
echo "Downloading ${url}"
curl -fsSL -o "${work}/chute.zip" "${url}" || fail "download failed"
ditto -x -k "${work}/chute.zip" "${work}/app"
app="${work}/app/ChuteMac.app"
[[ -d "${app}" ]] || fail "no ChuteMac.app in the archive"

codesign --verify --deep --strict "${app}" || fail "the signature is not valid"
signature="$(codesign -dv "${app}" 2>&1)"
[[ "${signature}" == *"TeamIdentifier=${team}"* ]] || fail "not signed by team ${team}"
spctl --assess --type execute "${app}" || fail "Gatekeeper rejects the app"
xcrun stapler validate -q "${app}" || fail "no notarization ticket is stapled"

plist="${app}/Contents/Info.plist"
found="$(/usr/libexec/PlistBuddy -c 'Print CFBundleShortVersionString' "${plist}")"
[[ "${found}" == "${version}" ]] || fail "the app says it is ${found}, not ${version}"
minimum="$(/usr/libexec/PlistBuddy -c 'Print LSMinimumSystemVersion' "${plist}")"

sum="$(shasum -a 256 "${work}/chute.zip")"
sha="${sum%% *}"
sed -i '' \
  -e "s/^  version \".*\"\$/  version \"${version}\"/" \
  -e "s/^  sha256 \".*\"\$/  sha256 \"${sha}\"/" "${cask}"
grep -q "version \"${version}\"" "${cask}" || fail "could not set the version in ${cask}"
grep -q "sha256 \"${sha}\"" "${cask}" || fail "could not set the checksum in ${cask}"

echo "Chute ${version}, sha256 ${sha}"
echo "The app requires macOS ${minimum}. Check that depends_on in the cask agrees."
