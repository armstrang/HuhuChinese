#!/usr/bin/env bash
# CI: put the recorded voices into mobile/android/voice_pack/src/main/assets/voice/ from the releases' assets, each index.json +
# clips/ (Opus mono, WebM or Ogg):
#   huhu-voices-v1.zip   every recording in one file (Josh, 28 Dec 2026; six packs before): chapter and BCT dialogues <talkId>-<turn>-…, Latihan
#     bicara sh<level>-<nn>-<line>, simulations x-<hash>, HSKK, BCT and sentences k-<hash>, words w-<hash>, syllables s-<syllable>.
#     Made by mobile/tool/make_fix_voice.py.
#   huhu-voices-v3-changes.zip   what the content audit of 29 Dec 2026 recorded again or anew, laid over it; `gone` in its index = clips no
#     page plays any more.
# They go into one folder, so the APK carries them in its assets
# and the Play bundle in its install-time :voice_pack (VoicePack.kt). Each zip must match its SHA-256 below,
# so a replaced asset never reaches an APK unnoticed. A new pack = a new asset name and a new hash here, same commit.
# With VOICE_REQUIRED=1 (every workflow that builds an app: alphas, Play tests, releases) a missing or wrong pack fails the build: the app
# has no other voice, and with older voices some lines would say other words than the page shows. Without it (a try on your own machine)
# a problem is a warning and the pack is left out.
# Needs GH_TOKEN and GITHUB_REPOSITORY (set by Actions); VOICE_LOCAL=<dir> reads the zips from a folder instead.
set -u
PACKS=(
  "huhu-voices-v1.zip 547c2c5bb2e53e2725c5d8c5bfb4c0dfe681bade019993d17f998fef66686382 Voices"
  "huhu-voices-v3-changes.zip fcfd7fe85b80d29b9017859bb434cab7b455551feeb165ac89e5d16cebf85c9c Changed voices"
)
DEST=mobile/android/voice_pack/src/main/assets/voice
SUMMARY=${GITHUB_STEP_SUMMARY:-/dev/stdout}
REQUIRED=${VOICE_REQUIRED:-0}
LOCAL=${VOICE_LOCAL:-}

rm -rf "$DEST"
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT

# one pack into $tmp/<asset>/ (index.json + clips/); on a problem: fail (required) or warn and leave it out
fetch_one() {
  local asset=$1 sha=$2 title=$3 url got
  local zip="$tmp/$asset.zip" out="$tmp/$asset"
  skip() {
    rm -rf "$out"
    echo "$title: $1" >> "$SUMMARY"
    if [ "$REQUIRED" = "1" ]; then
      echo "::error title=$title::$1"
      rm -rf "$DEST"
      exit 1
    fi
    echo "::warning title=$title::$1; building without it"
    return 1
  }
  if [ -n "$LOCAL" ]; then
    cp "$LOCAL/$asset" "$zip" 2>/dev/null || { skip "no $asset in $LOCAL"; return 1; }
  else
    url=$(gh api --paginate "repos/$GITHUB_REPOSITORY/releases?per_page=100" \
      --jq ".[] | .assets[] | select(.name==\"$asset\") | .url" 2>/dev/null | head -n 1) || url=""
    [ -n "$url" ] || { skip "no $asset release asset"; return 1; }
    gh api -H "Accept: application/octet-stream" "$url" > "$zip" 2>/dev/null \
      || { skip "$asset could not be downloaded"; return 1; }
  fi
  got=$(sha256sum "$zip" | cut -d' ' -f1)
  [ "$got" = "$sha" ] || { skip "$asset has SHA-256 $got, expected $sha"; return 1; }
  mkdir -p "$out" && unzip -q "$zip" -d "$out" && [ -f "$out/index.json" ] && [ -d "$out/clips" ] \
    || { skip "$asset has no index.json + clips/"; return 1; }
  echo "$title: $(ls "$out/clips" | wc -l) clips, $(du -sm --apparent-size "$out" | cut -f1) MB (SHA-256 checked)" >> "$SUMMARY"
}

got_any=0
for p in "${PACKS[@]}"; do
  read -r asset sha title <<< "$p"
  fetch_one "$asset" "$sha" "$title" && got_any=1
done
[ "$got_any" = "1" ] || exit 0

# the packs in the order of PACKS: a later one takes the place of a clip of the same name and drops the clips its index calls "gone"; a clip its
# index does not list is a broken pack
python3 - "$tmp" "$DEST" "$REQUIRED" "${PACKS[@]%% *}" <<'EOF' || { rm -rf "$DEST"; [ "$REQUIRED" = "1" ] && exit 1; exit 0; }
import json, os, shutil, sys
tmp, dest, required = sys.argv[1], sys.argv[2], sys.argv[3] == '1'
at = {}
os.makedirs(os.path.join(dest, 'clips'))
for pack in sys.argv[4:]:
    src = os.path.join(tmp, pack)
    if not os.path.isdir(src):
        continue
    index = json.load(open(os.path.join(src, 'index.json'), encoding='utf-8'))
    listed = index['clips']
    files = {f.rsplit('.', 1)[0]: f for f in os.listdir(os.path.join(src, 'clips')) if f.endswith(('.webm', '.ogg'))}
    if set(listed) != set(files):
        print(f'::{"error" if required else "warning"} title=Voices::{pack}: index.json and clips/ differ')
        sys.exit(1)
    for n in listed + index.get('gone', []):
        if n in at:
            os.remove(os.path.join(dest, 'clips', at.pop(n)))
    for n in listed:
        shutil.move(os.path.join(src, 'clips', files[n]), os.path.join(dest, 'clips', files[n]))
        at[n] = files[n]
with open(os.path.join(dest, 'index.json'), 'w', encoding='utf-8') as f:
    json.dump({'v': 1, 'clips': sorted(at)}, f, separators=(',', ':'))
EOF
echo "Voices in the app: $(ls "$DEST/clips" | wc -l) clips, $(du -sm --apparent-size "$DEST" | cut -f1) MB" >> "$SUMMARY"
exit 0
