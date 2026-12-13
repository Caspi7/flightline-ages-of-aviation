# Ages of Aviation: Chronological Aircraft Unlocks (v1.0.0) — Flightline: Airline Sim Mod

Adds chronological, year-by-year aircraft unlocks for all 249 built-in Flightline aircraft based on Flightline's native in-game year system (`game.year()`), without adding any new aircraft models.

> [!NOTE]
> Because this is a gameplay mod (`catalog`, `scripts`, `ui`), Steam achievements are disabled for saves using it (standard Flightline rule).

## Key Features

- **Chronological Unlock Schedule**: Covers all 249 built-in aircraft from classic 1930s propliners through modern airliners and near-future concepts (~2030).
- **Flexible Campaign Paces (`timeline_pace`)**: Choose from 4 paces:
  - `arcade`: ~15 game years
  - `casual`: ~30 game years (default)
  - `standard`: ~50 game years
  - `realistic`: 1:1 real-world years
- **Starting Eras (`starting_era`)**: Pick your starting point:
  - `1935`: Dawn of Aviation
  - `1950`: Classic Propliner Era (default)
  - `1958`: Dawn of the Jet Age
  - `1980`: Modern Classics
- **Optional Production Retirement (`enable_retirement`)**: Default `OFF`. When enabled, retires outdated aircraft from new factory orders while keeping existing fleets flying and never leaving an already-unlocked market segment empty.
- **In-Game Newspaper Announcements (`post_news`)**: Default `ON`. Smartly grouped milestone announcements that stay within Flightline's 5 stories/week limit.
- **Interactive Mod Panel**: Access the **Ages of Aviation — Timeline** panel in-game to view current simulated era, unlock progress bar, and filterable Upcoming / Active / Retired aircraft tables.
- **Sandbox Unlock Toggle**: Emergency/sandbox `unlock_all` toggle that can be flipped live in-world at any time.
- **Full Compatibility**: Automatically respects `Real-World Aircraft & Manufacturer Names` and leaves unknown third-party custom aircraft untouched.

## Installation

### Steam Workshop

1. Subscribe to **Ages of Aviation: Chronological Aircraft Unlocks** in the Flightline: Airline Sim Steam Workshop.
2. Launch the game, open **Mods**, click **Rescan**, and activate the mod.

### Manual Local Installation

1. Copy the mod folder into `%APPDATA%\Flightline\mods\ages-of-aviation` (ensuring `mod.json`, `catalog/`, `scripts/`, and `preview.png` are in place).
2. Launch the game, open **Mods**, click **Rescan**, and activate the mod.

## Verification & Testing

Validate the mod with Flightline's built-in checker and run the automated Lua simulation test suite from the repository root:

```powershell
# Validate mod manifest, folder layout, and Lua compilation
& "C:\Program Files (x86)\Steam\steamapps\common\Flightline\Flightline.exe" --check-mod "$env:APPDATA\Flightline\mods\ages-of-aviation"

# Run manifest, 249-aircraft coverage, and Lua runtime simulation tests (from repo root)
npm --prefix .tests install
node .tests/validate_and_test.mjs
```

## License

Copyright (c) 2026 Caspi7. Licensed under the [Elastic License 2.0 (ELv2)](LICENSE). See the [official license text](https://www.elastic.co/licensing/elastic-license).
