# How the scoring works

This file says how playing is scored, in statements and tables. To change the scoring,
change them here first; the app's code is then changed to match.

The scoring only applies to **live** practice and **levels**, where the song runs in
tempo. While the song waits for your notes, nothing is scored.

The app does all of this today.

## Definitions

| Word | Meaning |
| --- | --- |
| **note** | One key written in the score, for the parts and hands you practise. A chord of three is three notes, each scored by itself. Tied notes are one long note. |
| **start**, **end** | When the score says the note begins and ends. |
| **press**, **release** | When you push the key down, and when you let it go. |
| **beat** | A quarter note, at the speed being played. |
| **tiny margin** | How far from its start a press still counts as in time. |
| **small margin** | How far from its start a press still counts as almost right. |
| **worth** | What a note gives to the score, from 0% to 100%. |

## 1. The numbers

| Number | Value |
| --- | --- |
| Tiny margin | 0.03 s, early or late |
| Small margin, in a song | 0.10 s, early or late |
| Small margin, in a level | The level's own, below |
| Letting go early for free | Half a beat, but at most half of the note |
| Most a note loses for being let go early | 30 points of its 100 |
| A wrong note | Counts as half a missed note |
| Stars | 50, 75 and 95 |

| Tier | Levels | Small margin |
| --- | --- | --- |
| Beginner | 12 | 0.15 s |
| Elementary | 11 | 0.13 to 0.14 s |
| Intermediate | 9 | 0.12 to 0.13 s |
| Advanced | 10 | 0.10 to 0.12 s |
| Professional | 10 | 0.08 to 0.11 s |

The margins are real seconds, so they don't get easier at a slower speed.

## 2. Starting

- The song stands still at the first note. Your press starts the clock, so the first note
  is always in time.
- Nothing you press before that counts, right or wrong.
- With a count-in, presses are ignored until its last beat.

## 3. Pressing a key

A note is correct if its key is pressed:

1. **In time:** at its start, within the tiny margin.
2. **Almost right:** a little early or late, within the small margin.
3. **Late:** after the small margin, but while the note still lasts. It counts, for less.
4. **After its end**, only if still within the margins of 1 or 2. This is for very short
   notes, which end before their margins do. It is scored as 1 or 2.

| You press | Result | Worth |
| --- | --- | --- |
| Within the tiny margin | In time | 100% |
| Within the small margin | Almost right | 80% |
| After the small margin, before the note ends | Late | 40% |
| After the note ends, within a margin | As that margin says | 100% or 80% |
| Never, or after both its end and its margins | Missed | 0% |
| Earlier than the small margin | Wrong note | See part 6 |
| A key that isn't written there | Wrong note | See part 6 |

- A note is scored once, by its first correct press.
- A wrong press doesn't use the note up: it can still be pressed correctly.
- When the same key is written twice in a row, a press within the margins of the second
  note belongs to the second, even if the first still lasts. If it is also within the
  margins of the first and that wasn't played yet, it belongs to the first.

Example in a beginner level (small margin 0.15 s):

| You press | A note of 1 s | A note of 0.1 s |
| --- | --- | --- |
| 0.20 s early | Wrong note | Wrong note |
| 0.10 s early | 80% | 80% |
| 0.02 s late | 100% | 100% |
| 0.12 s late | 80% | 80%, though it has ended |
| 0.50 s late | 40% | Missed |
| 1.10 s late | Missed | Missed |

## 4. Missing a note

A note is missed once it has ended **and** its small margin has gone by. It is worth 0%.
A key pressed after that is a wrong note.

## 5. Holding the key

- How long a note was held is measured from its **written** start to your release, so a
  late press doesn't lose points here too.
- Letting go a little early is free: it leaves time to reach the next note, and covers
  staccato, which the app can't see in the score.
- Letting go earlier than that loses part of the worth, by how much was missing.
- Letting go late costs nothing.
- The pedal holds a note as your finger does, until it comes up. Pressing the same key
  again before that loses nothing.
- If the same key is written again before the note ends, it only has to last until then.
- Very short notes never lose anything: the free part is never less than the small margin.

A whole note lasts 4 beats, so it has to be held for 3.5:

| You let go after | Missing | Loses |
| --- | --- | --- |
| 3.5 beats or more | 0% | 0 |
| 2 beats | 43% | 13 points of its 100 |
| At once | 100% | 30 points of its 100 |

## 6. The score

The score goes from 0 to 100. It is the worth of all the notes added up, divided by the
number of notes in the whole song, those still to come too. Each wrong note adds half a
note to that number, so it lowers the score.

So the score starts at 0 and grows as you play. In a song of 20 notes:

| So far, all in time | Score |
| --- | --- |
| 1 note | 5 |
| 10 notes | 50 |
| All 20 | 100 |

A missed note doesn't lower the score: it only can't be earned any more.

In a loop, or when you start from the middle, only the notes from where you start to where
it stops are counted, so playing them all in time still gives 100.

Example with 10 notes written, and 1 wrong note:

| What happened | Adds to the worth | Adds to the notes |
| --- | --- | --- |
| 7 in time | 7 × 100% = 7.0 | 7 |
| 1 almost right | 0.8 | 1 |
| 1 late | 0.4 | 1 |
| 1 missed | 0 | 1 |
| 1 wrong note | 0 | 0.5 |
| 1 of those in time let go at once | −0.3 | 0 |
| **Total** | **7.9** | **10.5** |

The score is 7.9 ÷ 10.5 = **75**.

Not counted at all: how hard you press, and letting go late.

With the microphone, a note is noticed slightly after it starts and slightly after it ends
(about 0.09 s of silence). Neither is corrected, so the same playing can score lower than
with MIDI.

## 7. Stars and what is saved

A level is always played live, with both hands, at full speed and with no loop. Its stars
come from the best run saved.

| Best score | Stars |
| --- | --- |
| Below 50 | 0 |
| 50 to 74 | 1 |
| 75 to 94 | 2 |
| 95 or more | 3 |

A **whole** run goes from the song's first note to its last, with no loop.

| Run | Can be saved | Saved by itself |
| --- | --- | --- |
| A level, whole and at full speed | Yes | If it is the best |
| A level, anything else | No | No |
| A song, whole | Yes | If it is the best |
| A song, not whole | Yes, if you press save | No |

A run is the best when its score is above 0 and no saved whole run, with the same hands
and as fast or faster, has the same score or more.

## Questions

1. **Letting go late:** should it cost anything? With the pedal down it can't be heard, so
   it would only count with the pedal up.
   Answer:
2. **Letting go early:** is half a beat free right, or should it be stricter? Stricter
   punishes staccato, unless the app learns to read it first.
   Answer:

## Where it is in the code

| Rule | Where |
| --- | --- |
| Small margin of each level | `packages/app_assets/assets/levels/levels.json` |
| Margins of songs, the worth of a press | `PrecisionEntity` |
| Pressing, missing, holding | `PlayAlongRepositoryImpl` |
| The score, what holding and wrong notes cost | `LiveScoreEntity` |
| Stars | `LevelEntity` |
| What is saved | `ScoreAttemptEntity.isBestOf`, `PlayAlongStoreSuccessState.canSaveResult` |
