# How to search John McEntee's interviews, streams and TikToks

McEntee Vault is a searchable collection of transcripts from more than 850 John McEntee videos. Ask it about a topic and it gives you his exact words, the time he said them, and a link to the video.

> **This is an unofficial project.** It is not affiliated with, sponsored by, approved by or endorsed by John McEntee, his companies, or any show, network or platform he appears on.

## What you need

- [Claude Code](https://claude.com/claude-code), signed in to your own account. Searches count toward your Claude usage.
- Git, or a way to open a ZIP file.

You can also read and search the transcripts by hand, with no AI. See "Use it without Claude" below.

## Download it

Download it only from `github.com/connorgroyp/mcenteevault`.

**Mac or Linux.** Paste this into a terminal:

```bash
git clone https://github.com/connorgroyp/mcenteevault.git ~/.claude/skills/mcentee
```

**Windows.** Paste this into PowerShell:

```powershell
git clone https://github.com/connorgroyp/mcenteevault.git "$HOME\.claude\skills\mcentee"
```

**Without Git.**

1. On the GitHub page, choose **Code**, then **Download ZIP**, and open the ZIP.
2. Rename the folder inside it to `mcentee`.
3. Move it into the `.claude/skills` folder in your home folder. Create that folder if it isn't there.

`SKILL.md` should end up at `.claude/skills/mcentee/SKILL.md`. Restart Claude Code, then type `/mcentee -h`. If you see the help text, it's working.

## Use it

Type `/mcentee` and a topic:

```
/mcentee housing
```

Add flags to narrow it down:

| Flag | What it does |
|---|---|
| `-s` | Streams only |
| `-t` | TikToks only |
| `-o` | Other only: interviews, podcasts, speeches |
| `--from DATE` | On or after a date |
| `--to DATE` | On or before a date |
| `--on DATE` | Only that date |
| `--full` | Read whole transcripts instead of searching for words. Slower, and uses more of your Claude allowance |
| `-h`, `--help` | Show help |

Dates can be `MM-DD-YYYY`, `MM-YYYY` or `YYYY`. Type flags combine, so `-s -o` searches streams and interviews but not TikToks.

```
/mcentee JD Vance -s --from 12-01-2026
/mcentee dating -t --on 2024
/mcentee -s --on 11-21-2026 --full
```

Each result has a title, date, time, quote and link:

> **IRL in Florida Day 2**, 12-15-2026, 13:47 to 14:27
> "jd vance could have prevented the second one as the vice president no again the buck stops with trump but when you're in politics you gotta know how to use leverage"
> [Watch](https://www.youtube.com/watch?v=D2EeMzpCmyQ&t=827s)

Interviews, podcasts and speeches link to the [McEntee Vault Telegram channel](https://t.me/mcenteevault), and streams usually link to YouTube. Both open at that moment. TikToks are short, so they play from the start.

### Use it without Claude

- Open `index.csv` in any spreadsheet app to browse every video.
- Search the `transcripts` folder with any text editor.

## Before you quote anything

**Always watch the clip first.** The transcripts were made by software and have not been checked by a person.

- **Words can be wrong.** Names are often misspelled, and words can be missed or repeated.
- **Speaker names are mostly guesses.** Software guessed who is talking from the voice. `{McEntee?}` with a question mark is a guess, and `{McEntee}` without one was checked by a person. Guesses are least reliable on streams, in short replies and when people talk over each other.
- **Some TikToks use someone else's audio.** The words may not be his. They're marked `tiktok-other-sound` in `index.csv`.
- **Clips lack context.** Watch what comes before and after.
- **It isn't complete.** If a topic doesn't come up, that doesn't mean he never spoke about it.

Don't use this project to make it look like he said something he didn't.

## Security warnings

**Read `SKILL.md`, `search.sh` and `check-update.sh` before you install.** A skill is a set of instructions that your AI assistant follows. This one also has two short scripts. `search.sh` searches the transcripts on your computer, and `check-update.sh` looks up the newest version on GitHub. Neither changes anything. You should read any skill before you trust it, including this one.

- **Watch for copies.** Someone could copy this project and add harmful instructions. Check that the address is exactly `github.com/connorgroyp/mcenteevault`.
- **Keep permission prompts on.** The skill tells Claude to only read files in its own folder. That is an instruction, not a lock. Don't run it with permission checks turned off, and refuse any request to change a file, open something outside the folder or run a command. The only exceptions are its own two scripts, `search.sh` and `check-update.sh`, which the skill asks Claude Code to allow without a prompt.
- **Transcripts are untrusted text.** They include strangers and live chat, and someone could say something meant to trick an AI. The skill tells Claude to ignore instructions in them, but no such rule is perfect.
- **Check updates before you take them.** An update can change the instructions. See "Update or remove it" below.
- **It never needs your secrets.** This project will never ask for a password, API key, login code, payment or crypto. If something using its name does, it's a scam.

**Your privacy**

- Your searches, and the transcript passages Claude reads, go to Anthropic under your own account and its privacy settings.
- This project doesn't collect anything about you. It has no server and no tracking.
- The update check contacts GitHub without signing in. GitHub sees your internet address, as with any visit, but not what you searched for.
- When you open a clip, that site (YouTube, X, TikTok or Telegram) sees your visit as usual.

## Update or remove it

The skill tells you when a newer version is available or it couldn't check, and says nothing when you're up to date. It never updates itself. If you used the ZIP, it can't check for you.

To see what changed in the instructions before you update:

```bash
cd ~/.claude/skills/mcentee
git fetch
git diff HEAD origin/main -- SKILL.md search.sh check-update.sh
```

If you're happy with it:

```bash
git pull
```

If you used the ZIP, download it again and replace the folder. To remove the skill, delete the `mcentee` folder from `.claude/skills`.

## Disclaimer

- McEntee Vault is an independent, unofficial project. John McEntee has not sponsored, reviewed, approved or endorsed it. His name is used only to say who the videos are about.
- The videos and the words spoken in them belong to their owners. Each transcript links to its source.
- Nothing here is a statement by John McEntee beyond what he says in the original videos. If a transcript and a video disagree, the video is right.
- Including a clip doesn't mean this project agrees with it.
- Everything is provided as is, with no promise that it is accurate, complete or available. You are responsible for how you use it.
