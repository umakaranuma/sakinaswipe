"""Builds the feed cards that come from the bundled Quran and dua book.

    python tool/build_cards.py

Writes assets/data/library_cards.json. No religious text is typed or edited
here: Arabic, translation and transliteration are copied from assets/quran and
assets/duas. What this file chooses is which texts become cards, their short
English titles and the topics they are listed under. `flutter test` checks
every card against its source.

Add a verse only after reading it: it must be a supplication of the believers or
the prophets, not words the Quran reports in order to reject them.
"""

import difflib
import json
import re
import sys
from pathlib import Path

ASSETS = Path(__file__).resolve().parent.parent / "assets"
CURATED = ASSETS / "data" / "cards.json"
OUTPUT = ASSETS / "data" / "library_cards.json"

QURAN_CREDIT = "Tanzil.net · tr. Pickthall"
BOOK_CREDIT = "OpenDua, CC BY 4.0"
VERSE_BREAK = " ۝ "

# Surah, first verse, last verse, title, moods. Whole verses only, so a verse is
# never shown cut off from the words around it.
QURAN_DUAS = [
    (2, 127, 128, "Accept this from us", ["gratitude", "family"]),
    (2, 250, 250, "For patience and firmness", ["stress", "protection"]),
    (2, 286, 286, "Do not burden us beyond our strength", ["forgiveness", "stress", "relief"]),
    (3, 8, 9, "Keep our hearts guided", ["protection", "focus"]),
    (3, 16, 16, "Forgive us and guard us", ["forgiveness"]),
    (3, 26, 27, "Owner of all sovereignty", ["gratitude", "daily"]),
    (3, 38, 38, "For good offspring", ["family"]),
    (3, 53, 53, "Count us among the witnesses", ["gratitude"]),
    (3, 147, 147, "Forgive us and make us firm", ["forgiveness", "stress"]),
    (3, 191, 194, "Reflecting on creation", ["forgiveness", "gratitude"]),
    (5, 83, 83, "We believe, so record us", ["gratitude"]),
    (7, 126, 126, "For steadfastness", ["stress", "protection"]),
    (7, 151, 151, "Mercy for me and my brother", ["forgiveness", "family"]),
    (10, 85, 86, "Our trust is in Allah", ["protection", "anxiety"]),
    (11, 47, 47, "Refuge from asking wrongly", ["forgiveness"]),
    (12, 101, 101, "For a good ending", ["gratitude"]),
    (14, 40, 41, "For prayer, for us and our children", ["prayer", "family", "forgiveness"]),
    (17, 24, 24, "Mercy for parents", ["family"]),
    (17, 80, 80, "A good entry and a good exit", ["travel", "daily"]),
    (18, 10, 10, "Mercy and right guidance", ["focus", "anxiety"]),
    (21, 83, 83, "In illness and hardship", ["healing", "relief"]),
    (21, 89, 89, "For a child", ["family"]),
    (23, 29, 29, "A blessed arrival", ["travel", "family"]),
    (23, 97, 98, "Refuge from evil promptings", ["protection", "anxiety"]),
    (23, 109, 109, "Forgive us and have mercy", ["forgiveness"]),
    (23, 118, 118, "My Lord, forgive and have mercy", ["forgiveness"]),
    (25, 65, 66, "Turn away the Fire", ["protection", "forgiveness"]),
    (25, 74, 74, "Joy in family", ["family"]),
    (26, 83, 85, "For wisdom and good company", ["focus"]),
    (27, 19, 19, "To be thankful", ["gratitude", "family"]),
    (28, 16, 16, "I have wronged myself", ["forgiveness"]),
    (28, 24, 24, "In need of any good", ["daily", "relief"]),
    (29, 30, 30, "Help against corruption", ["protection"]),
    (37, 100, 100, "For righteous children", ["family"]),
    (40, 7, 9, "The angels pray for believers", ["forgiveness", "family"]),
    (46, 15, 15, "Gratitude at forty", ["gratitude", "family"]),
    (59, 10, 10, "A heart free of resentment", ["forgiveness", "family"]),
    (60, 4, 5, "We rely on You", ["anxiety", "protection"]),
    (66, 8, 8, "Perfect our light", ["forgiveness"]),
    (71, 28, 28, "For parents and all believers", ["family", "forgiveness"]),
]

