-- Live Timeline Mod Panel for Ages of Aviation.
-- Uses only valid FlNode types: column, row, stat, badge, progress, select, divider, text, table.

local engine = require("engine")

local M = {}

M.PANEL_ID = "ages_of_aviation_timeline"
M.PANEL_TITLE = "Ages of Aviation — Timeline"
M.MAX_TABLE_ROWS = 50

local VIEW_OPTIONS = {
  { value = "upcoming", label = "Upcoming Unlocks" },
  { value = "active", label = "Currently Available" },
  { value = "retired", label = "Retired from Production" },
}

local function build_segment_options()
  local opts = {
    { value = "all", label = "All Segments" },
  }
  for _, seg in ipairs(engine.SEGMENT_ORDER) do
    opts[#opts + 1] = {
      value = seg,
      label = engine.format_segment(seg),
    }
  end
  return opts
end

local SEGMENT_OPTIONS = build_segment_options()

local function format_era_span(intro, retire)
  if retire ~= nil then
    return tostring(intro) .. "–" .. tostring(retire)
  end
  return tostring(intro) .. "+"
end

local function compare_upcoming(a, b)
  if a.unlock_year ~= b.unlock_year then
    return a.unlock_year < b.unlock_year
  end
  if a.intro ~= b.intro then
    return a.intro < b.intro
  end
  if a.name ~= b.name then
    return a.name < b.name
  end
  return a.seed_key < b.seed_key
end

local function compare_active(a, b)
  if a.intro ~= b.intro then
    return a.intro > b.intro
  end
  if a.name ~= b.name then
    return a.name < b.name
  end
  return a.seed_key < b.seed_key
end

local function compare_retired(a, b)
  local ar = a.retire or 0
  local br = b.retire or 0
  if ar ~= br then
    return ar > br
  end
  if a.intro ~= b.intro then
    return a.intro > b.intro
  end
  if a.name ~= b.name then
    return a.name < b.name
  end
  return a.seed_key < b.seed_key
end

local function empty_message_for_view(view, settings)
  if view == "upcoming" then
    if settings.unlock_all then
      return "Sandbox Mode is active: all managed aircraft are currently unlocked."
    end
    return "No upcoming aircraft unlocks match this filter."
  elseif view == "active" then
    return "No currently available aircraft match this segment filter."
  end
  if not settings.enable_retirement then
    return "Production retirement is disabled in Mod Settings. Enable 'Retire Outdated Aircraft' to phase out older models."
  end
  return "No aircraft have retired from production yet under this filter."
end

