# vaibe_piano_server

Vaibe Piano's server. It asks Claude for what a signed-in player can't paste
in by hand, and counts what each one spends:

| Route | What it does |
| --- | --- |
| `GET /v1/usage` | The month's tokens: in, out and the limit |
| `POST /v1/fingering` | Sends the app's fingering request to Claude, answers with the text the app checks as it does a pasted one |
| `POST /v1/variation` | Sends a song's notes and "simpler" or "harder", answers with the new version's notes |
| `GET /health` | `ok`, for the VPS's checks |

The requests and answers are `../vaibe_piano_contracts`, which the app uses too.

## Each request

1. **Who asks:** the `Authorization: Bearer <Firebase ID token>`, checked by
   Firebase's `accounts:lookup`. No token or a bad one is `signedOut` (401); a
   guest, `accountRequired` (403).
2. **The quota:** the most the call can cost (its prompt, about 3 characters a
   token, plus its `max_tokens`) is reserved first, so two calls at once can't go
   past the month's `MONTHLY_TOKEN_LIMIT`; over it, `quotaExceeded` (429), and
   Claude isn't called.
3. **Claude:** `CLAUDE_MODEL` (`claude-opus-5-5`), streamed, the instructions in
   the server's system prompt (`FingeringPromptModel`, `VariationPromptModel`), so
   they change without a release of the app. A variation comes back as JSON
   (structured outputs). Refusals fall back to another model on Anthropic's side
   (`fallbacks: "default"`); a refusal that stays is `refused` (422).
4. **What was spent:** the tokens in (cached ones too) and out, thinking
   included, replace the reservation, also when Claude fails.

Usage is kept in Firestore, `token_usage/<account id>_<yyyy-MM>`, through the
service account; `USAGE_STORE=memory` keeps it in memory, to try the server out.

## Run

```bash
dart pub get
dart test
cp example.env .env          # fill it in
set -a; . ./.env; set +a; dart run bin/vaibe_piano_server.dart
```

## Deploy

Only the Dart SDK is needed: no Flutter.

```bash
dart compile exe bin/vaibe_piano_server.dart -o build/vaibe_piano_server
scp build/vaibe_piano_server vps:/opt/vaibe_piano_server/
```

On the VPS, once:
- the settings in `/etc/vaibe_piano_server/env` (as `example.env`), readable
  by the service's user alone, and the service account's JSON where
  `GOOGLE_APPLICATION_CREDENTIALS` says;
- `deploy/vaibe_piano_server.service` in `/etc/systemd/system/`, then
  `systemctl enable --now vaibe_piano_server`;
- HTTPS in front of it (Caddy or nginx): the port is plain HTTP.

The service account needs the "Cloud Datastore User" role. Clients must not
reach `token_usage`: Firestore's rules deny it to everyone, and the service
account isn't bound by them.

## Open

- A reservation whose server dies mid-call stays reserved until the month ends.
- The quota is the same for everyone.
