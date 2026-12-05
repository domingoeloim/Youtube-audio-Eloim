# Graph Report - Youtube-audio-Eloim  (2026-12-05)

## Corpus Check
- 7 files · ~4,568 words
- Verdict: corpus is large enough that graph structure adds value.
- Unclassified: 11 file(s) not represented in the graph (top: .qml 6, (none) 2, .jsonc 2)

## Summary
- 135 nodes · 267 edges · 11 communities (7 shown, 4 thin omitted)
- Extraction: 98% EXTRACTED · 2% INFERRED · 0% AMBIGUOUS · INFERRED: 5 edges (avg confidence: 0.85)
- Token cost: 0 input · 0 output

## Graph Freshness
- Built from commit: `7adbfc9b`
- Run `git rev-parse HEAD` and compare to check if the graph is stale.
- Run `graphify update .` after code changes (no API cost).

## Community Hubs (Navigation)
- index.py
- ipc
- manifest.json
- steps
- PlayerControlTests
- media_url
- download
- install.sh
- Palette.js
- is_youtube_url

## God Nodes (most connected - your core abstractions)
1. `PlayerError` - 18 edges
2. `ipc()` - 18 edges
3. `switch_to_pip()` - 16 edges
4. `download()` - 15 edges
5. `start_player()` - 14 edges
6. `status()` - 14 edges
7. `main()` - 10 edges
8. `socket_path()` - 9 edges
9. `play()` - 9 edges
10. `PlayerControlTests` - 9 edges

## Surprising Connections (you probably didn't know these)
- `choose_query()` --calls--> `PlayerError`  [EXTRACTED]
  index.py → index.py  _Bridges community 1 → community 6_
- `media_url()` --calls--> `PlayerError`  [EXTRACTED]
  index.py → index.py  _Bridges community 1 → community 5_
- `status()` --calls--> `PlayerError`  [EXTRACTED]
  index.py → index.py  _Bridges community 1 → community 0_
- `download()` --calls--> `is_youtube_url()`  [EXTRACTED]
  index.py → index.py  _Bridges community 10 → community 6_
- `switch_to_pip()` --calls--> `is_youtube_url()`  [EXTRACTED]
  index.py → index.py  _Bridges community 10 → community 1_

## Import Cycles
- None detected.

## Communities (11 total, 4 thin omitted)

### Community 0 - "index.py"
Cohesion: 0.11
Nodes (10): build_parser(), format_seconds(), _optional_property(), _optional_seconds(), pip_button(), status(), stopped_status(), video_id_from_url() (+2 more)

### Community 1 - "ipc"
Cohesion: 0.29
Nodes (15): get_property(), ipc(), log_path(), main(), play(), _playback_position(), PlayerError, _read_response() (+7 more)

### Community 2 - "manifest.json"
Cohesion: 0.12
Nodes (15): author, barWidget, allowMultiple, category, defaultSection, description, displayName, description (+7 more)

### Community 3 - "steps"
Cohesion: 0.14
Nodes (13): jobs, python, name, on, pull_request, push, runs-on, steps (+5 more)

### Community 4 - "PlayerControlTests"
Cohesion: 0.16
Nodes (3): PlayerControlTests, ipc_response(), start_pip_player()

### Community 6 - "download"
Cohesion: 0.18
Nodes (7): choose_query(), download(), download_arguments(), download_directory(), _last_line(), _tail_text(), DownloadTests

### Community 9 - "Palette.js"
Cohesion: 0.33
Nodes (11): accentInk(), asColor(), channel(), highlight(), insetSurface(), isDark(), luminance(), mix() (+3 more)

## Knowledge Gaps
- **4 thin communities (<3 nodes) omitted from report** — run `graphify query` to explore isolated nodes.

## Suggested Questions
_Questions this graph is uniquely positioned to answer:_

- **Why does `switch_to_pip()` connect `ipc` to `index.py`, `is_youtube_url`, `PlayerControlTests`?**
  _High betweenness centrality (0.054) - this node is a cross-community bridge._
- **Should `index.py` be split into smaller, more focused modules?**
  _Cohesion score 0.1053763440860215 - nodes in this community are weakly interconnected._
- **Why does `download()` connect `download` to `index.py`, `ipc`, `is_youtube_url`?**
  _High betweenness centrality (0.039) - this node is a cross-community bridge._
- **Should `manifest.json` be split into smaller, more focused modules?**
  _Cohesion score 0.125 - nodes in this community are weakly interconnected._
- **Why does `PlayerError` connect `ipc` to `index.py`, `media_url`, `download`?**
  _High betweenness centrality (0.039) - this node is a cross-community bridge._
- **Should `steps` be split into smaller, more focused modules?**
  _Cohesion score 0.14285714285714285 - nodes in this community are weakly interconnected._