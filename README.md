# Browser Notes

A macOS menu bar app that lets you attach notes to any web page in any browser. Notes appear automatically when you revisit a page, and you can browse, filter, and edit all your notes from a single keyboard shortcut.

## Requirements

- macOS 14 (Sonoma) or later

## Installation

Two formats on every release — both signed and notarised, pick whichever suits:

- **[Installer (`.pkg`)](https://github.com/PerpetualBeta/BrowserNotes/releases/latest/download/BrowserNotes.pkg)** — recommended for first-time installs. Double-click to run; macOS Installer places the app in `/Applications` without quarantine or App Translocation.
- **[Download (`.zip`)](https://github.com/PerpetualBeta/BrowserNotes/releases/latest)** — unzip and drag `BrowserNotes.app` to your Applications folder.

Or install it with [Homebrew](https://brew.sh):

```sh
brew install --cask perpetualbeta/jorvik/browsernotes
```

After installation:

1. Launch Browser Notes — a globe icon appears in the menu bar
2. Grant the Accessibility permission. Below macOS 27.3 the system prompt appears; on macOS 27.3 and later macOS shows no prompt, so follow the explainer behind **Grant Access** in Settings

## How It Works

Browser Notes reads the current URL from your browser's address bar using the macOS Accessibility API. There is no browser extension and no JavaScript injection, so it works with any browser that exposes a standard address bar. When you open a note from the Notes Browser, Browser Notes tells the browser window that is in front to load that address in its current tab.

Notes are stored locally in a SQLite database and never leave your machine. Browser Notes makes two kinds of network request:

- **Site icons.** The Notes Browser shows each site's icon. To fetch it, Browser Notes sends only the site's name, never the page address: it asks the site itself first, then DuckDuckGo's icon service, and caches the answer so each site is asked once.
- **Updates.** Once a day, Sparkle checks jorviksoftware.cc for a new version. It sends no system profile.

### Adding a Note

Press `control` `option` `shift` `command` `N` (Hyper-N) while a browser is in focus to open the Add Note panel. Where the page has a usable title, the note is pre-filled with it — press Return to save it as-is, append to it, or select-all and type to replace it. Use `#hashtags` to categorise, and press Return to save.

### Page Notes HUD

When you navigate to a page that has notes, a floating HUD appears showing all notes for that URL. Each note displays its text, hashtag pills, and a relative timestamp. Click the pencil icon on any note to edit it.

The HUD:
- Appears automatically on pages with notes
- Dismisses when you switch to a page without notes, open a new tab, or leave the browser
- Re-appears when you return to the browser
- Stays put when you interact with it (resize, edit)
- Grows downward when new notes are added

### Notes Browser

Press `control` `option` `shift` `command` `H` (Hyper-H) to open the Notes Browser — a searchable list of all your notes across all pages. The panel sizes to 80% of the active browser window each time it opens, so it scales with whatever you're working in. Each row shows the site's favicon, the note text, the URL, a relative timestamp, and the note's hashtag pills. Type to filter by note text, URL, or hashtag. Navigate with arrow keys and press Return to open the page in your current browser.

Favicons are fetched on first sight via a three-tier resolver (the site's own `/favicon.ico`, then a parse of `<link rel="icon">` from the page's HTML, then a fallback through DuckDuckGo's icon service) and cached locally under Application Support — so subsequent opens are offline-fast.

| Key | Action |
|-----|--------|
| `up` / `down` | Navigate notes |
| `return` | Open page in browser |
| `esc` | Dismiss |
| **Type** | Filter notes |

### Editing Notes

Click the pencil icon on any note in the Page Notes HUD to open it for editing. The original timestamp is preserved.

### Hashtags

Include `#hashtags` in your notes to categorise them. Tags render as bold, uppercase, colour-coded pills in both the Page Notes HUD and the Notes Browser. The colour is derived from the tag itself (FNV-1a hash of the normalised tag to an HSL hue), so `#work` is the same colour wherever it appears, and the text colour inside each pill is picked by WCAG luminance for legibility against the fill. Hashtags are also searchable in the Notes Browser.

### Supported Browsers

Safari, Chrome, Edge, Firefox, Arc, Brave, Opera, Vivaldi, Orion, Chromium, Zen, SigmaOS, Waterfox, LibreWolf, Mullvad Browser, and Tor Browser.

## Settings

Right-click the globe icon and choose **Settings...** to configure:

- **Notes Browser hotkey** — customise the global hotkey (default: `control` `option` `shift` `command` `H`)
- **Add Note hotkey** — customise the global hotkey (default: `control` `option` `shift` `command` `N`)

Either hotkey can be cleared as well as changed. A cleared hotkey turns that feature off: nothing is bound, so nothing is intercepted, and it stops appearing in ShortcutHUD's list.
- **Accessibility permission** — status display and grant button
- **Show icon in menu bar** — hide the menu-bar globe icon while Browser Notes keeps running; it remains reachable via its keyboard shortcuts. Your choice persists across launches, including login auto-start. *Shown only on macOS 14–15 — on macOS 26 (Tahoe) and later, use System Settings → Menu Bar, which provides this natively.*
- **Menu bar icon pill** — optional grey background for stronger contrast on busy or wallpaper-tinted menu bars (off by default)
- **Launch at Login** — start automatically when you log in

If you've hidden the menu-bar icon and want it back, simply re-open Browser Notes from your Applications folder — it reappears immediately.

Auto-updates are handled by Sparkle. Use the **Check for Updates…** entry in the right-click menu to check on demand; Sparkle's prompt offers an "Automatically download and install updates in the future" checkbox the first time an update is available.

## Permissions

- **Accessibility** — required to read browser URLs and detect keyboard shortcuts. Below macOS 27.3 the system prompt appears on first use. On macOS 27.3 and later there is no system prompt: **Grant Access** in Settings explains the flow, which is to add Browser Notes under **+ → Recently Requested** and choose **Override System Protections**. A grant of **Choose Apps** does not work and shows as **Limited**.
- **Automation** (Safari, Chrome and other Chromium browsers): Browser Notes opens the page of a note that you choose in the Notes Browser by telling the browser to load it in the current tab. macOS asks once for each browser.

## Architecture

| Component | Purpose |
|-----------|---------|
| `BrowserNotesEngine.swift` | CGEvent tap for hotkeys, URL polling, HUD lifecycle |
| `AccessibilityReader.swift` | Reads browser URL bar via AX tree traversal |
| `AddNoteHUD.swift` | Vibrancy glass panel for adding and editing notes |
| `PageHighlightsHUD.swift` | Auto-appearing HUD with note cards, pills, edit buttons |
| `HighlightHUDPanel.swift` | Notes Browser with filter, table view, delete, navigate |
| `BrowserNavigation.swift` | Loads a URL in the current tab of the browser process that is in front |
| `Log.swift` | Optional debug log, off by default |
| `HighlightStore.swift` | Thread-safe SQLite store with URL normalisation and caching |
| `HighlightModels.swift` | `SavedNote` model with computed hashtag extraction |
| `FaviconCache.swift` | Three-tier favicon resolver + in-memory and disk cache |
| `HashtagPill.swift` | Deterministic per-tag colour + shared pill renderer |
| `SharedTypes.swift` | Browser bundle IDs, HUD panel delegate |

## Data Storage

Notes are stored in `~/Library/Application Support/BrowserNotes/notes.db`. URLs are normalised (fragments stripped, trailing slashes cleaned) so notes survive minor URL variations. Favicons are cached as PNGs under the same Application Support folder, in a `favicons/` subdirectory — one file per host, plus a zero-byte sentinel for hosts that didn't resolve so the network isn't re-hit on every open.

## Troubleshooting

- **A note's page does not open.** Make sure that Browser Notes is allowed to control the browser, in System Settings > Privacy & Security > Automation. Browser Notes sends the command to the browser window that is in front. Before 2.2.11 it sent the command to the app by name. If a second copy of Safari was running for automation (Safari's WebDriver starts one), the command went to that copy, and nothing happened.
- **Debug log.** To write a log to `~/Library/Logs/Browser Notes/browsernotes.log`, use `defaults write cc.jorviksoftware.BrowserNotes debugLogging -bool YES`. Each line records the browser, its process and the host of the address. The log does not record the full address. The log is off by default. To turn it off again, use `defaults delete cc.jorviksoftware.BrowserNotes debugLogging`. At 4 MB, Browser Notes moves the log to `browsernotes.log.1` and starts a new one. Thus the two files never use more than 8 MB. To change the limit, use `defaults write cc.jorviksoftware.BrowserNotes debugLogMaxBytes -int <bytes>`.

## Building from Source

Browser Notes uses Swift Package Manager. No Xcode project is required.

The build is driven by the shared [`release.mk`](https://github.com/PerpetualBeta/jorvik-release) Make include, so `jorvik-release` has to be checked out **beside this repo** — the Makefile looks for it at `../jorvik-release/`. macOS ships GNU Make 3.81 as `make`, which is too old, so `gmake` comes from [Homebrew](https://brew.sh).

```bash
brew install make   # GNU Make 4+, if you do not already have gmake
git clone https://github.com/PerpetualBeta/jorvik-release.git
git clone https://github.com/PerpetualBeta/BrowserNotes.git
cd BrowserNotes
gmake build
open .build/BrowserNotes.app
```

---

Browser Notes is provided by [Jorvik Software](https://jorviksoftware.cc/). If you find it useful, consider [buying me a coffee](https://jorviksoftware.cc/donate).
