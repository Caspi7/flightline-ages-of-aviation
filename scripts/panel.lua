-- Live Timeline Mod Panel for Ages of Aviation.
-- Uses verified Flightline FlNode types: column, row, stat, badge, progress, select, number_input, button, divider, text, table.

local engine = require("engine")

local M = {}

M.PANEL_ID = "ages_of_aviation_timeline"
M.PANEL_TITLE = "Ages of Aviation — Timeline"
M.PAGE_SIZE = 200
M.MAX_TABLE_ROWS = 200

local VIEW_OPTIONS = {
  { value = "upcoming", label = "Upcoming Unlocks" },
  { value = "all", label = "Full Timeline (All)" },
  { value = "active", label = "Currently Available" },
  { value = "retired", label = "Retired from Production" },
}

local SORT_OPTIONS = {
  { value = "unlock_year", label = "Unlock Yr" },
  { value = "era", label = "Era" },
  { value = "name", label = "Aircraft" },
  { value = "manufacturer", label = "Manufacturer" },
  { value = "segment", label = "Segment" },
  { value = "seats", label = "Seats" },
  { value = "range_km", label = "Range (km)" },
}

local ORDER_OPTIONS = {
  { value = "asc", label = "Ascending" },
  { value = "desc", label = "Descending" },
}

local VALID_SORTS = {
  unlock_year = true,
  era = true,
  name = true,
  manufacturer = true,
  segment = true,
  seats = true,
  range_km = true,
}

