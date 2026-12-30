#!/usr/bin/env python3
"""Fetch the sherpa-onnx Android AAR and the offline Mandarin ASR model at build time.

Usage:
    python3 mobile/tool/fetch_sherpa.py [--force]

Outputs (gitignored):
- mobile/android/app/libs/sherpa-onnx.aar
- mobile/android/asr_pack/src/main/assets/sherpa/asr/ (model.int8.onnx, tokens.txt: plain files)

The model folder is used two ways (mobile/android/app/build.gradle.kts):
- Play bundle (XC_PLAY=1): it is the on-demand asset pack `asr_pack`. Play downloads it the first time a
  speaking screen opens, and the app reads the files straight from where Play put them.
- The APK shared outside Play: the same folder is added to the app's own assets, so the APK stays one file
  that works offline. The app reads the model from the APK itself, with no copy on disk.
"""

import argparse
import hashlib
import os
import shutil
import sys
import tarfile
import tempfile
import time
import urllib.request
from pathlib import Path

SHERPA_VERSION = "2.0.3"
AAR_URL = f"https://github.com/k2-fsa/sherpa-onnx/releases/download/v{SHERPA_VERSION}/sherpa-onnx-{SHERPA_VERSION}.aar"
ASR_URL = (
    "https://github.com/k2-fsa/sherpa-onnx/releases/download/asr-models/"
    "sherpa-onnx-streaming-zipformer-small-ctc-zh-int8-2025-04-01.tar.bz2"
)

# SHA-256 of the pinned downloads and of the model files taken out of the archive (v2.0.8, audit finding 7). They
# were computed on 12 Dec 2026 (the model's on 30 Dec 2026, when it became the 26 MB one) from the files the URLs above served then. A download, or a file restored from the
# CI cache, that does not match stops the build: a release replaced at its source would otherwise go into the APK
# unnoticed. When SHERPA_VERSION or ASR_URL changes on purpose, put the new hashes here.
AAR_SHA256 = "4c766e2e74c9d33d595338c21fe3b305c73ba45d47e96a235675c33142a2ec50"
ASR_ARCHIVE_SHA256 = "b3b309f7ce4a737195fcc6963ea19b0653a7d3401580af5ae0d3e284cbb71f0b"
ASR_FILE_SHA256 = {
    "model.int8.onnx": "68c9c943840f7d9cf3e8a4970ba50f404feb5277f611fa82b7e72267786fa84a",
    "tokens.txt": "6fed8c6c248516f38e7faa19404b57413e8ce259f1cbc1fa4aebc86eac32fdfd",
}

MOBILE = Path(__file__).resolve().parent.parent
LIBS_DIR = MOBILE / "android" / "app" / "libs"
AAR_PATH = LIBS_DIR / "sherpa-onnx.aar"
# where builds before v2.0.6 put the model (a .tar.xz the app unpacked on the phone): cleaned up below
OLD_ASSETS_SHERPA = MOBILE / "android" / "app" / "src" / "main" / "assets" / "sherpa"
ASR_DIR = MOBILE / "android" / "asr_pack" / "src" / "main" / "assets" / "sherpa" / "asr"
NAMES = {"model": "model.int8.onnx", "tokens": "tokens.txt"}


def download(url: str, dest: Path, retries: int = 3) -> None:
    dest.parent.mkdir(parents=True, exist_ok=True)
    tmp = dest.with_suffix(dest.suffix + ".part")
    for attempt in range(1, retries + 1):
        try:
            print(f"Downloading ({attempt}/{retries}): {url}")
            req = urllib.request.Request(url, headers={"User-Agent": "XueCi-Build/1.0"})
            with urllib.request.urlopen(req, timeout=180) as resp, open(tmp, "wb") as out:
                shutil.copyfileobj(resp, out, length=1024 * 256)
            os.replace(tmp, dest)
            size_mb = dest.stat().st_size / (1024 * 1024)
            print(f"  -> {dest.name} ({size_mb:.1f} MB)")
            return
        except Exception as exc:
            if tmp.exists():
                tmp.unlink(missing_ok=True)
            if attempt == retries:
                raise RuntimeError(f"Failed to download {url}: {exc}") from exc
            time.sleep(3 * attempt)


