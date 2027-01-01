# Catchword

Find, read and resume your coding agent sessions from one Mac window: Claude Code, Codex, OpenCode, Factory Droid, Pi, Command Code and Grok (with Cursor's agent, now the same program). Sessions in which nothing was ever said are left out. Everything stays on your Mac.

In old books, the catchword is the word printed at the foot of a page so the reader can pick up where the next one begins.

![Catchword](docs/main-window.png)

## Build

```sh
packaging/build-app.sh          # builds ad-hoc signed dist/Catchword.app for local use
open dist/Catchword.app
```

For a distributable release (portable Apple Silicon build, hardened Developer ID signing, `.dmg` and SHA-256 checksum):

```sh
packaging/release.sh
NOTARY_PROFILE=catchword-notary packaging/release.sh   # also notarize, staple, and assess
```

While working on it:

```sh
blood check
blood test
blood build -o catchword && ./catchword
```

Requires macOS 15.0 or later on Apple Silicon (and Blood 0.0.28+ to build from source). Resuming sessions requires Ghostty in `/Applications`.

## Architecture & Performance

- **Zero-poll event-driven UI:** No background polling timers. Four worker lanes (`scanner_worker`, `transcript_worker`, `search_worker`, `action_worker`) communicate over `std.sync.Channel` and wake the UI via a non-blocking Unix socket pair registered with `Shell.fd`.
- **Bounded memory footprint:** Pool width is capped (`BLOOD_THREADS=4`), provider scan concurrency is bounded (`scope(max_concurrency = 2)`), Metal drawables are capped to 2 frames and released after 150 ms idle, and clock redraws pause while the window is hidden.
- **Virtualized lists (`ui.VList` + `v.list`):** Both the session sidebar and the chat transcript are virtualized with measured height feedback (`VList.measured`), hoisted per-frame styles, indexed keys (`v.col_ix`), and paint-only hover states.
- **SQLite WAL catalog + streaming incremental scan:** Catalog metadata, provider watermarks, index stamps, and FTS5 transcript documents live in `~/Library/Application Support/Catchword/search.sqlite` (`WAL`, `synchronous = NORMAL`, 2 MiB cache, prepared streaming reads/writes, `sqlite3_db_release_memory`). Uses the SQLite shipped with macOS, keeping the app bundle at ~2.0 MB (1.8 MB binary).
- **Bounded transcripts:** Large JSONL logs use bounded tail reads (up to 8 MiB widening limit), strip injected XML wrapper boilerplate (`<t3_code_instructions>`, `<system-reminder>`, `<environment_context>`, `<user_request>`), group consecutive tool calls into collapsed disclosure bars, and parse markdown headings, bullets, tables, and fenced code blocks off-frame.
- **Fast search & snippets:** Debounced FTS5 search streams rows via `Database.each_row` and builds local UTF-8 snippets without materializing full transcript bodies in memory.

## UI & Shortcuts

- **Two panes:** a 296 pt sidebar (search, tool filter, sessions grouped by date) and the transcript. Session details open in a popover under the info button (`⌘I`).
- **Transcript:** your messages sit in a bubble on the right and replies are plain text. Inline code, emphasis, links, lists, tables and code blocks are rendered. Tool calls collapse to one line.
- **Logos:** each tool's own SVG from a first-party source, kept unmodified in `assets/logos/` with origins and checksums in `assets/logos/SOURCES.md`.
- **Tokens:** colors, type sizes and shared controls live in `ui_theme.blood`.
- **Keyboard shortcuts:** `↑`/`↓` navigate sessions · `⌘I` show session info · `⌘R` refresh · `⌘↩` resume in Ghostty tab · `⇧⌘↩` resume in new window · `⇧⌘C` copy resume command · `Esc` close a popover or clear search.

## Package layout

| File | Responsibility |
| --- | --- |
| `main.blood` | Window, `Shell.fd` wakeup loop, GPU logo upload, `VList.measured` feedback, 4-worker lifecycle |
| `models.blood` | Provider enums, `AgentSession`, `ChatBlock`, `ToolEntry`, `ChatItem`, `TranscriptResult` |
| `idle_frames.blood` | Metal drawable cap, idle framebuffer release, occlusion check, `Cocoa` FFI |
| `logos.blood` | The seven vendor SVGs from `assets/logos/`, rendered once and uploaded as textures |
| `providers.blood` | Parallel incremental 7-provider scanner (`max_concurrency = 2`) with bounded head reads |
| `transcripts.blood` | Bounded tail-read parsers, XML stripping, tool-call grouping, markdown/code block structuring |
| `search.blood` | SQLite WAL catalog/watermarks/stamps/FTS5 store, streaming queries, UTF-8 snippet windowing |
| `sqlite.blood` | Small layer over the SQLite in macOS; reads other tools' databases without leaving files beside them |
| `worker.blood` | Event-driven 4-lane workers (`scanner`, `transcript`, `search`, `action`) + wakeup pipe |
| `app_logic.blood` | Session filtering, sorting, row formatting, and search snippet helpers |
| `app_state.blood` | `Msg`, `AppState`, sidebar & chat `VList` management, tool expansion, drawer/menu/toast state |
| `ui_view.blood` | Root view, keyboard shortcuts, overlay order |
| `ui_theme.blood` | Colors, type, metrics, logo and icon button |
| `ui_sidebar.blood` | Search, tool filter, date groups, session rows, notices |
| `ui_header.blood` | Session title, Resume, info popover, actions menu, toasts |
| `ui_chat.blood` | Transcript: messages, code, tool calls, notes |
| `ui_rich.blood`, `ui_table.blood` | Inline markdown and tables |
| `ghostty.blood` | Ghostty detection, AppleScript launch, Finder reveal, clipboard copy |
| `titles.blood` | Session titles: stored names first, then the first thing the person typed |
| `links.blood` | Which links can be followed, and how |
| `packaging/` | App icon, `Info.plist`, local bundle script (`build-app.sh`), and release DMG script (`release.sh`) |
| `util.blood` | Bounded file I/O, fast UTF-8/text cleaners, XML stripping, non-cloning JSON helpers, timestamps |
| `logic_tests.blood` | Unit tests across logic, search, SQLite v2, and Ghostty helpers |
