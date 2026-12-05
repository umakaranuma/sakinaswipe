"""Builds the bundled Quran and dua library from the published source files.

    python -I tool/build_library.py path/to/sources

Download these into the sources folder first:

  quran-uthmani.txt  https://tanzil.net/pub/download/index.php?quranType=uthmani&outType=txt-2&agree=true&marks=true&sajdah=true&tatweel=true
  quran-data.xml     https://tanzil.net/res/text/metadata/quran-data.xml
  16955.txt          https://www.gutenberg.org/ebooks/16955.txt.utf-8
  catalogue.json     https://opendua.org/v0.0.4/catalogue.json

No religious text is rewritten. The Arabic Quran is copied byte for byte, as
its licence requires; the other files are only cut up and restructured. The
script stops if anything does not add up.

Licences and the credits the app must show are listed in assets/quran/README.md
and assets/duas/README.md.
"""

import json
import re
import shutil
import sys
import xml.etree.ElementTree as ElementTree
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
QURAN = ROOT / "assets" / "quran"
DUAS = ROOT / "assets" / "duas"

SURAHS = 114
AYAHS = 6236

TRANSLATION_HEADER = """\
# The Meaning of the Glorious Koran
# English translation by Mohammed Marmaduke Pickthall, first published 1930.
# Public domain.
# One verse per line: surah|verse|text
"""

# Verse markers that are mistyped in the translation source, with the verse each
# one stands for. The text under them is complete and is used unchanged.
MISTYPED_MARKERS = {
    "0.033": (17, 33),
    "039.04": (39, 46),
    "04.032": (45, 32),
    "05.026": (56, 26),
}

ATTRIBUTION = (
    "OpenDua dataset v0.0.4 (https://opendua.org), by Ihsan Labs at the Human "
    "Development Fund. Based on Hisn al-Muslim by Sa'id ibn Ali ibn Wahf "
    "al-Qahtani. OpenDua editorial text, dataset structure and the recitation "
    "by Muhammad Jumah are licensed CC BY 4.0. OpenDua makes no ownership claim "
    "over the underlying religious texts."
)
DATA_LICENCE = "https://opendua.org/licence/data"


def check(condition, message):
    if not condition:
        sys.exit(f"error: {message}")


def read(path):
    check(path.is_file(), f"{path} is missing")
    return path.read_text(encoding="utf-8-sig")


def write_json(path, value):
    path.write_text(
        json.dumps(value, ensure_ascii=False, separators=(",", ":")) + "\n",
        encoding="utf-8",
        newline="\n",
    )


def read_metadata(sources):
    root = ElementTree.fromstring(read(sources / "quran-data.xml").encode())
    surahs = [
        {
            "number": int(sura.get("index")),
            "arabicName": sura.get("name"),
            "name": sura.get("tname"),
            "meaning": sura.get("ename"),
            "verses": int(sura.get("ayas")),
            "revelation": sura.get("type"),
        }
        for sura in root.find("suras").findall("sura")
    ]
    juzs = [
        {"number": int(juz.get("index")), "surah": int(juz.get("sura")), "verse": int(juz.get("aya"))}
        for juz in root.find("juzs").findall("juz")
    ]
    check([s["number"] for s in surahs] == list(range(1, SURAHS + 1)), "expected 114 surahs")
    check(sum(s["verses"] for s in surahs) == AYAHS, "surah lengths do not add up")
    check([j["number"] for j in juzs] == list(range(1, 31)), "expected 30 juz")
    return {
        "source": "Tanzil Quran metadata 1.0, (C) 2008-2009 Tanzil.info, CC BY. https://tanzil.net",
        "surahs": surahs,
        "juzs": juzs,
    }


def expected_verses(metadata):
    return [(s["number"], v) for s in metadata["surahs"] for v in range(1, s["verses"] + 1)]


def check_arabic(sources, verses):
    lines = read(sources / "quran-uthmani.txt").splitlines()
    found = [tuple(map(int, m.groups())) for m in (re.match(r"(\d+)\|(\d+)\|\S", line) for line in lines) if m]
    check(found == verses, "the Arabic text does not hold exactly the expected verses")
    check(any("Tanzil Project" in line for line in lines), "the Tanzil copyright block is missing")


