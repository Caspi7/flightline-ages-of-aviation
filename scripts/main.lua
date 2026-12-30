-- Entrypoint for Ages of Aviation: Chronological Aircraft Unlocks.
-- Registers lifecycle hooks without mutating world state on load.
-- UI is provided solely by the dedicated Ages of Aviation window (ui/ui.json).

local engine = require("engine")

engine.register_era_cost_formulas()

game.on("game_started", function()
  engine.reconcile({
    announce = true,
    is_initial = true,
    reason = "game_started",
  })
  engine.maybe_rebalance_vanilla_cash()
end)

game.on("headquarters_founded", function()
  engine.maybe_rebalance_vanilla_cash()
end)

game.on("aircraft_ordered", function(e)
  engine.maybe_rebate_cabin_surcharge(e)
end)

game.on("game_loaded", function()
  local s = engine.get_settings()
  if game and game.log then
    game.log(string.format("Loaded settings: pace=%s era=%s retirement=%s he=%s economy=%s",
      tostring(s.timeline_pace), tostring(s.starting_era), tostring(s.enable_retirement),
      tostring(s.manage_hangar_expansion), tostring(s.era_cost_scaling)))
  end
  engine.reconcile({
    announce = false,
    is_initial = false,
    reason = "game_loaded",
  })
end)

game.on("migrate", function(e)
  local prev = e and e.previous_version or nil
  local ver = e and e.version or nil
  engine.migrate(prev, ver)
end)

game.on("week_start", function()
  engine.ensure_vanilla_cash_applied()
  local current_year = game.year()
  if game.state.last_year == current_year then
    return
  end
  engine.reconcile({
    announce = true,
    is_initial = false,
    reason = "week_start",
  })
end)

game.on("setting_changed", function(e)
  if e and e.key == "post_news" then
    return
  end
  engine.reconcile({
    announce = false,
    is_initial = false,
    reason = "setting_changed",
  })
end)
