# Catchword

Find, read and resume your coding agent sessions from one Mac window: Claude Code, Codex, OpenCode, Factory Droid, Pi, Command Code and Grok (with Cursor's agent, now the same program). Sessions in which nothing was ever said are left out. Everything stays on your Mac.

In old books, the catchword is the word printed at the foot of a page so the reader can pick up where the next one begins.

![Catchword](docs/main-window.png)

## Build

```sh
packaging/build-app.sh          # builds dist/Catchword.app
open dist/Catchword.app
```

While working on it:

```sh
blood check
blood test
blood build -o catchword && ./catchword
```

Needs an Apple Silicon Mac and Blood 0.0.28 or later. Resuming needs Ghostty in `/Applications`.

## Architecture & Performance

- **Zero-poll event-driven UI (`0.0%` idle CPU):** No polling timers. Four independent worker lanes (`scanner_worker`, `transcript_worker`, `search_worker`, `action_worker`) communicate over `std.sync.Channel` and wake the UI instantaneously via a non-blocking Unix socket pair registered with `Shell.fd`.
- **Fenwick-tree virtualized lists (`ui.VList` + `v.list`):** Both the session sidebar (1,250+ sessions) and the document-style chat transcript are virtualized with measured height feedback (`VList.measured`), hoisted per-frame styles, indexed keys (`v.col_ix`), and Paint-only hover states.
- **SQLite WAL catalog + incremental scanning:** Catalog metadata, provider watermarks, index stamps, and FTS5 transcript documents live in `~/Library/Application Support/Catchword/search.sqlite` (`WAL`, `synchronous = NORMAL`, 16 MiB cache, prepared statements). It uses the SQLite that is part of macOS, which keeps the app at about 2 MB.
  - Startup opens the window immediately and loads the SQLite catalog asynchronously (~18 ms).
  - Parallel 7-provider incremental scanning (`scope { fork { ... } }`) uses depth-pruned directory walks, bounded head reads (`Fs.read_at`), and `(mtime_ns, size)` / DB+WAL watermark checks — warm refreshes finish in ~17 ms with zero reads on unchanged files.
- **Instant transcripts & 32-entry LRU cache:** Large JSONL files (including 600 MB+ Claude sessions) use bounded tail reads (`read_file_tail_lines`, ~7 ms), strip injected XML wrapper boilerplate (`<t3_code_instructions>`, `<system-reminder>`, `<environment_context>`, `<user_request>`), group consecutive tool calls into collapsed disclosure bars, and pre-parse markdown headings, bullets, and fenced code blocks off the UI thread.
- **Sub-millisecond search & O(1) snippets:** Precomputed lowercased haystacks + `Map` index filter 1,250+ sessions in ~0.2 ms per keystroke; debounced FTS5 search + local UTF-8 windowing returns 80 ranked snippets in ~12 ms.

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
| `models.blood` | Provider enums, `AgentSession`, `SessionDisplay`, `ChatBlock`, `ToolEntry`, `ChatItem`, `TranscriptResult` |
| `logos.blood` | The seven vendor SVGs from `assets/logos/`, rendered once and uploaded as textures |
| `providers.blood` | Parallel incremental 7-provider scanner with bounded head reads & depth-pruned walks |
| `transcripts.blood` | Bounded tail-read parsers, XML stripping, tool-call grouping, markdown/code block structuring |
| `search.blood` | SQLite WAL v2 catalog/watermarks/stamps/FTS5 store, persistent handles, O(1) snippet windowing |
| `sqlite.blood` | Small layer over the SQLite in macOS; reads other tools' databases without leaving files beside them |
| `worker.blood` | Event-driven 4-lane workers (`scanner`, `transcript` + 32-entry LRU, `search`, `action`) + wakeup pipe |
| `app_logic.blood` | Precomputed `SessionDisplay` builders, O(1) ID map, zero-alloc fast filtering |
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
| `packaging/` | App icon, `Info.plist` and the bundle script |
| `util.blood` | Bounded file I/O, fast UTF-8/text cleaners, XML stripping, non-cloning JSON helpers, timestamps |
| `logic_tests.blood` | Unit tests across logic, search, SQLite v2, and Ghostty helpers |
