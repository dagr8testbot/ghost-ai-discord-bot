# Ghost — AI Chat Bot for xJOGx

A Discord bot that talks like Ghost from Call of Duty.

**Text:** it replies **only when someone @mentions it** (or uses the `/ask`
slash command) — it never answers every message.

**Voice:** `/join` brings it into your voice channel. It listens, transcribes
what you say, answers with Gemini, and **speaks the reply out loud** — and
posts the text in chat too, so everyone can read it. `/leave` sends it out.
It never joins uninvited, and it leaves on its own if it's left alone in a
voice channel for 5 minutes.

All of it — text chat, speech-to-text and text-to-speech — runs on one free
Google Gemini API key. No extra accounts, no monthly cost.

## What it does

- **@Ghost hello** → Ghost answers in the channel, in character: terse, dry,
  military, a little dark humour. Replies stay short.
- **/ask question: ...** → same thing as a slash command.
- **/join** → joins the voice channel you're in. Talk to it and it answers
  out loud (deep male voice, "Fenrir"). Voice replies are 1–2 sentences max.
- **/leave** → leaves the voice channel.
- Remembers the last 10 exchanges **per channel**, so it can follow a short
  conversation. Memory is in RAM only — it resets when the bot restarts.
- One request per person per 10 seconds, so nobody can spam it (text or voice).
- Shows the typing indicator while it thinks. If Gemini fails, it says
  "Comms are down. Try again in a bit." If voice transcription fails, it just
  stays quiet instead of talking nonsense.
- A health-check page (`/`) keeps Render's free service awake with UptimeRobot.

## How voice works (under the hood)

- **Listen:** Discord sends voice as Opus packets. The bot decodes them with
  `@discordjs/opus` + `prism-media`, downsamples to 16kHz mono WAV, and sends
  the clip to Gemini 2.0 Flash, which transcribes it. It waits for ~1.2 seconds
  of silence before it decides you're done talking.
- **Think:** the transcript goes through the same Gemini text chat as @mentions,
  with a voice-tuned prompt (short spoken replies only).
- **Speak:** the reply goes to Gemini native TTS (`gemini-2.5-flash-preview-tts`,
  voice **Fenrir**), which returns 24kHz PCM audio. The bot plays it in the
  voice channel via `@discordjs/voice` + ffmpeg.
- **Free-tier limits:** Gemini free tier is 15 requests a minute / 1,500 a day,
  shared across text, transcription and speech. One voice turn uses 3 calls
  (transcribe + reply + speak), so the practical limit is ~500 voice turns a
  day. The TTS model is listed as free of charge — if Google ever removes the
  free TTS quota, the bot keeps posting text replies and just stops speaking.

## Setup — Rafa, do these on your phone

### 1. Discord Developer Portal — create the bot

1. Go to **https://discord.com/developers/applications** and sign in.
2. **New Application** → name it **Ghost** → Create.
3. Left menu → **Bot** → **Reset Token** → copy the token. **This is your
   `DISCORD_TOKEN`. Keep it private — never post it anywhere.**
4. On the same Bot page, scroll to **Privileged Gateway Intents** and turn ON
   **Message Content Intent** (required so the bot can read messages that
   mention it).
5. Left menu → **OAuth2 → URL Generator**. Tick scopes **bot** and
   **applications.commands**. Under Bot Permissions tick **View Channel**,
   **Send Messages**, **Read Message History**, **Connect** and **Speak**
   (Connect + Speak are what let it join voice channels).
6. Copy the generated URL at the bottom, open it, pick the **xJOGx** server
   and authorise. Ghost joins the server.
   - Note: slash commands (`/ask`, `/join`, `/leave`) are registered globally
     and can take up to an hour to show up the first time. @mentions work
     immediately.

### 2. Google AI Studio — free Gemini API key

1. Go to **https://aistudio.google.com** and sign in with Google.
2. Click **Get API key** → **Create API key** (in a new project if asked).
   No credit card needed — Gemini 2.0 Flash has a free tier
   (15 requests a minute, 1,500 a day, which is plenty for a server bot).
   The same key also covers speech-to-text and text-to-speech.
3. Copy the key. **This is your `GEMINI_API_KEY`. Keep it private.**

### 3. GitHub + Render — put the bot online (free)

The bot needs ffmpeg for voice, so it runs from a **Dockerfile** (in this
folder) instead of plain Node.

1. Create a **new public repo** on GitHub (e.g. `ghost-ai-discord-bot`) and
   upload the files from this folder (`package.json`, `index.js`, `Dockerfile`,
   `.env.example`, `.gitignore`, `README.md`). **Do not upload a real `.env` file.**
2. Go to **https://dashboard.render.com** → **New +** → **Web Service** →
   **Build and deploy from a Git repository** → pick the repo.
3. Settings: **Runtime: Docker** (Render finds the Dockerfile itself — leave
   the build/start commands empty), **Instance Type: Free**.
4. Under **Environment Variables**, add:
   - `DISCORD_TOKEN` = the token from step 1
   - `GEMINI_API_KEY` = the key from step 2
   - `TTS_VOICE` = `Fenrir` (optional — that's the default anyway; swap it for
     `Charon` if you want the other deep voice)
5. **Create Web Service.** Render builds the Docker image (takes a few
   minutes the first time) and gives it a URL like
   `https://ghost-ai-discord-bot.onrender.com`. The bot logs in and shows as
   online in Discord. Check Render's **Logs** tab if it doesn't.

### 4. UptimeRobot — keep the free service awake

Render's free service sleeps after ~15 minutes with no traffic, so:

1. Go to **https://uptimerobot.com** and sign in.
2. **Add New Monitor** → type **HTTP(s)** → name it **Ghost bot** → URL is
   your Render URL from step 3 → monitoring interval **5 minutes** → Create.
3. UptimeRobot pings the bot every 5 minutes and it stays awake.

## Test it

- Text: in any channel, type **@Ghost what is the best MW4 loadout?** — it
  should start typing and answer. Or use **/ask**.
- Voice: join a voice channel, type **/join**, then just talk. Ghost answers
  out loud and posts the text in chat. **/leave** when you're done.

## Running it locally (optional)

Needs ffmpeg installed on your machine for voice (text-only works without it).

```bash
cp .env.example .env   # then fill in DISCORD_TOKEN and GEMINI_API_KEY
npm install
node index.js
```

## Files

| File | What it is |
|---|---|
| `index.js` | The whole bot: Discord client, Gemini chat/STT/TTS, voice, memory, rate limit |
| `package.json` | Dependencies (`discord.js`, `@discordjs/voice`, `prism-media`, `@discordjs/opus`, `dotenv`) |
| `Dockerfile` | Node 20 + ffmpeg image for Render |
| `.env.example` | Template for the keys (Discord token, Gemini key, TTS voice) |
| `.gitignore` | Keeps `node_modules/` and `.env` out of git |
| `README.md` | This file |

## Changing the model or voice

- Text + transcription model: `GEMINI_MODEL` in `index.js`
  (`gemini-2.0-flash`, free tier).
- Speech model: `GEMINI_TTS_MODEL` in `index.js`
  (`gemini-2.5-flash-preview-tts`, free tier).
- Voice: `TTS_VOICE` env var (default `Fenrir`, deep male; `Charon` is the
  other deep option). If Google retires a model one day, swap that one string
  for whatever the current free model is.
