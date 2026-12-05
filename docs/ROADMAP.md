# Content and feature roadmap

Ideas for what Sakina Swipe can add next. Nothing here is a religious ruling.
Every Arabic text, translation, reference and grading needs review by a
qualified person before it ships.

## What the app has today

| Area     | Today                                                             |
| -------- | ----------------------------------------------------------------- |
| Cards    | 38: Duas, Adhkar and short Hadith (22 with audio)                 |
| Routines | Morning, Evening, Before Sleep, After Prayer                      |
| Prayers  | Five obligatory, plus Tahajjud, Duha, Witr and up to 10 of your own |
| Focus    | Anxiety, Morning/Evening, Hadith, Gratitude/Forgiveness, Sleep    |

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

A browsable library next to the swipe feed.

| Book / section       | Suggested chapters                                      |
| -------------------- | ------------------------------------------------------- |
| Quran                | Juz Amma first; Al-Mulk, Al-Kahf (Friday), Ya-Sin; Quranic duas; later all 114 surahs |
| Hadith collections   | An-Nawawi's Forty; then selections from Riyad as-Salihin, Al-Adab al-Mufrad |
| Fortress (Hisn) style duas | Waking, home, wudu, mosque, prayer, food, travel, sickness, funeral |
| 99 Names of Allah    | Name, meaning, short reflection                          |
| Pillars              | Five pillars of Islam, six articles of faith             |
| Learning to pray     | Wudu, prayer steps, what is recited                      |
| Seerah               | Short daily episodes from the Prophet's life             |
| Manners (Adab)       | Parents, neighbours, speech, trade                       |

Two things to settle first:

- **Licences.** Most modern translations are copyrighted. Get written terms
  that allow use in a paid app, for text and audio, before bundling anything.
- **Differences between schools.** Rules of purification, prayer and fasting
  differ between madhhabs. Either let the user choose one and have content
  reviewed for each, or keep to texts and avoid rulings.

A full Quran needs its own data model (surah, ayah, page, juz) and on-demand
download. It should be a separate feature, not more entries in `cards.json`.

## Feature ideas

### Next

| Feature                      | Why                                            |
| ---------------------------- | ---------------------------------------------- |
| Automatic prayer times       | Calculated from location, with a choice of method and Asr rule, and a manual correction per prayer |
| Free tasbih counter          | Count any dhikr with a custom target           |
| Search                       | Find a dua by word, situation or reference     |
| More than one focus          | Most people have several needs                 |
| Translations in more languages | Tamil, Urdu, Malay, Indonesian, French, subject to licences |

### Later

| Feature                    | Notes                                              |
| -------------------------- | -------------------------------------------------- |
| Hijri calendar             | Ramadan, Eid, white days; allow a day's adjustment |
| Ramadan mode               | Suhoor and iftar reminders, fasting and Quran log  |
| Make-up (qada) tracker     | Missed prayers and fasts                           |
| Gentle streaks and history | Weekly view of prayers and routines                |
| Qibla compass              | Needs location and sensors                         |
| Dark mode                  | Night reading                                      |
| Home-screen widgets        | Already advertised on the paywall                  |
| Backup and sync            | Keep progress when changing phones                 |
| Zakat calculator           | Needs careful review                               |

Keep prayer times, reminders and the core Adhkar free. Premium fits extra
reciters, themes, widgets and offline packs.
