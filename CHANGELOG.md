# Changelog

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
