#!/usr/bin/env bash
# CI: put the recorded voices into mobile/android/voice_pack/src/main/assets/voice/ from the release's assets, each
# index.json + clips/ (Opus mono, WebM or Ogg):
#   voice-pack-v8.zip   the chapter and BCT module dialogues (made by mobile/tool/make_voice.py --zip), clips <talkId>-<turn>-…
#   shadow-pack-v2.zip  the Latihan bicara lines (content/shadow/shadow.json `clip`), clips sh<level>-<nn>-<line>
#   mock-pack-v1.zip    the simulations' listening part (mobile/tool/make_mock_voice.py), clips x-<hash of the line>
#   speak-pack-v1.zip   HSKK and BCT speaking (mobile/tool/make_speak_voice.py), clips k-<hash of the sentence>
#   word-pack-v1.zip, say-pack-v1.zip   every word and syllable; grammar, readings, lessons (mobile/tool/make_say_voice.py)
#   fix-pack-v1.zip     lines recorded again after the packs were made (mobile/tool/make_fix_voice.py): unpacked last, over
#                       the clips of the same name
# All go into the one folder (clips side by side, index.json = all the lists), so the APK carries them in its assets
# and the Play bundle in its base (VoicePack.kt). Every zip must match its SHA-256 below,
# so a replaced asset never reaches an APK unnoticed. A new pack = a new asset name and a new hash here, same commit.
# Without VOICE_REQUIRED=1 (alpha and test builds) every problem ends in a warning and that pack is left out: those
# lines are then silent: the app has no other voice. With VOICE_REQUIRED=1 (official releases) a missing or wrong pack fails.
# Needs GH_TOKEN and GITHUB_REPOSITORY (set by Actions); VOICE_LOCAL=<dir> reads the zips from a folder instead.
set -u
PACKS=(
  "voice-pack-v8.zip e3599b5903e389e925c3c10ca88e2f106df8fd5bece1f59483b16b30c5eae79c Dialogue voices"
  "shadow-pack-v2.zip b994586c146d0eec29d068581db42188f181587047058b7668cf3ff90fe26159 Latihan bicara voices"
  "mock-pack-v1.zip 7defcc6468287db2f89958cd6d40c47189d32ecdd09276a5ecb2c64b63dbe1c4 Simulation voices"
  "speak-pack-v1.zip 1689d946b20a6e181cc857211d2075cd5748be0e7d0d353e22ed3eb5cc5e3674 HSKK and BCT speaking voices"
  "say-pack-v1.zip ede7bc600b1ddcc2e327b0ec5fe00474cc66886fe0c2e0618541d0c8b05743bd Sentences of grammar, readings and lessons"
  "word-pack-v1.zip 996c56423a61b3937a8821ee673451993f6e7db3bfaef37f33a504f131a1bb6a Words and syllables"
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
    url=$(gh api "repos/$GITHUB_REPOSITORY/releases?per_page=100" \
      --jq "[.[].assets[] | select(.name==\"$asset\") | .url][0] // empty" 2>/dev/null) || url=""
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

# the packs side by side: a clip name in two packs, or a clip its index does not list, is a broken pack
python3 - "$tmp" "$DEST" "$REQUIRED" <<'EOF' || { rm -rf "$DEST"; [ "$REQUIRED" = "1" ] && exit 1; exit 0; }
import json, os, shutil, sys
tmp, dest, required = sys.argv[1], sys.argv[2], sys.argv[3] == '1'
names = []
os.makedirs(os.path.join(dest, 'clips'))
for pack in sorted(os.listdir(tmp), key=lambda p: (p.startswith('fix-'), p)):
    src = os.path.join(tmp, pack)
    if not os.path.isdir(src):
        continue
    listed = json.load(open(os.path.join(src, 'index.json'), encoding='utf-8'))['clips']
    files = {f.rsplit('.', 1)[0]: f for f in os.listdir(os.path.join(src, 'clips')) if f.endswith(('.webm', '.ogg'))}
    if set(listed) != set(files):
        print(f'::{"error" if required else "warning"} title=Voices::{pack}: index.json and clips/ differ')
        sys.exit(1)
    if pack.startswith('fix-'):  # these take the place of what is there
        for n in listed:
            for ext in ('webm', 'ogg'):
                old = os.path.join(dest, 'clips', f'{n}.{ext}')
                if os.path.exists(old):
                    os.remove(old)
        names = [n for n in names if n not in set(listed)]
    for n in listed:
        shutil.move(os.path.join(src, 'clips', files[n]), os.path.join(dest, 'clips', files[n]))
    names += listed
if len(set(names)) != len(names):
    print(f'::{"error" if required else "warning"} title=Voices::the packs share a clip name')
    sys.exit(1)
with open(os.path.join(dest, 'index.json'), 'w', encoding='utf-8') as f:
    json.dump({'v': 1, 'clips': sorted(names)}, f, separators=(',', ':'))
EOF
echo "Voices in the app: $(ls "$DEST/clips" | wc -l) clips, $(du -sm --apparent-size "$DEST" | cut -f1) MB" >> "$SUMMARY"
exit 0
