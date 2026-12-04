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
| `routine`         | no       | `anytime` (default), `morning`, `evening`, `sleep`, or a list     |
| `repeat_count`    | no       | Positive integer, default `1`                                     |
| `audio_url`       | no       | Full MP3 URL. Overrides `<AUDIO_BASE_URL>/audio/<id>.mp3`         |

`flutter test` validates the whole file.
