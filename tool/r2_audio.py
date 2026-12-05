#!/usr/bin/env python3
"""Manage recitation audio in the Cloudflare R2 bucket.

This is a developer tool. It reads the R2 credentials from `.env`; the app itself
never sees them and downloads audio over the bucket's public URL.

    python tool/r2_audio.py check                 can these credentials reach the bucket?
    python tool/r2_audio.py status                which cards have audio?
    python tool/r2_audio.py upload FOLDER         upload FOLDER/<card id>.mp3
    python tool/r2_audio.py verify PUBLIC_URL     can the app download them? (no credentials)
"""

import argparse
import hashlib
import json
import sys
import urllib.error
import urllib.request
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
ENV_FILE = ROOT / ".env"
CARDS_FILE = ROOT / "assets" / "data" / "cards.json"

PREFIX = "audio/"
# A replaced recording reaches installed apps after this long.
CACHE_CONTROL = "public, max-age=604800"
LARGE_FILE_BYTES = 5 * 1024 * 1024


def fail(message):
    sys.exit(f"error: {message}")


def load_env():
    if not ENV_FILE.exists():
        fail("no .env file. Copy .env.example to .env and fill it in.")

    values = {}
    for line in ENV_FILE.read_text(encoding="utf-8").splitlines():
        line = line.strip()
        if line and not line.startswith("#") and "=" in line:
            key, value = line.split("=", 1)
            values[key.strip()] = value.strip()

    required = ("R2_ENDPOINT", "R2_ACCESS_KEY_ID", "R2_SECRET_ACCESS_KEY", "R2_BUCKET_NAME")
    missing = [key for key in required if not values.get(key)]
    if missing:
        fail(f".env is missing: {', '.join(missing)}")
    return values


def connect():
    """Returns an S3 client for R2 and the bucket name."""
    try:
        import boto3
        from botocore.config import Config
    except ImportError:
        fail("boto3 is not installed. Run: pip install -r tool/requirements.txt")

    env = load_env()
    client = boto3.client(
        "s3",
        endpoint_url=env["R2_ENDPOINT"],
        aws_access_key_id=env["R2_ACCESS_KEY_ID"],
        aws_secret_access_key=env["R2_SECRET_ACCESS_KEY"],
        region_name="auto",
        config=Config(signature_version="s3v4"),
    )
    return client, env["R2_BUCKET_NAME"]


def bucket_cards():
    """Cards whose recording, if any, is hosted in this bucket."""
    cards = json.loads(CARDS_FILE.read_text(encoding="utf-8"))
    return [card for card in cards if not card.get("audio_url")]


def published_ids():
    """Ids the app offers to play: their files must be in the bucket."""
    return [card["id"] for card in bucket_cards() if card.get("has_audio")]


def object_key(card_id):
    return f"{PREFIX}{card_id}.mp3"


def remote_objects(client, bucket):
    """Maps each key under the audio prefix to its ETag."""
    objects = {}
    for page in client.get_paginator("list_objects_v2").paginate(Bucket=bucket, Prefix=PREFIX):
        for item in page.get("Contents", []):
            objects[item["Key"]] = item["ETag"].strip('"')
    return objects


def is_mp3(data):
    if data.startswith(b"ID3"):
        return True
    # An MPEG audio frame header: 11 sync bits, then layer III.
    return len(data) > 1 and data[0] == 0xFF and data[1] & 0xE0 == 0xE0 and data[1] & 0x06 == 0x02


def check(_args):
    client, bucket = connect()
    count = len(remote_objects(client, bucket))
    print(f"OK: bucket '{bucket}' is reachable, {count} object(s) under {PREFIX}")


def status(_args):
    client, bucket = connect()
    remote = remote_objects(client, bucket)
    cards = {object_key(card["id"]): card for card in bucket_cards()}
    published = published_ids()

    missing = [card_id for card_id in published if object_key(card_id) not in remote]
    hidden = sorted(
        card["id"] for key, card in cards.items() if key in remote and not card.get("has_audio")
    )
    silent = [
        card["id"] for key, card in cards.items() if key not in remote and not card.get("has_audio")
    ]
    unknown = sorted(set(remote) - set(cards))

    print(f"{len(published) - len(missing)} of {len(published)} published recordings are in the bucket.")
    sections = (
        ("Marked has_audio but not uploaded (the app's Listen button will fail)", missing),
        ("Uploaded but not marked has_audio in cards.json (the app hides them)", hidden),
        ("Cards without a recording (name new files <id>.mp3)", silent),
        ("In the bucket but matching no card", unknown),
    )
    for heading, entries in sections:
        if entries:
            print(f"\n{heading}:")
            print("\n".join(f"  {entry}" for entry in entries))


