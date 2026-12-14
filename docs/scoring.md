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
| **1/1, 1/2, 1/4, 1/8, 1/16, 1/32** | The length of a note, from a whole note down, at the speed being played. They can be added: 1/4 + 1/8 is a dotted 1/4. 1/64 and 1/128 are shorter still. |
| **points** | What a note gives to the score, from 0 to 100. |

## 1. The numbers

They are the same for every song and every level.

Each note is worth 100 points:

| For | Points |
| --- | --- |
| Pressing | 50 |
| Holding | 25 |
| Letting go at the right time | 25 |

| You press, early or late | Points |
| --- | --- |
| Within 1/64 of its start | 50 |
| Within 1/16 of its start | 40 |
| Later, while the note lasts | 20 |
| Never | 0, and none for holding or letting go |

| You hold | Points |
| --- | --- |
| Until 1/8 before its end, or for half of a note shorter than 1/4 | All 25 |
| For less | The part of the 25 received until you let go |

| You let go, early or late | Points |
| --- | --- |
| Within 1/8 of its end, or half of a note shorter than 1/4 | 25 |
| Any other time | 0 |

Points received are never taken back.

| Also | |
| --- | --- |
| Each wrong note | Costs about half a missed note |
| Stars | 1 at 50, 2 at 75, 3 at 95 |

For a press, 1/64 is always 0.03125 s and 1/16 is always 0.125 s: their lengths at 120
beats a minute, whatever the song's speed. For letting go, 1/8 follows the song's speed.

## 2. Starting

- The song stands still at the first note. Your press starts the clock, so the first note
  is always in time.
- Nothing you press before that counts, right or wrong.
- With a count-in, presses are ignored until its last beat.

## 3. Pressing a key

A note is correct if its key is pressed:

1. **In time:** within 1/64 of its start, early or late.
2. **Almost right:** within 1/16 of its start, early or late.
3. **Late:** more than 1/16 after its start, but while the note still lasts. It counts, for fewer points.
4. **After its end**, only if still within 1/16 of its start. This is for notes shorter than
   1/16. It is scored as 1 or 2.

| You press | Result | Points |
| --- | --- | --- |
| Within 1/64 of the start | In time | 50 |
| Within 1/16 of the start | Almost right | 40 |
| More than 1/16 late, before the note ends | Late | 20 |
| After the note ends, within 1/64 of its start | In time | 50 |
| After the note ends, within 1/16 of its start | Almost right | 40 |
| Never, or after its end and more than 1/16 late | Missed | 0 |
| More than 1/16 early | Wrong note | See part 6 |
| A key that isn't written there | Wrong note | See part 6 |

- A note is scored once, by its first correct press.
- A wrong press doesn't use the note up: it can still be pressed correctly.
- When the same key is written twice in a row, a press within 1/16 of the second note's
  start belongs to the second, even if the first still lasts. If it is also within 1/16 of
  the first's start and that wasn't played yet, it belongs to the first.

Example at 120 beats a minute, the points for the press:

| You press | A 1/2 note | A 1/32 note |
| --- | --- | --- |
| 1/8 early | Wrong note | Wrong note |
| 1/32 + 1/64 early | 40 | 40 |
| 1/128 late | 50 | 50 |
| 1/16 late | 40 | 40, though it has ended |
| 1/4 late | 20 | Missed |
| 1/2 + 1/16 late | Missed | Missed |

## 4. Missing a note

A note is missed once it has ended **and** 1/16 has gone by since its start. It gives 0 points.
A key pressed after that is a wrong note.

## 5. Holding the key, and letting go

**Holding: 25 points.**

- They come evenly while you hold, from the note's **written** start, so a late press
  doesn't lose points here too.
- All 25 are in at 1/8 before the note's end, or at half of it for a note shorter than 1/4.
- Letting go stops them there. Nothing received is taken back.

**Letting go at the right time: 25 points.**

- The right time is within 1/8 of the note's end, early or late, or within half of the note
  for one shorter than 1/4.
- It is all or nothing: 25 at the right time, 0 at any other.
- It is never less than 0.125 s each way, however short the note. When that is more than
  the 1/8 or the half, all the points for holding are in that much earlier too.

**The pedal and the same key again:**

- The pedal holds a note as your finger does, until it comes up.
- While the pedal is down, letting go late can't be heard, so a note it holds past its end
  gets the 25 points.
- If the same key is written again before the note ends, the note ends there.
- Notes still down when the song ends count as let go at the right time.

Points in a song at 120 beats (1/4 notes) a minute, pressed in time (50):

| Note | All 100 if let go | Let go at half of the note | Let go at a quarter of the note |
| --- | --- | --- | --- |
| 1/8 | From 1/16 to 1/8 + 1/16 | 100 | 62.5 |
| 1/4 | From 1/8 to 1/4 + 1/8 | 100 | 62.5 |
| 1/2 | From 1/4 + 1/8 to 1/2 + 1/8 | 66.7 | 58.3 |
| 1/1 | From 1/2 + 1/4 + 1/8 to 1/1 + 1/8 | 64.3 | 57.1 |

The score on the screen gets a note's points for the press at once, and the rest when the
note is let go, or once it is too late to.

## 6. The score

The score goes from 0 to 100. It is the points of all the notes added up, divided by the
number of notes in the whole song, those still to come too. Each wrong note adds half a
note to that number, so it lowers the score.

So the score starts at 0 and grows as you play. In a song of 20 notes:

| So far, all perfect | Score |
| --- | --- |
| 1 note | 5 |
| 10 notes | 50 |
| All 20 | 100 |

A missed note doesn't lower the score: it only can't be earned any more.

In a loop, or when you start from the middle, only the notes from where you start to where
it stops are counted, so playing them all in time still gives 100.

Example with 10 notes written, and 1 wrong note:

| What happened | Points | Notes |
| --- | --- | --- |
| 6 in time, held and let go at the right time | 6 × 100 = 600 | 6 |
| 1 in time, let go at once | 50 | 1 |
| 1 almost right, the rest as it should | 40 + 25 + 25 = 90 | 1 |
| 1 late, the rest as it should | 20 + 25 + 25 = 70 | 1 |
| 1 missed | 0 | 1 |
| 1 wrong note | 0 | 0.5 |
| **Total** | **810** | **10.5** |

The score is 810 ÷ 10.5 = **77**.

Not counted at all: how hard you press.

With the microphone, a note is noticed slightly after it starts and slightly after it ends
(about 1/32 + 1/64 of silence at 120 beats a minute, 0.09 s). Neither is corrected, so the same playing can score lower than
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

## Where it is in the code

| Rule | Where |
| --- | --- |
| 1/64 and 1/16 for a press, and its points | `PrecisionEntity` |
| Pressing, missing | `PlayAlongRepositoryImpl` |
| 1/8 around the end of a note | `PlayAlongRepositoryImpl.freeGap` |
| Holding, and letting go at the right time | `HeldNoteModel` |
| The score, the 25 points of holding and of letting go, what wrong notes cost | `LiveScoreEntity` |
| Stars | `LevelEntity` |
| What is saved | `ScoreAttemptEntity.isBestOf`, `PlayAlongStoreSuccessState.canSaveResult` |
