# Card library

The feed's offline content, in two files:

| File | Holds | How to change it |
| --- | --- | --- |
| `cards.json` | 38 hand-written cards: routines, recordings, Hadith | Edit by hand |
| `library_cards.json` | 155 cards copied from the bundled Quran (40) and Hisn al-Muslim (115) | Edit the choices in `tool/build_cards.py`, then run it. Never edit the file |

**Where the English comes from.** Every translation is quoted from Pickthall or
OpenDua and credited, except the 7 Hadith and `dua_distress` (OpenDua's
translation of it leaves a word out). Those 8 have no recorded source; settle
them before release. `flutter test` fails if any other card strays.

Cards with `credit` carry it when shared. They are
not part of any routine. Dua book items that need their instructions or
narration, funeral and Hajj texts and a few occasion-bound ones stay in the book
only.

> **Before shipping:** the entries of `cards.json` are a starter set.
> Have a qualified reviewer verify every Arabic text (including tashkeel),
> transliteration, translation, reference and Hadith grading.

## Schema

| Field             | Required | Values                                                            |
| ----------------- | -------- | ----------------------------------------------------------------- |
| `id`              | yes      | Unique, stable string. Bookmarks and audio files are keyed on it. |
| `type`            | yes      | `dua`, `adhkar`, `hadith`                                         |
| `title`           | yes      | Short English title                                               |
| `arabic`          | yes      | Arabic text with tashkeel                                         |
| `translation`     | yes      | English translation                                               |
| `reference`       | yes      | Source, e.g. `Sahih al-Bukhari 6369`                              |
| `credit`          | no       | Who must be named when the text is shared or shown on the widget  |
| `transliteration` | no       | Latin transliteration                                             |
| `moods`           | no       | Names from the `Mood` enum; the first one is shown on the card    |
| `routine`         | no       | `anytime` (default), `morning`, `evening`, `sleep`, `afterPrayer`, or a list     |
| `repeat_count`    | no       | Positive integer, default `1`                                     |
| `has_audio`       | no       | `true` once `<AUDIO_BASE_URL>/audio/<id>.mp3` is published        |
| `audio_url`       | no       | Full URL of an MP3 hosted elsewhere; no `has_audio` needed        |

The text must match the recording word for word; narrations differ in word order.

`flutter test` validates the whole file.