def plan_upload(folder, known_ids, remote, replace):
    """Decides what to do with each MP3 in `folder`.

    Returns (uploads, skipped): `uploads` holds (path, key) pairs and `skipped`
    holds (file name, reason) pairs.
    """
    uploads, skipped = [], []
    for path in sorted(folder.glob("*.mp3")):
        key = object_key(path.stem)
        if path.stem not in known_ids:
            skipped.append((path.name, "no card has this id"))
            continue

        data = path.read_bytes()
        if not is_mp3(data):
            skipped.append((path.name, "not an MP3 file"))
        elif remote.get(key) == hashlib.md5(data).hexdigest():
            skipped.append((path.name, "already uploaded"))
        elif key in remote and not replace:
            skipped.append((path.name, "differs from the bucket; pass --replace to overwrite"))
        else:
            uploads.append((path, key))
    return uploads, skipped


def upload(args):
    folder = Path(args.folder)
    if not folder.is_dir():
        fail(f"not a folder: {folder}")

    client, bucket = connect()
    known_ids = {card["id"] for card in bucket_cards()}
    uploads, skipped = plan_upload(
        folder, known_ids, remote_objects(client, bucket), args.replace
    )

    for name, reason in skipped:
        print(f"skip    {name}: {reason}")
    for path, key in uploads:
        size = path.stat().st_size
        note = "  (large: consider 64-128 kbps)" if size > LARGE_FILE_BYTES else ""
        verb = "would upload" if args.dry_run else "upload"
        print(f"{verb}  {path.name} -> {key}  {size // 1024} KB{note}")
        if not args.dry_run:
            client.upload_file(
                str(path),
                bucket,
                key,
                ExtraArgs={"ContentType": "audio/mpeg", "CacheControl": CACHE_CONTROL},
            )

    print(f"\n{len(uploads)} to upload, {len(skipped)} skipped.")


def verify(args):
    base = args.public_url.rstrip("/")
    if ".r2.cloudflarestorage.com" in base:
        fail("that is the private S3 endpoint. Use the bucket's public URL.")

    found, missing, refused = [], [], []
    for card_id in published_ids():
        request = urllib.request.Request(
            f"{base}/{object_key(card_id)}",
            method="HEAD",
            headers={"User-Agent": "audio-check/1.0"},
        )
        try:
            with urllib.request.urlopen(request, timeout=20):
                found.append(card_id)
        except urllib.error.HTTPError as error:
            (missing if error.code == 404 else refused).append(f"{card_id} (HTTP {error.code})")
        except urllib.error.URLError as error:
            fail(f"cannot reach {base}: {error.reason}")

    print(f"{len(found)} downloadable, {len(missing)} missing, {len(refused)} refused.")
    if missing:
        print("\n".join(f"  {line}" for line in missing))
    if refused:
        print("Refused requests usually mean public access is off:")
        print("\n".join(f"  {line}" for line in refused[:5]))
    if missing or refused:
        sys.exit(1)


def main():
    parser = argparse.ArgumentParser(description=__doc__.splitlines()[0])
    commands = parser.add_subparsers(required=True, metavar="command")

    commands.add_parser("check", help="test the credentials").set_defaults(run=check)
    commands.add_parser("status", help="list cards with and without audio").set_defaults(run=status)

    upload_parser = commands.add_parser("upload", help="upload <card id>.mp3 files")
    upload_parser.add_argument("folder")
    upload_parser.add_argument("--dry-run", action="store_true", help="change nothing")
    upload_parser.add_argument("--replace", action="store_true", help="overwrite changed files")
    upload_parser.set_defaults(run=upload)

    verify_parser = commands.add_parser("verify", help="test the public URL")
    verify_parser.add_argument("public_url")
    verify_parser.set_defaults(run=verify)

    args = parser.parse_args()
    try:
        args.run(args)
    except Exception as error:  # botocore errors carry a code worth explaining.
        code = getattr(error, "response", {}).get("Error", {}).get("Code")
        if code in ("AccessDenied", "403"):
            fail(
                "R2 answered Access Denied. In Cloudflare > R2 > Manage API tokens, check that "
                "the token has 'Object Read & Write' on this exact bucket, has no IP filter "
                "excluding this machine and has not expired. Then update .env."
            )
        raise


if __name__ == "__main__":
    main()
