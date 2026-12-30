# Changelog

## v1.1.23 — Scale aircraft lease rates by era

- Added `aircraft.lease_rate` to `ERA_COST_CURVES` in `scripts/engine.lua` and `ui/timeline/app.js` (`0.50×` in 1935 → `0.58×` in 1950 → `0.64×` in 1958 → `0.73×` in 1972 → `0.84×` in 1990 → `0.93×` in 2010 → `1.00×` by 2030) so new and renewed lease rents scale down smoothly at checkout in early eras.

## v1.1.22 — Automatic era-scaled cabin surcharge rebate on factory orders

- Hooked `aircraft_ordered` in `scripts/main.lua` to call `engine.maybe_rebate_cabin_surcharge(e)`:
  - Compares `order.purchase_price` against catalog `model.price`. If a cabin/upgrade surcharge is present (`purchase_price > model.price`), rebates `surcharge × (1 - cost.base_build_mult)` — **`58%`** in 1935, **`50%`** in 1950, **`43%`** in 1958, tapering to **`0%`** by 2030.
  - Deduplicates per `order_id` in `game.state.rebated_orders`, grants `$0` when there is no surcharge, and logs every order's `purchase_price`, `list_price`, `surcharge`, `era`, and `rebate` to `mod-logs/ages-of-aviation.log`.
  - Respects the **Era-Scaled Economy** (`era_cost_scaling`) toggle.

## v1.1.21 — Fix Web UI settings unwrapping & stringified booleans

- Added `unwrapSettings()` and `toBool()` in `ui/timeline/app.js` so the **Ages of Aviation** window handles wrapped `flightline.read("settings")` payloads (`settings`/`values`/`data`/mod-id/array), trims/lowercases `timeline_pace`, and correctly parses stringified booleans (`"false"` / `"true"`).
- Added a one-line `game_loaded` settings log in `scripts/main.lua` (`pace`, `era`, `retirement`, `he`, `economy`) for easier verification in `mod-logs/ages-of-aviation.log`.

## v1.1.20 — Add era-scaled passenger demand (0.5x–1.5x) & raise early cost multipliers

- Added `demand.passengers` to `ERA_COST_CURVES` in `scripts/engine.lua` and `ui/timeline/app.js`, smoothly interpolating from **`0.50×`** in 1935 through **`0.65×`** (1950), **`0.74×`** (1958), **`0.88×`** (1972), **`1.07×`** (1990), **`1.29×`** (2010) to **`1.50×`** by 2030.
- Slightly increased early-era operating & base cost multipliers (~+5–8 percentage points in 1935–1958, tapering to `1.00×` by 2030):
  - `cost.crew` / `cost.base_upkeep` / `cost.base_build`: `0.35×` → `0.42×` (1935)
  - `cost.maintenance`: `0.45×` → `0.52×` (1935)
  - `airport.movement_fees` / `airport.passenger_charges`: `0.30×` → `0.38×` (1935)
  - `fuel.price`: `0.60×` → `0.65×` (1935)
- Renamed `era_cost_scaling` label in `mod.json` to **Era-Scaled Economy** (kept setting key unchanged for save compatibility).

## v1.1.19 — Scale base build & upgrade costs by era

- Added `cost.base_build` to `ERA_COST_CURVES` in `scripts/engine.lua` and `ui/timeline/app.js` (`0.35×` in 1935 → `0.44×` in 1950 → `0.52×` in 1958 → `1.00×` by 2030, matching `cost.base_upkeep`) so opening and upgrading bases and lounges scales down smoothly in early eras.
- Updated `era_cost_scaling` setting description in `mod.json` and live curve table in the **`05 Guide`** tab.

## v1.1.18 — Curb early-game rival bot used-jet grabs & order spikes

