"""Creates the Google Play upload key and android/key.properties.

    python tool/create_upload_key.py --generate-password
    python tool/create_upload_key.py
    python tool/create_upload_key.py --keystore D:/keys/sakina-upload.jks

The key is saved as android/sakina-upload.jks unless --keystore says otherwise.
With --generate-password a random password is made for a new key; otherwise you
type one. Either way it is never printed: it reaches keytool through an
environment variable and is saved only in android/key.properties. Git ignores
both files.

An existing keystore is never overwritten: the password is checked against it
and only key.properties is written, which is how another computer is set up from
a backup.
"""

import argparse
import getpass
import os
import secrets
import shutil
import subprocess
import sys
from pathlib import Path

PROJECT = Path(__file__).resolve().parent.parent
ANDROID = PROJECT / "android"
KEY_PROPERTIES = ANDROID / "key.properties"
DEFAULT_KEYSTORE = ANDROID / "sakina-upload.jks"
# What android/.gitignore keeps out of Git.
IGNORED_SUFFIXES = (".jks", ".keystore")

ALIAS = "upload"
OWNER = "CN=Fynux, O=Fynux"
VALIDITY_DAYS = 10000
MIN_PASSWORD_LENGTH = 8
GENERATED_PASSWORD_BYTES = 24
PASSWORD_VARIABLE = "SAKINA_KEYSTORE_PASSWORD"


def find_keytool() -> str:
    name = "keytool.exe" if os.name == "nt" else "keytool"
    homes = [
        os.environ.get("JAVA_HOME"),
        r"C:\Program Files\Android\Android Studio\jbr",
        "/Applications/Android Studio.app/Contents/jbr/Contents/Home",
    ]
    for home in filter(None, homes):
        candidate = Path(home) / "bin" / name
        if candidate.is_file():
            return str(candidate)
    found = shutil.which("keytool")
    if found:
        return found
    sys.exit("keytool not found. Install Android Studio or set JAVA_HOME.")


def run_keytool(password: str, *arguments: str) -> str:
    result = subprocess.run(
        [find_keytool(), *arguments, "-storepass:env", PASSWORD_VARIABLE],
        env={**os.environ, PASSWORD_VARIABLE: password},
        capture_output=True,
        text=True,
        errors="replace",
    )
    if result.returncode != 0:
        sys.exit(f"keytool failed:\n{result.stdout}{result.stderr}".rstrip())
    return result.stdout


def password_problem(password: str) -> str | None:
    if len(password) < MIN_PASSWORD_LENGTH:
        return f"Use at least {MIN_PASSWORD_LENGTH} characters."
    if not (password.isascii() and password.isprintable()):
        return "Use English letters, digits and symbols only."
    if password != password.strip():
        return "Do not start or end with a space."
    return None


def choose_password() -> str:
    while True:
        password = getpass.getpass("New keystore password: ")
        problem = password_problem(password)
        if problem:
            print(problem)
        elif getpass.getpass("Type it again: ") != password:
            print("The two entries differ.")
        else:
            return password


def create_keystore(keystore: Path, password: str) -> None:
    keystore.parent.mkdir(parents=True, exist_ok=True)
    run_keytool(
        password,
        "-genkeypair",
        "-keystore", str(keystore),
        "-storetype", "PKCS12",
        "-alias", ALIAS,
        "-keyalg", "RSA",
        "-keysize", "2048",
        "-validity", str(VALIDITY_DAYS),
        "-dname", OWNER,
    )


def fingerprints(keystore: Path, password: str) -> list[str]:
    """Reads the certificate, which also proves the password and alias."""
    listing = run_keytool(
        password, "-list", "-v", "-keystore", str(keystore), "-alias", ALIAS
    )
    return [
        line.strip()
        for line in listing.splitlines()
        if line.strip().startswith(("SHA1:", "SHA256:"))
    ]


def is_safe_location(keystore: Path) -> bool:
    """Inside the project, only a file that Git ignores may hold the key."""
    if not keystore.is_relative_to(PROJECT):
        return True
    return keystore.is_relative_to(ANDROID) and keystore.suffix in IGNORED_SUFFIXES


def stored_path(keystore: Path) -> str:
    """Relative to android/ where possible, so the project folder can move."""
    if keystore.is_relative_to(ANDROID):
        return keystore.relative_to(ANDROID).as_posix()
    return keystore.as_posix()


def write_key_properties(keystore: Path, password: str) -> None:
    # A backslash starts an escape sequence in a .properties file.
    escaped = password.replace("\\", "\\\\")
    KEY_PROPERTIES.write_text(
        f"storeFile={stored_path(keystore)}\n"
        f"storePassword={escaped}\n"
        f"keyAlias={ALIAS}\n"
        f"keyPassword={escaped}\n",
        encoding="utf-8",
        newline="\n",
    )


def main() -> None:
    parser = argparse.ArgumentParser(description=__doc__.splitlines()[0])
    parser.add_argument("--keystore", type=Path, default=DEFAULT_KEYSTORE)
    parser.add_argument(
        "--generate-password",
        action="store_true",
        help="make a random password for a new key instead of asking for one",
    )
    options = parser.parse_args()
    keystore = options.keystore.expanduser().resolve()

    if KEY_PROPERTIES.exists():
        sys.exit(f"{KEY_PROPERTIES} already exists. Delete it to set it up again.")
    if not is_safe_location(keystore):
        sys.exit("Inside the project, save the key as a .jks file under android/.")

    if keystore.exists():
        if options.generate_password:
            sys.exit(f"{keystore} already has a password. Run without --generate-password.")
        print(f"Using the existing keystore {keystore}")
        password = getpass.getpass("Keystore password: ")
    else:
        print(f"Creating {keystore}")
        password = (
            secrets.token_urlsafe(GENERATED_PASSWORD_BYTES)
            if options.generate_password
            else choose_password()
        )
        create_keystore(keystore, password)

    certificate = fingerprints(keystore, password)
    write_key_properties(keystore, password)

    print(f"\nWrote {KEY_PROPERTIES}")
    print("Upload certificate:")
    for line in certificate:
        print(f"  {line}")
    print(
        f"\nBack up {keystore.name} and {KEY_PROPERTIES.name}, which holds the "
        "password, somewhere safe outside this computer."
    )


if __name__ == "__main__":
    try:
        main()
    except KeyboardInterrupt:
        sys.exit("\nCancelled.")