def sha256(path: Path) -> str:
    h = hashlib.sha256()
    with open(path, "rb") as f:
        for block in iter(lambda: f.read(1024 * 1024), b""):
            h.update(block)
    return h.hexdigest()


def check_hash(path: Path, expected: str) -> None:
    got = sha256(path)
    if got != expected:
        raise RuntimeError(
            f"SHA-256 mismatch for {path.name}: expected {expected}, got {got}. "
            "The file is not the one that was pinned; the build stops here."
        )


def check_all() -> None:
    """The AAR and the two model files must be exactly the pinned ones (also when they came from a cache)."""
    check_hash(AAR_PATH, AAR_SHA256)
    files = model_files()
    for p in files.values():
        check_hash(p, ASR_FILE_SHA256[p.name])


def stage_asr(archive: Path, out_dir: Path) -> None:
    out_dir.mkdir(parents=True, exist_ok=True)
    with tarfile.open(archive, "r:bz2") as tf:
        members = {Path(m.name).name: m for m in tf.getmembers() if m.isfile()}
        missing = [n for n in NAMES.values() if n not in members]
        if missing:
            raise RuntimeError(f"Missing required ASR files in archive: {missing}")
        for name in NAMES.values():
            with tf.extractfile(members[name]) as src, open(out_dir / name, "wb") as dst:
                shutil.copyfileobj(src, dst)


def cleanup_legacy_assets() -> None:
    """Remove what older builds put in the app's own assets (the .tar.xz pack, retired TTS packs)."""
    if OLD_ASSETS_SHERPA.is_dir():
        shutil.rmtree(OLD_ASSETS_SHERPA)


def model_files() -> dict[str, Path]:
    """The model files that are in ASR_DIR, by role."""
    return {r: ASR_DIR / n for r, n in NAMES.items() if (ASR_DIR / n).is_file() and (ASR_DIR / n).stat().st_size > 0}


def is_ready() -> bool:
    files = model_files()
    return (
        AAR_PATH.is_file()
        and AAR_PATH.stat().st_size > 100_000
        and all(k in files for k in NAMES)
        and files["model"].stat().st_size > 1_000_000
        and not OLD_ASSETS_SHERPA.exists()
    )


def describe() -> str:
    files = model_files()
    total = sum(p.stat().st_size for p in files.values()) / (1024 * 1024)
    return ", ".join(f"{p.name} {p.stat().st_size / (1024 * 1024):.1f}M" for p in files.values()) + f" = {total:.1f} MB"


def main() -> int:
    parser = argparse.ArgumentParser(description="Fetch the sherpa-onnx Android AAR and the Mandarin ASR model.")
    parser.add_argument("--force", action="store_true", help="Download again even if the files are already there.")
    args = parser.parse_args()

    cleanup_legacy_assets()

    if not args.force and is_ready():
        check_all()
        print("sherpa-onnx AAR + Mandarin ASR model already present (SHA-256 checked):")
        print(f"  AAR: {AAR_PATH.stat().st_size / (1024 * 1024):.1f} MB")
        print(f"  ASR: {describe()}")
        return 0

    with tempfile.TemporaryDirectory(prefix="xueci-sherpa-") as tmp_str:
        tmp = Path(tmp_str)
        if args.force or not AAR_PATH.is_file():
            download(AAR_URL, AAR_PATH)
            try:
                check_hash(AAR_PATH, AAR_SHA256)
            except RuntimeError:
                AAR_PATH.unlink(missing_ok=True)
                raise

        if args.force or not all(k in model_files() for k in NAMES):
            asr_arc = tmp / "asr.tar.bz2"
            download(ASR_URL, asr_arc)
            check_hash(asr_arc, ASR_ARCHIVE_SHA256)
            stage = tmp / "asr_stage"
            stage_asr(asr_arc, stage)
            if ASR_DIR.exists():
                shutil.rmtree(ASR_DIR)
            ASR_DIR.parent.mkdir(parents=True, exist_ok=True)
            shutil.move(str(stage), str(ASR_DIR))

    if not is_ready():
        raise RuntimeError("Verification failed after fetching the sherpa-onnx AAR and ASR model.")
    check_all()

    print("Ready (SHA-256 checked):")
    print(f"  AAR: {AAR_PATH.stat().st_size / (1024 * 1024):.1f} MB")
    print(f"  ASR: {describe()}")
    return 0


if __name__ == "__main__":
    sys.exit(main())