- Added `tuning/bots.json` (uses existing `tuning` permission):
  - `life_stage.startup_secondhand_bonus: 0.01` (minimum allowed) so startup AI airlines strongly prefer factory/era-locked aircraft instead of buying pre-generated out-of-era used jets.
  - `difficulty.{easy,normal,hard}.fleet_first_order_cap: 5` so young rivals order at most 5 aircraft per week until their fleet reaches 10.

## v1.1.17 — Fix Postwar Flag Carrier scenario availability

- Lowered `aoa_postwar_flag_carrier` `baseLevel` from `2` to `1` so it appears at all founding airports alongside **Airmail Barnstormer** and **Regional Propliner**.

## v1.1.16 — Trim custom scenarios to 3 so all show alongside vanilla's 7

- Trimmed `scenarios/ages_of_aviation.json` from 5 cards to the 3 most distinct tiers (**Airmail Barnstormer**, **Regional Propliner**, **Postwar Flag Carrier**) so all 3 always appear within Flightline's 10-card limit alongside the 7 built-in scenarios.
- Updated the **Custom Founding Scenarios** table in the **`05 Guide`** tab to match.

## v1.1.15 — Smooth weekly cost scaling & in-app Mechanics Guide tab

- Switched era operating cost formulas to **continuous week-by-week interpolation** across `1935–2030` that automatically adapts to the player's **Starting Era** and **Campaign Pace** (`Arcade 20y` / `Casual 40y` / `Standard 60y` / `Realistic 1:1`) — zero sudden cost jumps.
- Added **`05 Guide`** tab inside the **Ages of Aviation** window explaining live era cost multipliers, campaign paces, unlock math, vanilla cash/loan rebalancing, custom starting scenarios, retirement/segment protection, and mod integrations.

## v1.1.14 — Dynamic year-based operating cost scaling

