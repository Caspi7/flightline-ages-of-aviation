# Ages of Aviation: Chronological Aircraft Unlocks (v1.1.10) — Flightline: Airline Sim Mod

Adds chronological, year-by-year aircraft unlocks for all **249 built-in Flightline aircraft** (plus native auto-detected support for **Caspi7's Hangar Expansion Part 1 & Part 2**, up to **377 aircraft through 2035**) based on Flightline's native in-game year system (`game.year()`), without adding any new aircraft models itself.

> [!NOTE]
> Because this is a gameplay mod (`catalog`, `scripts`, `ui`), Steam achievements are disabled for saves using it (standard Flightline rule).

## Key Features

- **Chronological Unlock Schedule**: Covers all 249 built-in aircraft from classic 1930s propliners through modern airliners and near-future concepts (~2030).
- **Flexible Campaign Paces (`timeline_pace`)**: Choose from 4 paces:
  - `arcade`: ~20 game years
  - `casual`: ~40 game years (default)
  - `standard`: ~60 game years
  - `realistic`: 1:1 real-world years (~80 years from 1950)
- **Starting Eras (`starting_era`)**: Pick your starting point:
  - `1935`: Dawn of Aviation
  - `1950`: Classic Propliner Era (default)
  - `1958`: Dawn of the Jet Age
  - `1980`: Modern Classics
- **Optional Production Retirement (`enable_retirement`)**: Default `OFF`. When enabled, retires outdated aircraft from new factory orders while keeping existing fleets flying and never leaving an already-unlocked market segment empty.
- **In-Game Newspaper Announcements (`post_news`)**: Default `ON`. Smartly grouped milestone announcements that stay within Flightline's 5 stories/week limit.
- **Interactive Mod Panel**: Access the **Ages of Aviation — Timeline** panel in-game to view current simulated era, unlock progress bar, and filterable Upcoming / Active / Retired aircraft tables.
- **Sandbox Unlock Toggle**: Emergency/sandbox `unlock_all` toggle that can be flipped live in-world at any time.
- **Hangar Expansion Integration (`manage_hangar_expansion`)**: Default `ON`. Automatically detects and schedules all **128 aircraft** from **Hangar Expansion — Part 1: Classics** (`hangar-expansion-classics`, 64 aircraft) and **Part 2: Modern & Next-Gen** (`hangar-expansion-modern`, 64 aircraft), expanding the timeline horizon to `2035` automatically when Part 2 is installed and displaying an Hangar Expansion badge in the Timeline Mod Panel.
  - **No extra setup:** Hangar Expansion is content-only, so Ages of Aviation is automatically the sole controller of when its aircraft unlock and retire. Without Ages, all Hangar Expansion aircraft are simply for sale.
- **Full Compatibility**: Automatically respects `Real-World Aircraft & Manufacturer Names` and leaves other third-party custom aircraft untouched.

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
