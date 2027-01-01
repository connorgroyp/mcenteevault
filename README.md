# McEntee transcripts

Searchable transcripts of John McEntee's streams, interviews and TikToks. Each one links to its source video.

- `index.csv` lists every video. `file` is empty until its transcript is added. Dates are US Eastern.
- `kind` is `interview`, `stream`, `tiktok` or `tiktok-other-sound` (set to someone else's audio, so the words may not be his). `telegram_url` is the same video on Telegram, where links can open at a set time.
- `transcripts/` holds one Markdown file per video, named `YYYY-MM-DD-short-title.md`. TikToks are in `transcripts/tiktok/`.
- `transcripts/_template.md` shows the format. Each line has a time, a speaker and the words: `[00:01:02] {McEntee?} Text.` **A question mark means the speaker is a guess**, made by software from the voice. No question mark means a person checked it. `Other` is anyone who isn't named. `Unclear` means the software couldn't tell. `speakers:` at the top of a file says `guessed` or `checked`.

Transcripts may contain errors. Check the linked video before quoting. This is an unofficial project. It is not affiliated with, sponsored by or endorsed by John McEntee.

## Search it with an AI assistant

**[GUIDE.md](GUIDE.md)** explains how to download and use it, with security warnings and disclaimers.

`SKILL.md` turns this folder into a `/mcentee [topic]` command that finds clips with quotes, times and links. Add `-s` for streams, `-t` for TikToks, `-o` for other, and `--from`, `--to` or `--on` for dates. `--full` reads whole transcripts instead of searching for words. `/mcentee -h` shows them all. It runs two small scripts: `search.sh` searches these files, and `check-update.sh` sees whether a newer version is on GitHub. Neither changes anything.
