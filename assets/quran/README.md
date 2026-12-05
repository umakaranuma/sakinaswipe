# Quran

Built by `python -I tool/build_library.py` (see that file for the source URLs).
Do not edit these files by hand.

| File               | Holds                     | Licence / status |
| ------------------ | ------------------------- | ---------------- |
| `quran-uthmani.txt` | Arabic, Uthmani script   | Tanzil Project, CC BY 3.0. Copied byte for byte: **changing the text is not allowed**, the copyright block must stay, and the app must name Tanzil and link to tanzil.net |
| `metadata.json`    | Surah names and juz starts | From Tanzil's metadata file, CC BY |
| `en-pickthall.txt` | English translation       | Mohammed Marmaduke Pickthall, 1930, public domain |

Four verses (17:33, 39:46, 45:32, 56:26) carry mistyped verse markers in the
translation source. The build script maps those markers explicitly; the text
under them is unchanged.

Check <https://tanzil.net/updates/> for corrections to the Arabic text.
