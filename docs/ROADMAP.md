# Content and feature roadmap

Ideas for what Sakina Swipe can add next. Nothing here is a religious ruling.
Every Arabic text, translation, reference and grading needs review by a
qualified person before it ships.

## What the app has today

| Area     | Today                                                             |
| -------- | ----------------------------------------------------------------- |
| Cards    | 193: 38 hand-written (22 with audio, 7 Hadith), 40 Quran duas, 115 from Hisn al-Muslim |
| Quran    | All 114 surahs, Arabic with Pickthall's English, by surah or juz  |
| Dua book | Hisn al-Muslim: 132 chapters, 267 items, searchable by topic      |
| Routines | Morning, Evening, Before Sleep, After Prayer                      |
| Prayers  | Five obligatory, plus Tahajjud, Duha, Witr and up to 10 of your own |
| Focus    | Anxiety, Morning/Evening, Hadith, Gratitude/Forgiveness, Sleep    |
| Topics   | 14 feed filters; the order changes daily                          |
| Tasbih   | Six adhkar, counted towards history                               |
| Pro      | Extra themes, plain images, streaks and history, Android widget   |

## New focus types

| Focus                 | What it would hold                          | Effort |
| --------------------- | ------------------------------------------- | ------ |
| Patience and hardship | Sabr, trust in Allah, grief and loss        | Low    |
| Healing and illness   | Duas for the sick, ruqyah from Quran/Sunnah | Medium |
| Rizq and debt         | Provision, work, relief from debt           | Low    |
| Family                | Parents, spouse, children                   | Low    |
| Decisions             | Istikhara and guidance                      | Low    |
| Anger and character   | Self-restraint, good speech                 | Low    |
| Daily life            | Home, food, clothing, mosque, wudu, rain    | Medium |
| Ramadan and fasting   | Suhoor, iftar, Laylat al-Qadr, last ten     | Medium |
| Hajj and Umrah        | Talbiyah, tawaf, sa'i, Arafah               | High   |
| New Muslim / learning | Shahada, how to pray, short surahs          | High   |

Adding a focus means adding a `Mood`, tagging cards with it, and adding a
`FeedFilter` and, if it should appear in onboarding, a `UserIntent`.

## Book sections ("Library")

The Quran and Hisn al-Muslim are in. Candidates for later:

| Book / section       | Suggested chapters                                      |
| -------------------- | ------------------------------------------------------- |
| Hadith collections   | An-Nawawi's Forty; then selections from Riyad as-Salihin, Al-Adab al-Mufrad |
| 99 Names of Allah    | Name, meaning, short reflection                          |
| Pillars              | Five pillars of Islam, six articles of faith             |
| Learning to pray     | Wudu, prayer steps, what is recited                      |
| Seerah               | Short daily episodes from the Prophet's life             |
| Manners (Adab)       | Parents, neighbours, speech, trade                       |

Next for the books that are in: verse bookmarks, Quran recitation, audio for the
dua book (OpenDua publishes it under CC BY 4.0), word search in the translation,
a page (mushaf) view and translations in more languages.

Two things to settle first:

- **Licences.** Most modern translations are copyrighted. Get written terms
  that allow use in a paid app, for text and audio, before bundling anything.
- **Differences between schools.** Rules of purification, prayer and fasting
  differ between madhhabs. Either let the user choose one and have content
  reviewed for each, or keep to texts and avoid rulings.

## Feature ideas

### Next

| Feature                      | Why                                            |
| ---------------------------- | ---------------------------------------------- |
| Automatic prayer times       | Calculated from location, with a choice of method and Asr rule, and a manual correction per prayer |
| Tasbih: own phrase and target | Today it counts six set adhkar                |
| Search                       | Find a dua by word, situation or reference     |
| More than one focus          | Most people have several needs                 |
| Translations in more languages | Tamil, Urdu, Malay, Indonesian, French, subject to licences |

### Later

| Feature                    | Notes                                              |
| -------------------------- | -------------------------------------------------- |
| Hijri calendar             | Ramadan, Eid, white days; allow a day's adjustment |
| Ramadan mode               | Suhoor and iftar reminders, fasting and Quran log  |
| Make-up (qada) tracker     | Missed prayers and fasts                           |
| Qibla compass              | Needs location and sensors                         |
| Dark mode                  | Night reading                                      |
| iOS home-screen widget     | Android has the daily dua widget                   |
| Zakat calculator           | Needs careful review                               |

Keep prayer times, reminders and the core Adhkar free. Extra reciters and
content packs could join Pro once licensed audio and reviewed texts exist.
