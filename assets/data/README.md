# Card library

`cards.json` is the offline content bundled with the app.

> **Before shipping:** the current entries are a starter set for development.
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
| `transliteration` | no       | Latin transliteration                                             |
| `moods`           | no       | Names from the `Mood` enum; the first one is shown on the card    |
| `routine`         | no       | `anytime` (default), `morning`, `evening`, `sleep`, `afterPrayer`, or a list     |
| `repeat_count`    | no       | Positive integer, default `1`                                     |
| `has_audio`       | no       | `true` once `<AUDIO_BASE_URL>/audio/<id>.mp3` is published        |
| `audio_url`       | no       | Full URL of an MP3 hosted elsewhere; no `has_audio` needed        |

The text must match the recording word for word; narrations differ in word order.

`flutter test` validates the whole file.