def read_translation(sources, verses):
    body = read(sources / "16955.txt").replace("\r\n", "\n").split("*** END OF THE PROJECT GUTENBERG")[0]
    parts = re.split(r"^(\d{1,3}\.\d{1,3})[ \t]*$", body, flags=re.MULTILINE)
    found = {}
    for marker, block in zip(parts[1::2], parts[2::2]):
        surah, verse = MISTYPED_MARKERS.get(marker) or map(int, marker.split("."))
        match = re.search(r"^P:(.*?)(?=^[YPS]:|^-{10,}|\Z)", block, flags=re.MULTILINE | re.DOTALL)
        check(match, f"no Pickthall text under marker {marker}")
        check((surah, verse) not in found, f"verse {surah}:{verse} appears twice")
        text = " ".join(match.group(1).split())
        check(text and "gutenberg" not in text.lower(), f"verse {surah}:{verse} is not clean")
        found[surah, verse] = text
    missing = [v for v in verses if v not in found]
    check(not missing and len(found) == len(verses), f"translation verses do not match, missing {missing[:10]}")
    return found


def build_quran(sources):
    metadata = read_metadata(sources)
    verses = expected_verses(metadata)
    check_arabic(sources, verses)
    translation = read_translation(sources, verses)

    QURAN.mkdir(parents=True, exist_ok=True)
    shutil.copyfile(sources / "quran-uthmani.txt", QURAN / "quran-uthmani.txt")
    write_json(QURAN / "metadata.json", metadata)
    (QURAN / "en-pickthall.txt").write_text(
        TRANSLATION_HEADER + "".join(f"{s}|{v}|{translation[s, v]}\n" for s, v in verses),
        encoding="utf-8",
        newline="\n",
    )
    print(f"Quran: {SURAHS} surahs, {len(verses)} verses with translation")


def sentence(slug):
    return slug.replace("-and-", " & ").replace("-", " ").capitalize()


def optional(**values):
    return {key: value for key, value in values.items() if value}


def blocks(steps):
    for step in steps:
        kind = step["type"]
        if kind == "recitation":
            speaker = step.get("speaker")
            for item in step["items"]:
                dua = item["dua"]
                yield {
                    "type": "recitation",
                    "id": dua["id"],
                    "arabic": dua["arabic"],
                    "transliteration": dua["transliteration"],
                    "translation": dua["translation"],
                    **optional(
                        times=item.get("times"),
                        speaker=speaker and speaker.replace("-", " ").capitalize(),
                        blanks=dua.get("placeholders"),
                    ),
                }
        elif kind == "repeat":
            yield {"type": "repeat", "times": step["times"], "blocks": list(blocks(step["steps"]))}
        elif kind in ("narration", "instruction"):
            yield {"type": kind, "text": step["text"], **optional(arabic=step.get("arabic"))}
        else:
            sys.exit(f"error: unknown step type {kind!r}")


def sections(entry):
    """An entry is either one run of steps, or several named variations of it."""
    if "steps" in entry:
        return [{"blocks": list(blocks(entry["steps"]))}]
    return [
        {**optional(label=v.get("label"), condition=v.get("condition")), "blocks": list(blocks(v["steps"]))}
        for v in entry["variations"]
    ]


def build_duas(sources):
    catalogue = json.loads(read(sources / "catalogue.json"))
    check(catalogue["dataVersion"] == "0.0.4", "the credit text above is for dataset v0.0.4")

    chapters = []
    for chapter in catalogue["chapters"]:
        entries = [e for e in catalogue["entries"] if e["chapterId"] == chapter["id"]]
        check(len(entries) == chapter["entryCount"], f"{chapter['id']} has the wrong number of entries")
        chapters.append(
            {
                "number": chapter["number"],
                "title": chapter["title"],
                "topics": sorted({tag for e in entries for tag in e["tags"]}),
                "entries": [
                    {
                        "id": e["id"],
                        "reference": e["sourceReference"],
                        "title": e["title"],
                        "sections": sections(e),
                    }
                    for e in entries
                ],
            }
        )
    total = sum(len(c["entries"]) for c in chapters)
    check(total == catalogue["counts"]["entries"], "some entries belong to no chapter")

    topics = sorted({topic for c in chapters for topic in c["topics"]})
    DUAS.mkdir(parents=True, exist_ok=True)
    write_json(
        DUAS / "hisn_al_muslim.json",
        {
            "attribution": ATTRIBUTION,
            "licence": DATA_LICENCE,
            "changes": "Restructured for this app. Religious text, translation and transliteration are unchanged.",
            "topics": [{"id": topic, "label": sentence(topic)} for topic in topics],
            "chapters": chapters,
        },
    )
    print(f"Duas: {len(chapters)} chapters, {total} entries")


def main():
    if len(sys.argv) != 2:
        sys.exit(__doc__)
    sources = Path(sys.argv[1])
    build_quran(sources)
    build_duas(sources)


if __name__ == "__main__":
    main()
