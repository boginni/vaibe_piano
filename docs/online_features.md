# Online features, song writing and the song generator

How the next features will work, before any is built. The contracts are in
`lib/src/domain`, with no implementation, registration or screen yet.

| Feature | Contract | Needs an account | Needs a server |
| --- | --- | --- | --- |
| Practice history | `PracticeHistoryRepository` | no | no |
| Progress online | `ProgressSyncRepository` | yes | yes |
| Friends | `FriendsRepository` | yes | yes |
| Score library | `ScoreLibraryRepository` | only for "mine" | yes |
| Song writing | `WrittenSongRepository` | no | no |
| Song generator | `SongGeneratorRepository` | no | no |

## Rules for all of them

- **This computer first.** Everything is kept here and works offline and as a
  guest. Online is a copy that catches up.
- **Never on the notes' path.** A practice record is added when practice stops;
  syncing runs apart and a failure shows only in its own place. A slow server
  must not be heard.
- **The server sits behind a datasource**, so Firebase, our own server or a
  sandbox are the same to the repositories. Every server error becomes an
  `OnlineFailure` with a reason.
- **The server decides who sees what.** The app hiding something is not
  protection: each rule below (friends only, mine only, blocked) is checked there.

## What has to change first

1. **A song needs an id that isn't its path.** Places, fingerings, saved scores and
   `PlayAlongStoreSuccessState` use the file's absolute path, which means nothing on
   another computer, breaks when a file is moved, and doesn't exist for a
   generated or written song. The id (`songId`):
   - a file, opened or downloaded: `file:<sha256 of its bytes>`;
   - a level: `level:<its id>`, as `LevelEntity.path` already is;
   - a written song: `written:<its id>`, since its content changes;
   - a generated one: `generated:<its options>`.

   `SongPlaceRepository`, `FingeringRepository` and `ScoreAttemptRepository` move to it, carrying over what
   was saved by path the first time each file is opened. The path stays only in the
   recent songs.
2. **Saying what changed last.** Saved places and fingerings get an `updatedAt`.
3. **Writing songs out.** `ScoreModel`, `TimingModel` and `SongModel` only read
   `sheet.json`. Written songs need the way back too, checked by reading what
   was written.
4. **A session that lasts.** The sandbox keeps it in memory, so each start is a new
   guest and nobody stays signed in. Progress online needs it stored (with a secure
   storage for the tokens), with the real server.

## Progress

`PracticeRecordEntity` is one stretch of practice: the song, how long, the mode,
hands, parts, speed and span, and the wrong notes. It is written by itself, waiting
or live, and is useful alone (minutes per day, songs practised). It isn't a
`ScoreAttemptEntity`, which is how well a live run went, saved and deleted by the
player, and from which the levels' stars come. Both are synced.

How two computers are put together:

| What | Rule |
| --- | --- |
| Practice records | Never change, so keep all, by id |
| Saved scores | Keep all, by song and `playedAt`; a deleted one leaves a mark, or the other computer brings it back |
| Levels' stars | Not synced: worked out from the saved scores |
| A song's place, its fingering | Per song, the latest `updatedAt` wins |
| Zoom, one line, names shown, follow (in the place today) | Stay here: they fit this screen |
| Layout, sound, devices, settings | Stay here |

A record is kept under the account it was made in, or as a guest's. A new account
made from the guest takes the guest's. Signing in to an account that already exists
asks first (`hasGuestProgress`, `adoptGuestProgress`): someone else may have been
playing. Signing out stops the sync and shows the guest's again.

## Friends

- Found by a **friend code** given by hand. No search by name or email, so nobody
  can look up who uses the app.
- Others see a `PlayerEntity`: an id and a name, never the email. An account with no
  name must choose one first.
- Ask, accept, dismiss, remove, block. A blocked player isn't told.
- What was practised is shared only once turned on (`sharesPractice`, off at first):
  the song's title, for how long and when. Not mistakes.
- Later, on top of this: sending a friend a written song, or a generated exercise
  (its options are enough to make the same one).

## Score library

- Two shelves: the **catalog** everyone can download, and **mine**, the player's own
  scores kept online and seen by nobody else.
- A download is a file in the app's data folder, opened through
  `SongRepository.load` like any other. Nothing else needs to know
  where it came from, and it works offline afterwards. The file is checked against
  the id in `songId`.
- **Undecided:** a place to quickly download `.mid` and `.mxl` files. Its layout, how it
  works and how it meets the rest of the app are open. What is settled: the files get a
  folder of their own in the app's data folder, a value of `LocalFolderEnum`, opened
  from the settings' Local files section. `.mid` also needs a `SongFormat`, as none
  reads it yet.
- Only scores we may give out go in the catalog, each with its `license`. Old music
  isn't enough: the arrangement and the engraving have owners too. Songs still
  under copyright are in `scores/copyright/`, out of git; the rest of `scores/` are
  mostly other people's arrangements, so each needs its license checked first.

## Song writing

- Grows out of the blank sheet, which already writes what is played
  (`SheetWritingRepository.write`). First step: keep the blank sheet as a song. Then
  editing: choose a note, change, remove, undo.
- `WrittenSongRepository` only keeps songs; changing the score stays in
  `SheetWritingRepository`.
- It can write what `sheet_music` can hold: one voice per staff, one key and bar
  length, no tuplets. Enough to start; more means changing the shared package.
- Saved as `sheet.json`, so a song can be exported, put on the "mine" shelf or
  practised like any other.

## Song generator

- For reading practice: music never seen before, at the player's level, without end.
- Pure and by **seed**: the same options always give the same notes, so an exercise
  can be repeated, compared and sent. Each bar's randomness comes from the seed and
  the bar's number, so `extend` and a longer `generate` agree.
- The options are what makes reading hard: clefs, key, shortest note, widest leap,
  notes at once, accidentals. The screen offers a few levels that fill them in.
- It should sound like music: a chord progression per phrase, chord tones on the
  strong beats, steps between them, a cadence every four or eight bars.
- **Endless:** the blank sheet grows by bars, but play-along works its steps out once,
  in `start`, and knows the song's end. It needs a way to take more of the song
  without starting over, off the notes' path, and to drop bars long gone.

## Order

1. Song ids, with the saved places and fingerings carried over.
2. Song generator, a fixed length first, then endless. No server.
3. Practice history. No server.
4. Keeping written songs, with the `sheet.json` writer. No server.
5. The server and a session that lasts; then progress online.
6. Score library.
7. Friends.

1 to 4 don't wait for the server. 1 comes first because each song saved by path
until then is one more to carry over.

## To decide

- **The server.** Suggested: Firebase, over REST as `firebase_auth_adapter` already
  does (FlutterFire has no Linux support): sign-in is written, it has nothing to
  keep running, and its rules cover friends only and mine only. Our own server
  (`custom_auth_adapter`) is freer in searching the catalog, but has to be written,
  hosted and kept safe.
- **Where they show.** Suggested: the library and friends as pages pushed over the
  shell, as the sign-in pages are; the generator beside "open" in the song bar;
  song writing on the blank sheet itself.
- **Where the catalog's scores come from**, and who checks their licenses.
