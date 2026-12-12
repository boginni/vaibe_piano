# How the scoring works

Each part has an explanation, then the exact rule in pseudocode. The pseudocode is
between `[code]` and `[/code]`:

```
[code: name of the rule]
  ...
[/code]
```

**To change the scoring, edit the pseudocode.** Any wording will do, it doesn't have to
compile. Where the text and the pseudocode disagree, the pseudocode wins. Once you are
done, the app's code is changed to match it.

Today this file describes what the app does now. Part 8 is a proposal, not built.

It only applies to **live** practice and **levels**, where the song runs in tempo.
While the song waits for your notes, nothing is scored.

## Definitions

| Word | Meaning |
| --- | --- |
| **note** | One key written in the score, for the parts and hands you practise. A chord of three is three notes. Tied notes are one long note. |
| **start**, **end** | When the score says the note begins and ends. |
| **press**, **release** | When you push the key down, and when you let it go. |
| **off** | The distance between your press and the note's start, in real seconds. Early is negative, late is positive. |
| **beat** | A quarter note, at the speed being played. |
| **now** | Where the song is when something happens. |
| **tolerance** | How far off a press can be and still be worth 100%. |
| **window** | How far off a press can be and still count as that note. |

Each note goes through one of these:

- **hit**: you pressed it inside its window;
- **missed**: its window went by and you didn't.

A press that belongs to no note is **wrong**.

## 1. The numbers

Every number used below is here, so this is the first place to look when something
feels too strict or too easy.

```
[code: numbers]
  TOLERANCE = in a level:  the level's own (table below)
              in a song:   0.10 seconds

  FADE          = 0.10 seconds    // from worth 100% to worth 0%
  WINDOW        = TOLERANCE + FADE

  FREE_RELEASE  = 0.5 beat        // letting go this early costs nothing
  HOLD_WEIGHT   = 30%             // the most a note loses for being let go early
  WRONG_WEIGHT  = 0.5             // a wrong note, counted in missed notes

  STARS         = 50, 75, 100     // you said the third should be 95
[/code]
```

| Tier | Levels | Tolerance |
| --- | --- | --- |
| Beginner | 12 | 0.15 s |
| Elementary | 11 | 0.13 to 0.14 s |
| Intermediate | 9 | 0.12 to 0.13 s |
| Advanced | 10 | 0.10 to 0.12 s |
| Professional | 10 | 0.08 to 0.11 s |

The seconds are real seconds, so they don't get easier at a slower speed.

## 2. Starting

The song waits on the first note. Your press starts the clock, so the first note is
always exactly in time. Nothing you press before that counts, right or wrong. If you use
a count-in, presses during it are ignored until its last beat.

```
[code: start]
  earned  = 0      // what the hits are worth, added up
  hits    = 0
  missed  = 0
  wrong   = 0
  unheld  = 0      // how much was missing from notes let go early, added up

  the song stands still at the first note
  when a press matches a note (rule "press"):
      the clock starts
[/code]
```

## 3. Pressing a key

The app looks for a note of that key, near now, that you haven't played yet. If there are
two, the press goes to the **earliest**, not the nearest. Then it measures how far off
you were. Early and late count the same.

Up to the tolerance a press is worth 100%. After that its worth falls evenly, and reaches
0% at the end of the window.

```
[code: press]
  when you press a key:
      note = the earliest note of the same key
             that is not hit and not missed yet
             and where |now - note.start| <= WINDOW

      if there is no such note:
          if the clock is running:
              wrong = wrong + 1
          stop here

      note is hit
      hits   = hits + 1
      earned = earned + press_worth(now - note.start)

  press_worth(off):
      if |off| <= TOLERANCE:
          return 100%
      else:
          return 100% - (|off| - TOLERANCE) / FADE      // never below 0%
[/code]
```

With a tolerance of 0.15 s:

| You press | Worth |
| --- | --- |
| exactly in time | 100% |
| 0.10 s late | 100% |
| 0.15 s late | 100% |
| 0.20 s late | 50% |
| 0.25 s late | 0% |
| later than that | wrong, and the note is missed |

So today it does **not** tell 0.00 s from 0.10 s: both are perfect.

## 4. Missing a note

A note is missed once it is too late to press it. It is worth 0%.

```
[code: miss]
  at every moment:
      for each note not hit yet:
          if now > note.start + WINDOW:
              note is missed
              missed = missed + 1
[/code]
```

## 5. Holding the key

The app measures how long the note lasted, from its **written** start to your release. It
only looks at notes you hit.

You may let go a little early for free. This leaves time to reach the next note, and
covers staccato, which the app can't see in the score. Earlier than that, the note loses
part of its worth, by how much of it was missing. Letting go **late** costs nothing.

The pedal holds a note as your finger does: with it down, the note lasts until the pedal
comes up.

```
[code: release]
  when you release a key:
      if its note was not hit, or the song is paused:
          stop here
      if the pedal is down:
          wait, and do this when the pedal comes up
          (unless you press the same key again before: then nothing is lost)

      written = note.end - note.start
                // if the same key is written again before note.end,
                // the note only has to last until then
      free    = FREE_RELEASE, but at most half of written
      free    = at least WINDOW
      needed  = written - free
      held    = now - note.start

      if needed <= 0 or held >= needed:
          nothing is lost
      else:
          unheld = unheld + (1 - held / needed)      // from 0 to 1
[/code]
```