local VALID_ORDERS = {
  asc = true,
  desc = true,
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

local function make_comparator(sort_key, sort_dir, view)
  local asc = (sort_dir ~= "desc")
  return function(a, b)
    local va, vb
    if sort_key == "unlock_year" then
      if view == "retired" then
        va = a.retire_year or a.retire or 0
        vb = b.retire_year or b.retire or 0
      else
        va = a.unlock_year
        vb = b.unlock_year
      end
    elseif sort_key == "era" then
      va = a.intro
      vb = b.intro
    elseif sort_key == "name" then
      va = string.lower(a.name)
      vb = string.lower(b.name)
    elseif sort_key == "manufacturer" then
      va = string.lower(a.manufacturer)
      vb = string.lower(b.manufacturer)
    elseif sort_key == "segment" then
      va = string.lower(a.segment_label)
      vb = string.lower(b.segment_label)
    elseif sort_key == "seats" then
      va = a.seats
      vb = b.seats
    elseif sort_key == "range_km" then
      va = a.range_km
      vb = b.range_km
    else
      va = a.unlock_year
      vb = b.unlock_year
    end

    if va ~= vb then
      if asc then
        return va < vb
      end
      return va > vb
    end
    if a.intro ~= b.intro then
      return a.intro < b.intro
    end
    if a.name ~= b.name then
      return a.name < b.name
    end
    return a.seed_key < b.seed_key
  end
end

local function empty_message_for_view(view, settings, has_filters)
  if has_filters then
    return "No aircraft match the current filters. Click 'Reset Filters' to clear them."
  end
  if view == "upcoming" then
    if settings.unlock_all then
      return "Sandbox Mode is active: all managed aircraft are currently unlocked."
    end
    return "All matching aircraft are already unlocked."
  elseif view == "active" then
    return "No currently available aircraft match this filter."
  elseif view == "all" then
    return "No managed aircraft match this filter."
  end
  if not settings.enable_retirement then
    return "Production retirement is disabled in Mod Settings. Enable 'Retire Outdated Aircraft' to phase out older models."
  end
  return "No aircraft have retired from production yet under this filter."
end

local function status_label(item)
  if item.status == "active" then
    if item.protected then
      return "Active (Guard)"
    end
    return "Available"
  elseif item.status == "upcoming" then
    return "Locked"
  end
  return "Retired"
end

local function countdown_label(item, game_year, view)
  if view == "retired" or item.status == "retired" then
    return item.retire_year and ("Yr " .. tostring(item.retire_year)) or "Retired"
  end
  local delta = item.unlock_year - game_year
  if delta <= 0 then
    return "Now"
  end
  return "In " .. tostring(delta) .. "y"
end

local function default_sort_for_view(view)
  if view == "active" then
    return "era", "desc"
  elseif view == "retired" then
    return "unlock_year", "desc"
  end
  return "unlock_year", "asc"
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
  local mfg_filter = type(state.panel_manufacturer) == "string" and state.panel_manufacturer or "all"
  local min_seats = math.max(0, math.floor(tonumber(state.panel_min_seats) or 0))
  local min_range = math.max(0, math.floor(tonumber(state.panel_min_range) or 0))

  local def_sort, def_dir = default_sort_for_view(view)
  local sort_key = (type(state.panel_sort) == "string" and VALID_SORTS[state.panel_sort]) and state.panel_sort or def_sort
  local sort_dir = (type(state.panel_sort_dir) == "string" and VALID_ORDERS[state.panel_sort_dir]) and state.panel_sort_dir or def_dir

  local timeline_aircraft = (timeline and timeline.AIRCRAFT) or {}
  local items = {}
  local seen_keys = {}
  local mfg_seen = {}
  local mfg_list = {}
  local next_unlock_yr = nil
  local next_unlock_count = 0

  for _, model in ipairs(aircraft_types) do
    local key = model and model.seed_key
    if type(key) == "string" and key ~= "" and not seen_keys[key] then
      local entry = timeline_aircraft[key]
      if type(entry) == "table" and type(entry.intro) == "number" then
        seen_keys[key] = true
        local mfg = tostring(model.manufacturer or "")
        if mfg ~= "" and not mfg_seen[mfg] then
          mfg_seen[mfg] = true
          mfg_list[#mfg_list + 1] = mfg
        end

        local is_active = eval_result.desired[key] == true
        local is_unlocked = settings.unlock_all or (entry.intro <= effective_year)
        local status = is_active and "active" or (not is_unlocked and "upcoming" or "retired")

        local unlock_yr = settings.unlock_all and 1
          or engine.compute_unlock_game_year(entry.intro, start_year, settings.timeline_pace, end_year)

        if status == "upcoming" then
          if next_unlock_yr == nil or unlock_yr < next_unlock_yr then
            next_unlock_yr = unlock_yr
            next_unlock_count = 1
          elseif unlock_yr == next_unlock_yr then
            next_unlock_count = next_unlock_count + 1
          end
        end

        local seg = type(model.segment) == "string" and model.segment or ""
        local seats = math.floor(tonumber(model.seats) or 0)
        local range_km = math.floor((tonumber(model.range_km) or 0) + 0.5)

        local matches = (view == "all" or status == view)
          and (segment_filter == "all" or seg == segment_filter)
          and (mfg_filter == "all" or mfg == mfg_filter)
          and (seats >= min_seats)
          and (range_km >= min_range)

        if matches then
          local retire_yr = nil
          if type(entry.retire) == "number" then
            retire_yr = engine.compute_unlock_game_year(entry.retire + 1, start_year, settings.timeline_pace, end_year)
          end
          items[#items + 1] = {
            seed_key = key,
            name = tostring(model.name or key),
            manufacturer = mfg,
            segment_label = engine.format_segment(seg),
            seats = seats,
            range_km = range_km,
            intro = entry.intro,
            retire = type(entry.retire) == "number" and entry.retire or nil,
            unlock_year = unlock_yr,
            retire_year = retire_yr,
            status = status,
            protected = eval_result.segment_protected[key] == true,
          }
        end
      end
    end
  end

  table.sort(mfg_list, function(a, b)
    return string.lower(a) < string.lower(b)
  end)

  local mfg_options = {
    { value = "all", label = "All Manufacturers" },
  }
  for _, mfg in ipairs(mfg_list) do
    mfg_options[#mfg_options + 1] = {
      value = mfg,
      label = mfg,
    }
  end
  if mfg_filter ~= "all" and not mfg_seen[mfg_filter] then
    mfg_filter = "all"
  end

  table.sort(items, make_comparator(sort_key, sort_dir, view))

  local unlocked_count = counts.total_managed - counts.locked
  local progress_max = math.max(1, counts.total_managed)
  local progress_caption = string.format(
    "%d / %d models unlocked  ·  %d available  ·  %d locked  ·  %d retired",
    unlocked_count,
    counts.total_managed,
    counts.active,
    counts.locked,
    counts.retired
  )

  local next_stat_value
  if settings.unlock_all then
    next_stat_value = "Unlocked"
  elseif next_unlock_yr ~= nil then
    local delta = math.max(0, next_unlock_yr - game_year)
    next_stat_value = string.format("Yr %d (+%dy)", next_unlock_yr, delta)
  else
    next_stat_value = "Complete"
  end

  local badges = {}
  if settings.unlock_all then
    badges[#badges + 1] = { type = "badge", text = "Sandbox: All Unlocked", tone = "warning" }
  else
    badges[#badges + 1] = { type = "badge", text = engine.format_pace(settings.timeline_pace), tone = "positive" }
  end
  badges[#badges + 1] = { type = "badge", text = "Start: " .. tostring(start_year), tone = "default" }
  if settings.enable_retirement then
    badges[#badges + 1] = { type = "badge", text = "Retirement: On", tone = "warning" }
  else
    badges[#badges + 1] = { type = "badge", text = "Retirement: Off", tone = "muted" }
  end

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
    badges[#badges + 1] = {
      type = "badge",
      text = ef_label,
      tone = "default",
    }
  end

  local total_items = #items
  local total_pages = math.max(1, math.ceil(total_items / M.PAGE_SIZE))
  local page = math.floor(tonumber(state.panel_page) or 1)
  if page < 1 then
    page = 1
  elseif page > total_pages then
    page = total_pages
  end

  local has_filters = (segment_filter ~= "all") or (mfg_filter ~= "all") or (min_seats > 0) or (min_range > 0)

  local children = {
    {
      type = "row",
      children = {
        { type = "stat", label = "Game Year", value = "Year " .. tostring(game_year) },
        { type = "stat", label = "Era Year", value = effective_year },
        { type = "stat", label = "Available", value = tostring(counts.active) .. " / " .. tostring(counts.total_managed) },
        { type = "stat", label = "Locked", value = counts.locked },
        { type = "stat", label = "Next Unlock", value = next_stat_value },
      },
    },
    {
      type = "row",
      children = badges,
    },
    {
      type = "progress",
      label = "Chronological Progression",
      caption = progress_caption,
      value = unlocked_count,
      max = progress_max,
    },
    { type = "divider" },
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
        {
          type = "select",
          label = "Manufacturer",
          action = "set_manufacturer",
          value = mfg_filter,
          options = mfg_options,
        },
      },
    },
    {
      type = "row",
      children = {
        {
          type = "number_input",
          label = "Min Seats",
          action = "set_min_seats",
          value = min_seats,
        },
        {
          type = "number_input",
          label = "Min Range (km)",
          action = "set_min_range",
          value = min_range,
        },
        {
          type = "select",
          label = "Sort by",
          action = "set_sort",
          value = sort_key,
          options = SORT_OPTIONS,
        },
        {
          type = "select",
          label = "Order",
          action = "set_sort_dir",
          value = sort_dir,
          options = ORDER_OPTIONS,
        },
        {
          type = "button",
          label = "Reset Filters",
          action = "reset_filters",
        },
      },
    },
  }

  if total_items > 0 then
    local start_idx = (page - 1) * M.PAGE_SIZE + 1
    local end_idx = math.min(total_items, start_idx + M.PAGE_SIZE - 1)

    local summary_text
    if next_unlock_yr ~= nil and not settings.unlock_all then
      summary_text = string.format(
        "Next batch: %d model(s) in Year %d  ·  Showing %d–%d of %d (Page %d/%d)",
        next_unlock_count,
        next_unlock_yr,
        start_idx,
        end_idx,
        total_items,
        page,
        total_pages
      )
    else
      summary_text = string.format(
        "Showing %d–%d of %d models (Page %d/%d)",
        start_idx,
        end_idx,
        total_items,
        page,
        total_pages
      )
    end

    children[#children + 1] = {
      type = "row",
      children = {
        { type = "text", text = summary_text, tone = "muted" },
        { type = "button", label = "Prev", action = "prev_page" },
        { type = "button", label = "Next", action = "next_page" },
      },
    }

    local rows = {}
    for i = start_idx, end_idx do
      local item = items[i]
      local yr_col
      if view == "retired" then
        yr_col = item.retire_year and ("Yr " .. tostring(item.retire_year)) or "Retired"
      elseif item.protected then
        yr_col = "Yr " .. tostring(item.unlock_year) .. " (Guard)"
      else
        yr_col = "Yr " .. tostring(item.unlock_year)
      end

      if view == "all" then
        rows[#rows + 1] = {
          item.name,
          item.manufacturer,
          item.segment_label,
          item.seats,
          item.range_km,
          "Yr " .. tostring(item.unlock_year),
          status_label(item),
          format_era_span(item.intro, item.retire),
        }
      else
        rows[#rows + 1] = {
          item.name,
          item.manufacturer,
          item.segment_label,
          item.seats,
          item.range_km,
          yr_col,
          countdown_label(item, game_year, view),
          format_era_span(item.intro, item.retire),
        }
      end
    end

    local columns
    if view == "all" then
      columns = { "Aircraft", "Manufacturer", "Segment", "Seats", "Range (km)", "Unlock Yr", "Status", "Era" }
    elseif view == "retired" then
      columns = { "Aircraft", "Manufacturer", "Segment", "Seats", "Range (km)", "Retired Yr", "Ended", "Era" }
    else
      columns = { "Aircraft", "Manufacturer", "Segment", "Seats", "Range (km)", "Unlock Yr", "ETA", "Era" }
    end

    children[#children + 1] = {
      type = "table",
      columns = columns,
      rows = rows,
    }
  else
    children[#children + 1] = {
      type = "text",
      text = empty_message_for_view(view, settings, has_filters),
      tone = "muted",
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
      local def_sort, def_dir = default_sort_for_view(value)
      state.panel_sort = def_sort
      state.panel_sort_dir = def_dir
      state.panel_page = 1
    end
  elseif action == "set_segment" then
    if engine.is_valid_segment_filter(value) then
      state.panel_segment = value
      state.panel_page = 1
    end
  elseif action == "set_manufacturer" then
    if type(value) == "string" and value ~= "" then
      state.panel_manufacturer = value
      state.panel_page = 1
    end
  elseif action == "set_min_seats" then
    local n = tonumber(value)
    if n ~= nil then
      state.panel_min_seats = math.max(0, math.floor(n))
      state.panel_page = 1
    end
  elseif action == "set_min_range" then
    local n = tonumber(value)
    if n ~= nil then
      state.panel_min_range = math.max(0, math.floor(n))
      state.panel_page = 1
    end
  elseif action == "set_sort" then
    if type(value) == "string" and VALID_SORTS[value] then
      state.panel_sort = value
      state.panel_page = 1
    end
  elseif action == "set_sort_dir" then
    if type(value) == "string" and VALID_ORDERS[value] then
      state.panel_sort_dir = value
      state.panel_page = 1
    end
  elseif action == "reset_filters" then
    state.panel_segment = "all"
    state.panel_manufacturer = "all"
    state.panel_min_seats = 0
    state.panel_min_range = 0
    local def_sort, def_dir = default_sort_for_view(state.panel_view)
    state.panel_sort = def_sort
    state.panel_sort_dir = def_dir
    state.panel_page = 1
  elseif action == "prev_page" then
    local page = math.floor(tonumber(state.panel_page) or 1)
    state.panel_page = math.max(1, page - 1)
  elseif action == "next_page" then
    local page = math.floor(tonumber(state.panel_page) or 1)
    state.panel_page = page + 1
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