- Added `era_cost_scaling` setting (default `true`, uses Flightline's `tuning` permission + `game.formula`) that smoothly scales 6 operating cost knobs to the live historical `effective_year` every week (`1935` → `2010+` ramping to `1.00×`):
  - `cost.crew` (`0.35×` → `1.00×`)
  - `cost.maintenance` (`0.45×` → `1.00×`)
  - `airport.movement_fees` & `airport.passenger_charges` (`0.30×` → `1.00×`)
  - `fuel.price` (`0.60×` → `1.00×`)
  - `cost.base_upkeep` (`0.35×` → `1.00×`)

## v1.1.13 — Ensure vanilla starting cash deduction persists on week 1

- Added a one-time `week_start` verification pass (`ensure_vanilla_cash_applied`) and before/after balance logging in `scripts/engine.lua` in case Flightline refreshes or resets the founding balance after `headquarters_founded`.

## v1.1.12 — Auto-rebalance vanilla starting scenarios (cash & loans)

- Added `rebalance_vanilla_cash` setting (default `true`, uses Flightline's `player-airline` permission) that automatically scales down starting cash and startup loans once per world when a **vanilla** scenario is chosen in early eras (`1935`: 8% / $1.5M–$3M; `1950`: 12% / $3M–$6M; `1958`: 25% / $6M–$14M; `1980`: unchanged).
- Skips custom **Ages of Aviation** scenarios (`aoa_*`) and proportionally forgives startup loans so high-leverage vanilla scenarios remain playable.

## v1.1.11 — Balanced custom starting scenarios for early aviation eras

- Added 5 custom founding scenarios in `scenarios/ages_of_aviation.json` (using Flightline's `scenarios` permission) scaled for ~$1M–$4M propliners instead of vanilla's $47M–$155M modern-jet budgets:
  - **Airmail Barnstormer** ($1.5M cash, 1× leased Trimotor)
  - **Regional Propliner** ($3.5M cash, $1.5M loan, 2× owned DC-3)
  - **Blank Ledger (Strict)** ($4M cash, no aircraft, no loan)
  - **Postwar Flag Carrier** ($8M cash, $4M loan, 2× owned DC-4)
  - **Jet Age Syndicate** ($18M cash, $10M loan, 2× owned Convair CV-240)

## v1.1.10 — Full exact specs for all 249 locked vanilla aircraft

- Embedded exact in-game `segment`, `seats`, `rangeKm`, and `cruiseSpeedKph` stats for all **249 built-in Flightline aircraft** (zero missing) in `ui/timeline/timeline_data.js`, alongside all 128 Hangar Expansion aircraft.
- Every locked upcoming aircraft now shows full specs and supports Segment / Min Seats / Min Range filtering and sorting from Year 0.

## v1.1.9 — Auto-detect Real-World Names vs. Vanilla names consistently

- Stored both vanilla fictional (`name`, `manufacturer`) and real-world (`realName`, `realManufacturer`) pairs in `ui/timeline/timeline_data.js` so locked aircraft never mix real model names with fictional manufacturers (e.g., `Embraer E175-E2` + `Embrasil`).
- Auto-detects whether **Real-World Aircraft & Manufacturer Names** is active in the save and uses real names for all aircraft & manufacturers when installed, or pure vanilla names when not.

## v1.1.8 — Fix unreadable dark text, show all locked aircraft, remove Next Release card

- Fixed low-contrast dark text caused by Flightline's `useGameTheme()` injecting shadcn's dark `--muted` background token; renamed all panel tokens to `--aoa-*` with crisp ivory/silver contrast.
- Fixed the catalog only showing active aircraft (7/7) by embedding full metadata for all **249 vanilla + 128 Hangar Expansion** aircraft into `ui/timeline/timeline_data.js` and overlaying live `flightline.read("catalog")` data on top — all locked upcoming aircraft now appear from Year 0.
- Removed the `NEXT RELEASE` KPI card from the Chronometer header.

## v1.1.7 — Single dedicated Ages of Aviation window (remove duplicate Mod panels entry)

- Removed the legacy `panel.register()` call from `scripts/main.lua` so **Ages of Aviation** only appears once as its own dedicated sidebar window (no more redundant "Mod panels" entry).
- Added **`Active · Guard`** status indicator in the Ages of Aviation Web UI for segment-protected aircraft kept on sale after their retirement date so all info from the legacy panel lives in the single window.

## v1.1.6 — "Chronicle & Brass" UI redesign

- Completely redesigned the dedicated **Ages of Aviation** window with an original aviation-museum & brass-chronometer aesthetic (midnight ink, blueprint hairlines, brushed brass accents, serif display typography, monospace tabular readouts) — distinct from CoPilot.
- Added a **Chronometer Top Bar** with live Era Year dial, **interactive horizontal Era Scrubber Ribbon** with clickable aviation ages and a live `NOW` needle, and folder-style tabs: **01 Ledger** (two-column clickable Unlock Year rail + full sortable table), **02 Chronology** (vertical brass-rail museum timeline with era banners & aircraft plaques), **03 Showroom** (currently available aircraft grouped by segment), and **04 Era Curve** (SVG cumulative unlock curve + releases-per-year density histogram + Segment Arrival Matrix).

## v1.1.5 — Dedicated Ages of Aviation window & full custom Web UI

- Added a custom HTML/CSS/SVG **Ages of Aviation** window (`ui/ui.json` + `ui/timeline/`) with its own named sidebar button and `clock` icon — no longer buried under "Mod panels".
- Built a rich cockpit-styled UI featuring a custom SVG hero banner, progress bar, live KPI cards (`Game Year`, `Available`, `Locked`, `Next Unlock`), pill tabs (**Full Timeline**, **Upcoming**, **Available**, **Retired**, **Roadmap**), instant search, multi-column filters (`Manufacturer`, `Segment`, `Status`, `Pack`, `Min Seats`, `Min Range`), clickable sortable column headers, milestone cards grouped by unlock year, and a live SVG cumulative unlock curve chart.
- Shows **every aircraft (all 249 vanilla / up to 377 with Hangar Expansion)** with zero row cap and 0-indexed elapsed unlock years (`Y0`, `Y1`, ...).

## v1.1.4 — Version bump

- Bumped version to `v1.1.4` for release.

## v1.1.3 — Fix truncated Mod Settings labels & extend campaign paces

- Shortened `Campaign Pace` (`Arcade`, `Casual`, `Standard`, `Realistic`) and `Starting Era` (`1935`, `1950`, `1958`, `1980`) pill labels in `mod.json` so they no longer clip with ellipses in Flightline's Mod Settings UI, and moved the full year/era explanations into each setting's description.
- Extended scaled campaign paces from `15 / 30 / 50` to `20 / 40 / 60` game years (`arcade = 20`, `casual = 40`, `standard = 60`), with `realistic` remaining 1:1 (`~80` years from 1950 to 2030).
- Upgraded the **Ages of Aviation — Timeline** Mod Panel UI: added `Next Unlock` KPI stat, status badge row (`Pace`, `Start Era`, `Retirement`, `Hangar Expansion`), a new **`Full Timeline (All)`** view, `ETA` / `Status` columns, next-batch summary, `Prev` / `Next` pagination (200 rows/page, the Flightline SDK maximum), and interactive **filter & sort controls** (`Manufacturer`, `Segment`, `Min Seats`, `Min Range (km)`, `Sort by`, `Order`, and `Reset Filters`).

## v1.1.2 - Workshop cover redesign

- Replaced the cover with a Blender aircraft render in the shared visual style of the Flightline mod collection.

## v1.1.1 - Workshop cover

- Updated the mod list icon and Steam Workshop thumbnail.

## v1.1.0 — Hangar Expansion Integration

- The aircraft mod formerly called Extended Fleet Pack is now **Hangar Expansion** (mod IDs `hangar-expansion-classics` / `hangar-expansion-modern`). The old `manage_extended_fleet` setting is migrated automatically. (2026-12-15)

- Added native, auto-detected integration for **Hangar Expansion — Part 1: Classics** (`hangar-expansion-classics`, 64 aircraft) and **Part 2: Modern & Next-Gen** (`hangar-expansion-modern`, 64 aircraft) via `scripts/hangar_expansion_timeline.lua` (up to **377 managed aircraft**).
- Added dynamic timeline horizon scaling: stays at `2030` for vanilla/Classics-only worlds and automatically extends to `2035` when Hangar Expansion Part 2 next-gen aircraft are installed.
- Added `loadAfter: ["hangar-expansion-classics", "hangar-expansion-modern"]` in `mod.json` (optional ordering, no required dependency) and a live `manage_hangar_expansion` toggle setting (default `true`).
- Added a Hangar Expansion integration badge to the **Ages of Aviation — Timeline** Mod Panel when either or both packs are detected.

## v1.0.1 — Warning & preview polish (2026-12-14)

- Added a no-op `catalog/progression.json` file so Flightline's Mods page no longer displays the `Has the catalog permission but no files in catalog/.` warning (availability remains 100% dynamically controlled by `scripts/engine.lua` with zero static aircraft edits).
- Reframed `preview.png` with added top sky margin so the **AGES OF AVIATION** title sits comfortably inside Flightline's Mods overview card without clipping.

## v1.0.0 — Initial release (2026-12-13)

- Introduced chronological, year-by-year aircraft unlocks for all 249 built-in Flightline aircraft driven by `game.year()`.
- Added 4 configurable campaign paces (`arcade`, `casual`, `standard`, `realistic`).
- Added 4 configurable starting eras (`1935`, `1950`, `1958`, `1980`).
- Added optional production retirement mode (`enable_retirement`) for factory orders.
- Added intelligent, week-budgeted newspaper announcements (`post_news`) for aircraft introductions.
- Added the interactive **Ages of Aviation — Timeline** Mod Panel with progress bars and filterable aircraft tables.
- Added sandbox `unlock_all` emergency toggle.
- Added full integration with real-world naming mods and third-party custom aircraft.