function M.render()
  local state = engine.ensure_state()
  local settings = engine.get_settings()
  local timeline = engine.get_effective_timeline(settings)
  local game_year = math.max(1, math.floor((game and type(game.year) == "function" and tonumber(game.year())) or 1))
  local aircraft_types = (game and type(game.aircraft_types) == "function" and game.aircraft_types()) or {}

  local eval_result = engine.evaluate_catalog(aircraft_types, timeline, game_year, settings)
  local counts = eval_result.counts
  local effective_year = eval_result.effective_year
  local start_year = tonumber(settings.starting_era) or 1950
  local end_year = tonumber(eval_result.end_year) or tonumber(timeline and timeline.TIMELINE_END_YEAR) or 2030

  local view = engine.is_valid_view(state.panel_view) and state.panel_view or "upcoming"
  local segment_filter = engine.is_valid_segment_filter(state.panel_segment) and state.panel_segment or "all"

  local timeline_aircraft = (timeline and timeline.AIRCRAFT) or {}
  local items = {}
  local seen_keys = {}

  for _, model in ipairs(aircraft_types) do
    local key = model and model.seed_key
    if type(key) == "string" and key ~= "" and not seen_keys[key] then
      local entry = timeline_aircraft[key]
      if type(entry) == "table" and type(entry.intro) == "number" then
        seen_keys[key] = true
        local seg = type(model.segment) == "string" and model.segment or ""
        if segment_filter == "all" or seg == segment_filter then
          local is_active = eval_result.desired[key] == true
          local is_unlocked = settings.unlock_all or (entry.intro <= effective_year)
          local status = is_active and "active" or (not is_unlocked and "upcoming" or "retired")

          if status == view then
            local unlock_yr = settings.unlock_all and 1
              or engine.compute_unlock_game_year(entry.intro, start_year, settings.timeline_pace, end_year)
            local retire_yr = nil
            if type(entry.retire) == "number" then
              retire_yr = engine.compute_unlock_game_year(entry.retire + 1, start_year, settings.timeline_pace, end_year)
            end
            items[#items + 1] = {
              seed_key = key,
              name = tostring(model.name or key),
              manufacturer = tostring(model.manufacturer or ""),
              segment_label = engine.format_segment(seg),
              seats = math.floor(tonumber(model.seats) or 0),
              range_km = math.floor((tonumber(model.range_km) or 0) + 0.5),
              intro = entry.intro,
              retire = type(entry.retire) == "number" and entry.retire or nil,
              unlock_year = unlock_yr,
              retire_year = retire_yr,
              protected = eval_result.segment_protected[key] == true,
            }
          end
        end
      end
    end
  end

  if view == "upcoming" then
    table.sort(items, compare_upcoming)
  elseif view == "active" then
    table.sort(items, compare_active)
  else
    table.sort(items, compare_retired)
  end

  local unlocked_count = counts.total_managed - counts.locked
  local progress_max = math.max(1, counts.total_managed)
  local progress_caption = string.format(
    "%d / %d historical models unlocked (%d active, %d retired)",
    unlocked_count,
    counts.total_managed,
    counts.active,
    counts.retired
  )

  local pace_badge
  if settings.unlock_all then
    pace_badge = { type = "badge", text = "Sandbox: All Unlocked", tone = "warning" }
  else
    pace_badge = { type = "badge", text = engine.format_pace(settings.timeline_pace), tone = "positive" }
  end

  local header_children = {
    { type = "stat", label = "Game Year", value = "Year " .. tostring(game_year) },
    { type = "stat", label = "Era Year", value = effective_year },
    { type = "stat", label = "Active Fleet", value = tostring(counts.active) .. " / " .. tostring(counts.total_managed) },
    { type = "stat", label = "Locked", value = counts.locked },
    pace_badge,
  }

  local packs = eval_result.detected_packs
  if packs and (packs.classics > 0 or packs.modern > 0) then
    local ef_total = packs.classics + packs.modern
    local ef_label
    if packs.classics > 0 and packs.modern > 0 then
      ef_label = string.format("+%d Hangar Expansion", ef_total)
    elseif packs.classics > 0 then
      ef_label = string.format("+%d HE Classics", packs.classics)
    else
      ef_label = string.format("+%d HE Modern", packs.modern)
    end
    header_children[#header_children + 1] = {
      type = "badge",
      text = ef_label,
      tone = "default",
    }
  end

  local children = {
    {
      type = "row",
      children = header_children,
    },
    {
      type = "progress",
      label = "Chronological Progression",
      caption = progress_caption,
      value = unlocked_count,
      max = progress_max,
    },
    {
      type = "row",
      children = {
        {
          type = "select",
          label = "View",
          action = "set_view",
          value = view,
          options = VIEW_OPTIONS,
        },
        {
          type = "select",
          label = "Segment",
          action = "set_segment",
          value = segment_filter,
          options = SEGMENT_OPTIONS,
        },
      },
    },
    { type = "divider" },
  }

  if #items == 0 then
    children[#children + 1] = {
      type = "text",
      text = empty_message_for_view(view, settings),
      tone = "muted",
    }
  else
    local limit = math.min(M.MAX_TABLE_ROWS, #items)
    if #items > limit then
      children[#children + 1] = {
        type = "text",
        text = string.format("Showing %d of %d matching models.", limit, #items),
        tone = "muted",
      }
    end

    local rows = {}
    for i = 1, limit do
      local item = items[i]
      local yr_col
      if view == "retired" then
        yr_col = item.retire_year and ("Yr " .. tostring(item.retire_year)) or "Retired"
      elseif item.protected then
        yr_col = "Yr " .. tostring(item.unlock_year) .. " (Guard)"
      else
        yr_col = "Yr " .. tostring(item.unlock_year)
      end

      rows[i] = {
        item.name,
        item.manufacturer,
        item.segment_label,
        item.seats,
        item.range_km,
        yr_col,
        format_era_span(item.intro, item.retire),
      }
    end

    local year_header = (view == "retired") and "Retired Yr" or "Unlock Yr"
    children[#children + 1] = {
      type = "table",
      columns = { "Aircraft", "Manufacturer", "Segment", "Seats", "Range (km)", year_header, "Era" },
      rows = rows,
    }
  end

  return {
    type = "column",
    children = children,
  }
end

function M.on_action(action, value)
  local state = engine.ensure_state()
  if action == "set_view" then
    if engine.is_valid_view(value) then
      state.panel_view = value
    end
  elseif action == "set_segment" then
    if engine.is_valid_segment_filter(value) then
      state.panel_segment = value
    end
  end
end

function M.register()
  local ok, why = game.ui.panel({
    id = M.PANEL_ID,
    title = M.PANEL_TITLE,
    render = M.render,
  })
  if not ok and game.log then
    game.log("Could not register timeline panel: " .. tostring(why))
  end
  game.ui.on_action(M.PANEL_ID, M.on_action)
  return ok, why
end

return M
