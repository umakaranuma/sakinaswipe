#!/usr/bin/env python3
"""Build the recitation MP3s described in `recitations.json`.

    python tool/fetch_recitations.py FOLDER

Originals are downloaded once into FOLDER/originals. Each card's recording is
written to FOLDER/<card id>.mp3, ready for `r2_audio.py upload FOLDER`.
Clips with a start and end are cut out of a longer recording (needs ffmpeg).
"""

import argparse
import json
import shutil
import subprocess
import sys
import urllib.request
from pathlib import Path

MANIFEST = Path(__file__).resolve().parent / "recitations.json"
FADE_SECONDS = 0.08


def fail(message):
    sys.exit(f"error: {message}")


def download(url, target):
    """Fetches `url` into `target`, leaving nothing behind if it fails."""
    request = urllib.request.Request(url, headers={"User-Agent": "audio-fetch/1.0"})
    partial = target.with_suffix(".part")
    try:
        with urllib.request.urlopen(request, timeout=60) as response:
            partial.write_bytes(response.read())
    except OSError as error:
        partial.unlink(missing_ok=True)
        fail(f"could not download {url}: {error}")
    partial.replace(target)


def cut(source, target, start, end):
    length = end - start
    fades = (
        f"afade=t=in:d={FADE_SECONDS},"
        f"afade=t=out:st={length - FADE_SECONDS:.3f}:d={FADE_SECONDS}"
    )
    command = [
        "ffmpeg", "-v", "error", "-y",
        "-ss", str(start), "-t", f"{length:.3f}", "-i", str(source),
        "-af", fades,
        "-codec:a", "libmp3lame", "-b:a", "80k", "-ac", "1",
        # No timestamps or encoder tags, so rebuilding yields identical files.
        "-map_metadata", "-1", "-fflags", "+bitexact", "-flags:a", "+bitexact",
        str(target),
    ]
    subprocess.run(command, check=True)


def main():
    parser = argparse.ArgumentParser(description=__doc__.splitlines()[0])
    parser.add_argument("folder", type=Path)
    folder = parser.parse_args().folder

    manifest = json.loads(MANIFEST.read_text(encoding="utf-8"))
    clips = manifest["clips"]
    if any("start" in clip for clip in clips.values()) and not shutil.which("ffmpeg"):
        fail("ffmpeg is required to cut clips. Install it and try again.")

    originals = folder / "originals"
    originals.mkdir(parents=True, exist_ok=True)

    for card_id, clip in clips.items():
        source = originals / f"{clip['file']}.mp3"
        if not source.exists():
            download(f"{manifest['source']}/{source.name}", source)

        target = folder / f"{card_id}.mp3"
        if "start" in clip:
            cut(source, target, clip["start"], clip["end"])
        else:
            shutil.copyfile(source, target)
        print(f"{card_id}.mp3  {target.stat().st_size // 1024} KB")

    print(f"\n{len(clips)} recordings in {folder}")
    print(f"{manifest['credit']} ({manifest['licence']})")


if __name__ == "__main__":
    main()