`free` is never less than the window, so very short notes are never marked.

A whole note lasts 4 beats, so it has to be held for 3.5:

| You let go after | Missing | Loses |
| --- | --- | --- |
| 3.5 beats or more | 0% | 0 |
| 2 beats | 43% | 13 points of its 100 |
| at once | 100% | 30 points of its 100 |

## 6. The score

The score is the average worth of the notes so far, from 0 to 100. Wrong notes make the
total harder to fill.

```
[code: score]
  at any moment:
      got = earned - HOLD_WEIGHT * unheld           // never below 0
      of  = hits + missed + WRONG_WEIGHT * wrong

      if of == 0:  score = 0
      else:        score = round(100 * got / of)

  when the song ends:
      every note not hit is missed
      the score is final
[/code]
```

Example with 10 notes: 8 perfect, 1 worth 50%, 1 missed, 1 wrong press, and one of the
perfect ones let go at once.

```
  got   = 8.5 - 30% * 1  = 8.2
  of    = 9 + 1 + 0.5 * 1 = 10.5
  score = 100 * 8.2 / 10.5 = 78
```

## 7. Stars and what is saved

A level is always played live, with both hands, at full speed and with no loop. Its stars
come from the best run saved.

In your own songs you can choose the speed, the hands and a loop, so runs are only
compared when they are alike. `whole` means from the song's first note to its last, with
no loop.

```
[code: stars]
  best  = the highest score saved for the level
  stars = how many of STARS the best reaches      // 0 to 3
[/code]

[code: save]
  when a run ends:
      in a level:
          it can be saved only if it is whole and at full speed
      in a song:
          it can always be saved

      it is saved by itself if:
          it can be saved
          and it is whole
          and score > 0
          and no saved run that is whole, with the same hands
              and as fast or faster, has the same score or more

      otherwise it is saved only if you press save
[/code]
```

**Not counted at all:** how hard you press, and letting go late.

**With the microphone**, a note is noticed slightly after it starts and slightly after it
ends (about 0.09 s of silence). Neither is corrected, so the same playing can score lower
than with MIDI.

## 8. Proposal: closer to what you described (not built)

You described measuring the distance at **both** ends: when the note is pressed, and when
it is let go. This is how I understood it. If it is what you want, correct it here and say
so, and it replaces parts 3, 5 and 6.

```
[code: proposal, numbers]
  PERFECT        = 0.03 seconds    // worth 100% up to here
  WINDOW         = 0.25 seconds    // worth 0% from here, and not that note after
  PRESS_SHARE    = 70%
  RELEASE_SHARE  = 30%
  STARS          = 50, 75, 95      // nobody gets 100
[/code]

[code: proposal, worth of a note]
  worth(off):
      if |off| <= PERFECT:  return 100%
      else:                 falls evenly from 100% at PERFECT to 0% at WINDOW

  note_worth = PRESS_SHARE   * worth(press   - note.start)
             + RELEASE_SHARE * worth(release - note.end)

  // early and late count the same at both ends
  // a missed note is worth 0%, also for its release
[/code]

[code: proposal, score]
  score = round(100 * (all note_worth added up)
                    / (hits + missed + WRONG_WEIGHT * wrong))
[/code]
```

How the two compare, for a level with a tolerance of 0.15 s:

| You press | Today | Proposal |
| --- | --- | --- |
| exactly in time | 100% | 100% |
| 0.05 s late | 100% | 91% |
| 0.10 s late | 100% | 68% |
| 0.15 s late | 100% | 45% |
| 0.20 s late | 50% | 23% |

## Questions

Answer here, or change the pseudocode directly.

1. **Press:** should 0.10 s late be worth less than exactly in time? (`TOLERANCE`, or
   `PERFECT` in the proposal)
   Answer:
2. **Levels:** in the proposal, should easier levels still be more forgiving, with a wider
   `PERFECT` or `WINDOW`?
   Answer:
3. **Letting go late:** should it cost anything? With the pedal down it can't be heard, so
   it would only count with the pedal up.
   Answer:
4. **Letting go early:** is half a beat free right, or should it be stricter? Stricter
   punishes staccato, up to 28% of the notes in La Campanella, unless the app learns to
   read it first.
   Answer:
5. **Press and hold:** how much is each worth? Today holding is up to 30 points.
   Answer:
6. **Stars:** 50, 75 and 95?
   Answer:

## Where it is in the code

| Rule | Where |
| --- | --- |
| `TOLERANCE` of each level | `packages/app_assets/assets/levels/levels.json` |
| `TOLERANCE` of songs, `FADE`, `press_worth` | `PrecisionEntity` |
| `press`, `miss`, `release`, `FREE_RELEASE` | `PlayAlongRepositoryImpl` |
| `score`, `HOLD_WEIGHT`, `WRONG_WEIGHT` | `LiveScoreEntity` |
| `stars`, `STARS` | `LevelEntity` |
| `save` | `ScoreAttemptEntity.isBestOf`, `PlayAlongStoreReadyState.canSaveResult` |