# Dua book topics and the feed moods they stand for.
TOPIC_MOODS = {
    "distress-and-anxiety": "anxiety",
    "protection-and-refuge": "protection",
    "forgiveness-and-repentance": "forgiveness",
    "dhikr-and-praise": "gratitude",
    "sleep-and-waking": "sleep",
    "travel": "travel",
    "knowledge-and-guidance": "focus",
    "illness-and-healing": "healing",
    "prayer-and-the-masjid": "prayer",
    "wudu-and-purification": "prayer",
    "home-and-family": "family",
    "food-and-drink": "daily",
    "gatherings-and-greetings": "daily",
    "weather-and-nature": "daily",
    "fasting": "daily",
    "provision-and-debt": "daily",
}

# Texts for particular occasions that would be out of place in a daily feed.
# They stay in the dua book.
BOOK_ONLY_TOPICS = {"death-and-the-deceased", "hajj-and-umrah"}
BOOK_ONLY_ITEMS = {
    "76",  # The last three surahs, which are cards of their own.
    "129", "130", "131",  # Against an oppressor or an enemy.
    "189",  # A reply to someone else's sneeze.
    "192",  # Before marital relations.
    "246",  # When slaughtering an animal.
}

# How alike two Arabic texts must be to count as the same dua.
SAME_TEXT = 0.85


def check(condition, message):
    if not condition:
        sys.exit(f"error: {message}")


def load_json(path):
    return json.loads(path.read_text(encoding="utf-8"))


def load_verses(name):
    verses = {}
    for line in (ASSETS / "quran" / name).read_text(encoding="utf-8").splitlines():
        match = re.match(r"(\d+)\|(\d+)\|(.+)", line)
        if match:
            verses[int(match[1]), int(match[2])] = match[3]
    check(len(verses) == 6236, f"{name} does not hold 6236 verses")
    return verses


def bare(arabic):
    """The letters alone, for telling whether two texts are the same."""
    letters = re.sub(r"[^ء-ي]", "", arabic)
    return re.sub("[أإآ]", "ا", letters).replace("ى", "ي")


def is_known(text, known):
    return any(
        text in other or difflib.SequenceMatcher(None, text, other).ratio() >= SAME_TEXT
        for other in known
    )


def quran_cards():
    arabic = load_verses("quran-uthmani.txt")
    english = load_verses("en-pickthall.txt")
    for surah, first, last, title, moods in QURAN_DUAS:
        verses = [(surah, verse) for verse in range(first, last + 1)]
        span = str(first) if first == last else f"{first}-{last}"
        yield {
            "id": f"q_{surah}_{first}",
            "type": "dua",
            "title": title,
            "arabic": VERSE_BREAK.join(arabic[verse] for verse in verses),
            "translation": " ".join(english[verse] for verse in verses),
            "reference": f"Quran {surah}:{span}",
            "credit": QURAN_CREDIT,
            "moods": moods,
        }


def book_cards(known):
    """The book's items that are one recitation and nothing else. Items that
    need their instructions or their narration stay in the book."""
    for chapter in load_json(ASSETS / "duas" / "hisn_al_muslim.json")["chapters"]:
        topics = chapter["topics"]
        if BOOK_ONLY_TOPICS.intersection(topics):
            continue
        for entry in chapter["entries"]:
            if entry["reference"] in BOOK_ONLY_ITEMS:
                continue
            blocks = [block for section in entry["sections"] for block in section["blocks"]]
            if len(entry["sections"]) != 1 or len(blocks) != 1:
                continue
            block = blocks[0]
            if block["type"] != "recitation" or block.get("blanks") or block.get("speaker"):
                continue
            text = bare(block["arabic"])
            if is_known(text, known):
                continue
            known.append(text)

            times = block.get("times", 1)
            is_dhikr = times > 1 or "dhikr-and-praise" in topics
            card = {
                "id": f"hisn_{entry['reference']}",
                "type": "adhkar" if is_dhikr else "dua",
                "title": chapter["title"],
                "arabic": block["arabic"],
                "transliteration": block["transliteration"],
                "translation": block["translation"],
                "reference": f"Hisn al-Muslim {entry['reference']}",
                "credit": BOOK_CREDIT,
                "moods": list(dict.fromkeys(TOPIC_MOODS[t] for t in topics if t in TOPIC_MOODS)),
            }
            if times > 1:
                card["repeat_count"] = times
            yield card


def main():
    known = [bare(card["arabic"]) for card in load_json(CURATED)]
    from_quran = list(quran_cards())
    from_book = list(book_cards(known))
    cards = from_quran + from_book
    check(len({card["id"] for card in cards}) == len(cards), "card ids repeat")
    OUTPUT.write_text(
        json.dumps(cards, ensure_ascii=False, indent=1) + "\n",
        encoding="utf-8",
        newline="\n",
    )
    print(f"{len(from_quran)} from the Quran, {len(from_book)} from the dua book")


if __name__ == "__main__":
    main()
