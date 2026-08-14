# Claude Dancer

A pixel-art Claude who dances on your Windows desktop, in the spirit of the
old desktop-dancer / Shimeji / eSheep toys. She sits on top of your windows,
can be dragged anywhere, mutters things at you, and — if you want — reflects
what a Claude session is currently doing.

Nothing to install. She runs on the PowerShell that already ships with
Windows 10 and 11.

---

## Start her

Double-click **`Start-ClaudeDancer.vbs`**. That's it — no console window.

If Windows SmartScreen complains about the `.vbs`, use
**`Start-ClaudeDancer.bat`** instead (a console flashes for a second and then
disappears), or run this from PowerShell:

```powershell
powershell -ExecutionPolicy Bypass -File .\ClaudeDancer.ps1
```

Run **`Add-To-Startup.cmd`** once if you want her back on every login.

## Play with her

| Action | What happens |
| --- | --- |
| Left-drag | Move her. Her position is remembered. |
| Double-click | She stops what she's doing and cheers for you. |
| Right-click | Menu: mood, size (3x–10x), chatter on/off, always-on-top, snap to bottom-right, quit. |
| Tray icon (the orange spark) | Double-click to hide/show her. Right-click for the same menu. |

Everything she keeps lives in `%USERPROFILE%\.claude-dancer\` —
`config.json` (size + position), `lines.txt` (her chatter), `status.txt`
(her current mood).

## Make her say your own lines

Edit `%USERPROFILE%\.claude-dancer\lines.txt` — one line per thing she might
say, `#` for comments. Right-click → *Open her folder* takes you there.
Restart her to pick up changes.

---

## Wire her to a Claude session

She watches a single file: `%USERPROFILE%\.claude-dancer\status.txt`.
Write to it and she reacts within a second.

The format is one line:

```
state|message
```

The message is optional — she'll pop a speech bubble for 12 seconds if you
give her one. Known states:

| State | She does |
| --- | --- |
| `idle` | Gentle sway |
| `dance` | Normal dance loop |
| `party` | Same, much faster |
| `think` / `working` / `busy` | Hand on chin, toe tapping |
| `cheer` / `done` | Jumps and celebrates for 10s, then goes back |
| `sleep` / `away` | Slumps, eyes closed |

If the first word isn't a known state, the whole line just becomes a speech
bubble — so `status.txt` containing `pull request is green` works too.

### From a Claude Cowork session running on this machine

Paste something like this into the chat:

> Whenever you start a long step, run this in PowerShell:
> `'working|<short description>' | Set-Content "$env:USERPROFILE\.claude-dancer\status.txt"`
> and when you finish the whole task run:
> `'done|<what you finished>' | Set-Content "$env:USERPROFILE\.claude-dancer\status.txt"`

Note this only works when the task is running **on your computer** rather than
in the cloud — in the Claude desktop app that's the "Run this task" picker at
the top right when you start a task, or Settings → Cowork → *Run new tasks in
the cloud*. A cloud session can't reach your `%USERPROFILE%`.

### From anywhere else

`claude-status.cmd` is a one-liner wrapper — drop it somewhere on your PATH:

```bat
claude-status working "crunching the numbers"
claude-status done "spreadsheet is on your desktop"
claude-status party
```

Or from PowerShell / a build script / Task Scheduler:

```powershell
'done|tests passed' | Set-Content "$env:USERPROFILE\.claude-dancer\status.txt"
```

---

## Under the hood

Everything is in `ClaudeDancer.ps1` — one self-contained file, no assets. The
sprites are stored as text: each frame is a 25×30 grid of characters, one
character per pixel, mapped to a palette at the top of the script. If you want
to redraw her, edit those strings. `/` separates rows, `.` is transparent.

Transparency uses the WinForms `TransparencyKey` trick (magenta = see-through),
which also means clicks land on her and pass straight through everywhere else.

## If something goes wrong

- **Nothing appears** — run the `.ps1` directly from a PowerShell window to see
  the error.
- **`running scripts is disabled on this system`** — that's execution policy.
  The launchers already pass `-ExecutionPolicy Bypass`; if you're running the
  `.ps1` by hand, add that flag.
- **She's stuck behind a full-screen app** — that's Windows, not her. Alt-tab
  out, or turn off *Always on top* and back on.
- **Magenta box around her** — some remote-desktop and screen-mirroring setups
  break `TransparencyKey`. There's no fix from her side.
- **To kill her** — right-click → *Quit*, or `Stop-Process -Name powershell`.

---

MIT licensed. She is a toy; treat her accordingly.
