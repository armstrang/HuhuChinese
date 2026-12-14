#!/usr/bin/env bash
# CI: put the chapter dialogue voices (v2.1) into mobile/android/voice_pack/src/main/assets/voice/ from the release
# asset voice-pack-v5.zip (index.json + clips/*.webm, made by mobile/tool/make_voice.py --zip).
# The zip must match SHA256 below, so a replaced asset never reaches an APK unnoticed. A new pack = a new asset name
# and a new hash here, in the same commit.
# Without VOICE_REQUIRED=1 (alpha and test builds) every problem ends in a warning and an empty folder: the app then
# speaks the dialogues with the phone's TTS. With VOICE_REQUIRED=1 (official releases) a missing or wrong pack fails.
# Needs GH_TOKEN and GITHUB_REPOSITORY (set by Actions).
set -u
ASSET=voice-pack-v5.zip
SHA256=2be625951058ed3a4131fea37396ebf827f8c45d10285e006193df63b0f8fe1f
DEST=mobile/android/voice_pack/src/main/assets/voice
SUMMARY=${GITHUB_STEP_SUMMARY:-/dev/stdout}
REQUIRED=${VOICE_REQUIRED:-0}

give_up() {
  rm -rf "$DEST"
  if [ "$REQUIRED" = "1" ]; then
    echo "::error title=Dialogue voices::$1"
    exit 1
  fi
  echo "::warning title=Dialogue voices::$1; building without it"
  exit 0
}

rm -rf "$DEST"
url=$(gh api "repos/$GITHUB_REPOSITORY/releases?per_page=100" \
  --jq "[.[].assets[] | select(.name==\"$ASSET\") | .url][0] // empty" 2>/dev/null) || url=""
if [ -z "$url" ]; then
  echo "Dialogue voices: no $ASSET release asset" >> "$SUMMARY"
  give_up "no $ASSET release asset"
fi
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
gh api -H "Accept: application/octet-stream" "$url" > "$tmp/$ASSET" 2>/dev/null || give_up "$ASSET could not be downloaded"
got=$(sha256sum "$tmp/$ASSET" | cut -d' ' -f1)
[ "$got" = "$SHA256" ] || give_up "$ASSET has SHA-256 $got, expected $SHA256"
mkdir -p "$DEST" && unzip -q "$tmp/$ASSET" -d "$DEST" && [ -f "$DEST/index.json" ] && [ -d "$DEST/clips" ] \
  || give_up "$ASSET has no index.json + clips/"
echo "Dialogue voices: $(ls "$DEST/clips" | wc -l) clips, $(du -sm "$DEST" | cut -f1) MB (SHA-256 checked)" >> "$SUMMARY"
exit 0
