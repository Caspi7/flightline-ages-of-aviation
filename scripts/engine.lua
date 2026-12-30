-- Core chronological aircraft progression engine for Ages of Aviation.
-- Lua 5.1 / Flightline sandbox compatible (no os, io, package, goto, or Lua 5.3 operators).

local M = {}

M.PACE_YEARS = {
  arcade = 20,
  casual = 40,
  standard = 60,
}

M.PACE_LABELS = {
  arcade = "Arcade (~20y)",
  casual = "Casual (~40y)",
  standard = "Standard (~60y)",
  realistic = "Realistic (1:1)",
}

M.ERA_LABELS = {
  ["1935"] = "1935 — Dawn of Aviation",
  ["1950"] = "1950 — Classic Propliner Era",
  ["1958"] = "1958 — Dawn of the Jet Age",
  ["1980"] = "1980 — Modern Classics",
}

M.SEGMENT_ORDER = {
  "commuter_very_small",
  "small_regional",
  "large_regional",
  "single_aisle",
  "small_widebody",
  "large_widebody",
  "very_large",
}

M.SEGMENT_LABELS = {
  commuter_very_small = "Commuter",
  small_regional = "Small Regional",
  large_regional = "Large Regional",
  single_aisle = "Single-Aisle",
  small_widebody = "Small Widebody",
  large_widebody = "Large Widebody",
  very_large = "Very Large",
}

M.DEFAULT_SETTINGS = {
  timeline_pace = "casual",
  starting_era = "1950",
  enable_retirement = false,
  post_news = true,
  unlock_all = false,
  manage_hangar_expansion = true,
  rebalance_vanilla_cash = true,
  era_cost_scaling = true,
}

local VALID_PACES = {
  arcade = true,
  casual = true,
  standard = true,
  realistic = true,
}

local VALID_ERAS = {
  ["1935"] = true,
  ["1950"] = true,
  ["1958"] = true,
  ["1980"] = true,
}

local VALID_VIEWS = {
  upcoming = true,
  active = true,
  retired = true,
  all = true,
}

local VALID_SEGMENTS = {
  all = true,
  commuter_very_small = true,
  small_regional = true,
  large_regional = true,
  single_aisle = true,
  small_widebody = true,
  large_widebody = true,
  very_large = true,
}

local MAX_RECENT_HISTORY = 25
local MAX_NEWS_PER_WEEK = 5
local MAX_HEADLINE_BYTES = 120
local MAX_BODY_BYTES = 4000

local cached_merged_timeline = nil

function M.get_timeline()
  local ok, tl = pcall(require, "aircraft_timeline")
  if ok and type(tl) == "table" then
    return tl
  end
  local ok2, tl2 = pcall(require, "scripts.aircraft_timeline")
  if ok2 and type(tl2) == "table" then
    return tl2
  end
  error("Failed to load aircraft_timeline: " .. tostring(tl))
end

function M.get_hangar_expansion_timeline()
  local ok, tl = pcall(require, "hangar_expansion_timeline")
  if ok and type(tl) == "table" then
    return tl
  end
  local ok2, tl2 = pcall(require, "scripts.hangar_expansion_timeline")
  if ok2 and type(tl2) == "table" then
    return tl2
  end
  return nil
end

function M.get_effective_timeline(settings)
  local cfg = settings or M.DEFAULT_SETTINGS
  local base = M.get_timeline()
  if cfg.manage_hangar_expansion == false then
    return base
  end
  if cached_merged_timeline ~= nil then
    return cached_merged_timeline
  end
  local ef = M.get_hangar_expansion_timeline()
  if type(ef) ~= "table" or type(ef.AIRCRAFT) ~= "table" then
    return base
  end
  local merged_aircraft = {}
  if type(base.AIRCRAFT) == "table" then
    for k, v in pairs(base.AIRCRAFT) do
      merged_aircraft[k] = v
    end
  end
  for k, v in pairs(ef.AIRCRAFT) do
    if merged_aircraft[k] == nil then
      merged_aircraft[k] = v
    end
  end
  cached_merged_timeline = {
    TIMELINE_END_YEAR = tonumber(base.TIMELINE_END_YEAR) or 2030,
    AIRCRAFT = merged_aircraft,
  }
  return cached_merged_timeline
end

function M.format_segment(segment)
  if type(segment) ~= "string" or segment == "" then
    return "Other"
  end
  return M.SEGMENT_LABELS[segment] or segment
end

function M.format_pace(pace)
  return M.PACE_LABELS[pace] or M.PACE_LABELS.casual
end

function M.format_era(era)
  local key = tostring(era or "1950")
  return M.ERA_LABELS[key] or key
end

function M.is_valid_view(view)
  return VALID_VIEWS[view] == true
end

function M.is_valid_segment_filter(segment)
  return VALID_SEGMENTS[segment] == true
end

--- Truncates UTF-8 text safely so byte length does not exceed max_bytes.
function M.clamp_text(text, max_bytes)
  local s = tostring(text or "")
  if max_bytes <= 0 then
    return ""
  end
  if #s <= max_bytes then
    return s
  end
  if max_bytes <= 3 then
    return string.sub(s, 1, max_bytes)
  end
  local cut = max_bytes - 3
  -- Back up if cut lands inside a multi-byte UTF-8 character (next byte 0x80..0xBF).
  while cut > 0 do
    local next_byte = string.byte(s, cut + 1)
    if next_byte and next_byte >= 128 and next_byte < 192 then
      cut = cut - 1
    else
      break
    end
  end
  if cut < 1 then
    return string.sub(s, 1, max_bytes)
  end
  return string.sub(s, 1, cut) .. "..."
end

local function normalize_settings(raw)
  raw = type(raw) == "table" and raw or {}

  local pace = raw.timeline_pace
  if type(pace) ~= "string" or not VALID_PACES[pace] then
    pace = M.DEFAULT_SETTINGS.timeline_pace
  end

  local era_raw = raw.starting_era
  local era_str = era_raw ~= nil and tostring(era_raw) or M.DEFAULT_SETTINGS.starting_era
  if not VALID_ERAS[era_str] and tonumber(era_raw) == nil then
    era_str = M.DEFAULT_SETTINGS.starting_era
  end

  local enable_retirement = M.DEFAULT_SETTINGS.enable_retirement
  if type(raw.enable_retirement) == "boolean" then
    enable_retirement = raw.enable_retirement
  end

  local post_news = M.DEFAULT_SETTINGS.post_news
  if type(raw.post_news) == "boolean" then
    post_news = raw.post_news
  end

  local unlock_all = M.DEFAULT_SETTINGS.unlock_all
  if type(raw.unlock_all) == "boolean" then
    unlock_all = raw.unlock_all
  end

  local manage_hangar_expansion = M.DEFAULT_SETTINGS.manage_hangar_expansion
  if type(raw.manage_hangar_expansion) == "boolean" then
    manage_hangar_expansion = raw.manage_hangar_expansion
  end

  local rebalance_vanilla_cash = M.DEFAULT_SETTINGS.rebalance_vanilla_cash
  if type(raw.rebalance_vanilla_cash) == "boolean" then
    rebalance_vanilla_cash = raw.rebalance_vanilla_cash
  end

  local era_cost_scaling = M.DEFAULT_SETTINGS.era_cost_scaling
  if type(raw.era_cost_scaling) == "boolean" then
    era_cost_scaling = raw.era_cost_scaling
  end

  return {
    timeline_pace = pace,
    starting_era = era_str,
    enable_retirement = enable_retirement,
    post_news = post_news,
    unlock_all = unlock_all,
    manage_hangar_expansion = manage_hangar_expansion,
    rebalance_vanilla_cash = rebalance_vanilla_cash,
    era_cost_scaling = era_cost_scaling,
  }
end

function M.get_settings()
  local raw = {}
  if game and game.settings and type(game.settings.get) == "function" then
    raw.timeline_pace = game.settings.get("timeline_pace")
    raw.starting_era = game.settings.get("starting_era")
    raw.enable_retirement = game.settings.get("enable_retirement")
    raw.post_news = game.settings.get("post_news")
    raw.unlock_all = game.settings.get("unlock_all")
    raw.manage_hangar_expansion = game.settings.get("manage_hangar_expansion")
    if raw.manage_hangar_expansion == nil then
      -- Legacy key from the pre-rename "Extended Fleet" integration.
      raw.manage_hangar_expansion = game.settings.get("manage_extended_fleet")
    end
    raw.rebalance_vanilla_cash = game.settings.get("rebalance_vanilla_cash")
    raw.era_cost_scaling = game.settings.get("era_cost_scaling")
  end
  return normalize_settings(raw)
end

function M.compute_effective_year(game_year, start_year, pace, end_year)
  game_year = math.max(1, math.floor(tonumber(game_year) or 1))
  start_year = tonumber(start_year) or 1950
  end_year = tonumber(end_year) or 2030
  if pace == "realistic" then
    return math.floor(start_year + (game_year - 1))
  end
  local span = math.max(1, end_year - start_year)
  local target_years = M.PACE_YEARS[pace] or 40
  local step = math.max(1.0, span / math.max(1, target_years - 1))
  return math.floor(start_year + (game_year - 1) * step + 1e-6)
end

function M.compute_unlock_game_year(intro_year, start_year, pace, end_year)
  start_year = tonumber(start_year) or 1950
  intro_year = tonumber(intro_year) or start_year
  end_year = tonumber(end_year) or 2030
  if intro_year <= start_year then
    return 1
  end
  if pace == "realistic" then
    return 1 + math.ceil(intro_year - start_year)
  end
  local target_years = M.PACE_YEARS[pace] or 40
  local span = math.max(1, end_year - start_year)
  local step = math.max(1.0, span / math.max(1, target_years - 1))
  return 1 + math.ceil((intro_year - start_year) / step - 1e-9)
end

local function compare_segment_protection(a, b)
  if a.retire ~= b.retire then
    return a.retire > b.retire
  end
  if a.intro ~= b.intro then
    return a.intro > b.intro
  end
  return a.seed_key < b.seed_key
end

--- Pure catalog evaluation function.
--- Evaluates desired catalog_active flags only for models present in both aircraft_types and timeline.AIRCRAFT.
function M.evaluate_catalog(aircraft_types, timeline, game_year, settings)
  local cfg = normalize_settings(settings)
  local start_year = tonumber(cfg.starting_era) or 1950
  local timeline_aircraft = (timeline and timeline.AIRCRAFT) or {}
  local types_list = type(aircraft_types) == "table" and aircraft_types or {}

  -- Dynamically extend the timeline horizon when companion packs (e.g. Hangar Expansion Modern up to 2035) are present.
  local end_year = tonumber(timeline and timeline.TIMELINE_END_YEAR) or 2030
  for _, model in ipairs(types_list) do
    local key = model and model.seed_key
    if type(key) == "string" and key ~= "" then
      local entry = timeline_aircraft[key]
      if type(entry) == "table" and type(entry.intro) == "number" and entry.intro > end_year then
        end_year = entry.intro
      end
    end
  end

  local effective_year = M.compute_effective_year(game_year, start_year, cfg.timeline_pace, end_year)

  local desired = {}
  local segment_protected = {}
  local managed = {}
  local seen_keys = {}
  local by_segment = {}
  local detected_packs = { classics = 0, modern = 0 }

  for _, model in ipairs(types_list) do
    local key = model and model.seed_key
    if type(key) == "string" and key ~= "" and not seen_keys[key] then
      local entry = timeline_aircraft[key]
      if type(entry) == "table" and type(entry.intro) == "number" then
        seen_keys[key] = true
        if entry.pack == "classics" then
          detected_packs.classics = detected_packs.classics + 1
        elseif entry.pack == "modern" then
          detected_packs.modern = detected_packs.modern + 1
        end
        local intro = entry.intro
        local retire = type(entry.retire) == "number" and entry.retire or nil
        local is_unlocked = cfg.unlock_all or (intro <= effective_year)
        local is_retired = (not cfg.unlock_all) and cfg.enable_retirement and is_unlocked and (retire ~= nil) and (retire < effective_year)
        local is_active = is_unlocked and (not is_retired)

        desired[key] = is_active

        local rec = {
          seed_key = key,
          intro = intro,
          retire = retire,
          unlocked = is_unlocked,
          segment = type(model.segment) == "string" and model.segment or "",
        }
        managed[#managed + 1] = rec

        if (not cfg.unlock_all) and cfg.enable_retirement and is_unlocked and rec.segment ~= "" then
          local bucket = by_segment[rec.segment]
          if not bucket then
            bucket = {}
            by_segment[rec.segment] = bucket
          end
          bucket[#bucket + 1] = rec
        end
      end
    end
  end

  if (not cfg.unlock_all) and cfg.enable_retirement then
    for _, bucket in pairs(by_segment) do
      local has_active = false
      for _, rec in ipairs(bucket) do
        if desired[rec.seed_key] then
          has_active = true
          break
        end
      end
      if not has_active and #bucket > 0 then
        table.sort(bucket, compare_segment_protection)
        local winner = bucket[1]
        desired[winner.seed_key] = true
        segment_protected[winner.seed_key] = true
      end
    end
  end

  local counts = {
    total_managed = #managed,
    active = 0,
    locked = 0,
    retired = 0,
  }

  for _, rec in ipairs(managed) do
    if desired[rec.seed_key] then
      counts.active = counts.active + 1
    elseif not rec.unlocked then
      counts.locked = counts.locked + 1
    else
      counts.retired = counts.retired + 1
    end
  end

  return {
    desired = desired,
    effective_year = effective_year,
    end_year = end_year,
    counts = counts,
    segment_protected = segment_protected,
    detected_packs = detected_packs,
  }
end

local function trim_history(list, max_len)
  local n = #list
  if n <= max_len then
    return
  end
  local offset = n - max_len
  for i = 1, max_len do
    list[i] = list[i + offset]
  end
  for i = max_len + 1, n do
    list[i] = nil
  end
end

function M.ensure_state()
  if not game then
    return {}
  end
  if type(game.state) ~= "table" then
    game.state = {}
  end
  local s = game.state
  if type(s.schema_version) ~= "number" then
    s.schema_version = 1
  end
  if type(s.known_active) ~= "table" then
    s.known_active = {}
  end
  if type(s.recent_unlocks) ~= "table" then
    s.recent_unlocks = {}
  else
    trim_history(s.recent_unlocks, MAX_RECENT_HISTORY)
  end
  if type(s.recent_retired) ~= "table" then
    s.recent_retired = {}
  else
    trim_history(s.recent_retired, MAX_RECENT_HISTORY)
  end
  if not VALID_VIEWS[s.panel_view] then
    s.panel_view = "upcoming"
  end
  if not VALID_SEGMENTS[s.panel_segment] then
    s.panel_segment = "all"
  end
  if type(s.news_week) ~= "number" then
    s.news_week = -1
  end
  if type(s.news_posted_this_week) ~= "number" then
    s.news_posted_this_week = 0
  end
  return s
end

local function current_week()
  if game and type(game.week) == "function" then
    return tonumber(game.week()) or 0
  end
  return 0
end

local function post_news_guarded(state, headline, body)
  if not (game and game.news and type(game.news.post) == "function") then
    return false
  end
  local week = current_week()
  if state.news_week ~= week then
    state.news_week = week
    state.news_posted_this_week = 0
  end
  if state.news_posted_this_week >= MAX_NEWS_PER_WEEK then
    return false
  end
  local safe_headline = M.clamp_text(headline, MAX_HEADLINE_BYTES)
  local safe_body = M.clamp_text(body, MAX_BODY_BYTES)
  if safe_headline == "" or safe_body == "" then
    return false
  end
  state.news_posted_this_week = state.news_posted_this_week + 1
  local ok, why = game.news.post({
    headline = safe_headline,
    body = safe_body,
  })
  if not ok and game.log then
    game.log("news.post refused: " .. tostring(why))
  end
  return ok == true
end

local function format_model_line(item)
  local name = item.name or item.seed_key
  local mfg = item.manufacturer
  local prefix = (type(mfg) == "string" and mfg ~= "") and (mfg .. " " .. name) or name
  local seats = math.floor(tonumber(item.seats) or 0)
  local range_km = math.floor((tonumber(item.range_km) or 0) + 0.5)
  local seg = M.format_segment(item.segment)
  return string.format("- %s (%s, %d seats, %d km)", prefix, seg, seats, range_km)
end

local function unlock_bucket_for_segment(segment)
  if segment == "commuter_very_small" or segment == "small_regional" or segment == "large_regional" then
    return 1, "Regional & Commuter"
  elseif segment == "single_aisle" then
    return 2, "Single-Aisle Airliners"
  end
  return 3, "Widebody & Heavy Airliners"
end

local function post_initial_news(state, game_year, eval_result, settings)
  local pace_label = M.format_pace(settings.timeline_pace)
  local era_label = M.format_era(settings.starting_era)
  local c = eval_result.counts

  if settings.unlock_all then
    local headline = "Ages of Aviation: Sandbox Mode Active"
    local body = string.format(
      "All %d historical aircraft models are unlocked in the catalog from Game Year %d. Switch off Sandbox Mode anytime in Mod Settings to restore chronological progression.",
      c.total_managed,
      game_year
    )
    post_news_guarded(state, headline, body)
    return
  end

  local headline = string.format("Aviation Era Opens: %d Fleet Available", eval_result.effective_year)
  local retire_note = settings.enable_retirement
    and "Production retirement is enabled (at least one model per unlocked segment remains available)."
    or "Production retirement is off; unlocked aircraft remain available indefinitely."
  local body = string.format(
    "Campaign begins in %s (Era Year %d, Game Year %d) at %s pace. %d of %d managed aircraft models are immediately open for order, with %d future models slated for later introduction. %s Open the Ages of Aviation Timeline panel to track upcoming deliveries.",
    era_label,
    eval_result.effective_year,
    game_year,
    pace_label,
    c.active,
    c.total_managed,
    c.locked,
    retire_note
  )
  post_news_guarded(state, headline, body)
end

local function build_group_digest_story(group_title, items, effective_year, game_year)
  local lines = {}
  lines[1] = string.format(
    "%d models entered service in %s (Era Year %d, Game Year %d):",
    #items,
    group_title,
    effective_year,
    game_year
  )
  for _, item in ipairs(items) do
    lines[#lines + 1] = format_model_line(item)
  end
  local headline = string.format("%s: %d New Models (%d)", group_title, #items, effective_year)
  return headline, table.concat(lines, "\n")
end

local function post_yearly_news(state, game_year, eval_result, newly_unlocked, newly_retired)
  local week = current_week()
  if state.news_week ~= week then
    state.news_week = week
    state.news_posted_this_week = 0
  end
  local budget = math.max(0, MAX_NEWS_PER_WEEK - state.news_posted_this_week)
  if budget <= 0 then
    return
  end

  local u_count = #newly_unlocked
  local r_count = #newly_retired
  if u_count == 0 and r_count == 0 then
    return
  end

  -- Reserve space for retirement news when retirements occurred.
  local retire_slots = 0
  if r_count > 0 then
    if u_count == 0 then
      retire_slots = (r_count > 6 and budget >= 2) and 2 or 1
    elseif budget >= 2 then
      retire_slots = 1
    end
  end
  local unlock_budget = budget - retire_slots

  if u_count > 0 and unlock_budget > 0 then
    if u_count <= 3 and u_count <= unlock_budget then
      for _, item in ipairs(newly_unlocked) do
        local mfg = (type(item.manufacturer) == "string" and item.manufacturer ~= "") and item.manufacturer or "Manufacturer"
        local name = item.name or item.seed_key
        local seats = math.floor(tonumber(item.seats) or 0)
        local range_km = math.floor((tonumber(item.range_km) or 0) + 0.5)
        local speed = math.floor((tonumber(item.cruise_speed_kph) or 0) + 0.5)
        local headline = string.format("New Aircraft Certified: %s (%d)", name, eval_result.effective_year)
        local body = string.format(
          "%s has launched the %s (%s) into commercial service for Era Year %d (Game Year %d). Specs: %d seats, %d km range, %d kph cruise.",
          mfg,
          name,
          M.format_segment(item.segment),
          eval_result.effective_year,
          game_year,
          seats,
          range_km,
          speed
        )
        post_news_guarded(state, headline, body)
      end
    else
      -- Group into 1..min(3, unlock_budget) digest stories.
      local max_groups = math.min(3, unlock_budget)
      if max_groups == 1 then
        local lines = {
          string.format(
            "%d new aircraft models entered service for Era Year %d (Game Year %d):",
            u_count,
            eval_result.effective_year,
            game_year
          ),
        }
        for _, item in ipairs(newly_unlocked) do
          lines[#lines + 1] = format_model_line(item)
        end
        local headline = string.format("%d Aircraft Enter Service (%d)", u_count, eval_result.effective_year)
        post_news_guarded(state, headline, table.concat(lines, "\n"))
      else
        local buckets = {
          { title = "Regional & Commuter", items = {} },
          { title = "Single-Aisle Airliners", items = {} },
          { title = "Widebody & Heavy Airliners", items = {} },
        }
        for _, item in ipairs(newly_unlocked) do
          local idx = unlock_bucket_for_segment(item.segment)
          local list = buckets[idx].items
          list[#list + 1] = item
        end

        local non_empty = {}
        for _, b in ipairs(buckets) do
          if #b.items > 0 then
            non_empty[#non_empty + 1] = b
          end
        end

        while #non_empty > max_groups do
          -- Merge the smallest bucket into the second-smallest bucket.
          table.sort(non_empty, function(a, b)
            return #a.items < #b.items
          end)
          local smallest = table.remove(non_empty, 1)
          local target = non_empty[1]
          target.title = "New Commercial Aircraft"
          for _, item in ipairs(smallest.items) do
            target.items[#target.items + 1] = item
          end
        end

        for _, b in ipairs(non_empty) do
          local h, body = build_group_digest_story(b.title, b.items, eval_result.effective_year, game_year)
          post_news_guarded(state, h, body)
        end
      end
    end
  end

  if r_count > 0 then
    local remaining = math.max(0, MAX_NEWS_PER_WEEK - state.news_posted_this_week)
    if remaining <= 0 then
      return
    end
    local splits = (remaining >= 2 and r_count > 6 and u_count == 0) and 2 or 1
    if splits == 1 then
      local lines = {
        string.format(
          "%d aircraft model%s ended new factory production in Era Year %d (Game Year %d). Existing fleet aircraft remain operable:",
          r_count,
          r_count == 1 and "" or "s",
          eval_result.effective_year,
          game_year
        ),
      }
      for _, item in ipairs(newly_retired) do
        lines[#lines + 1] = format_model_line(item)
      end
      local headline
      if r_count == 1 then
        headline = string.format("Production Ends: %s (%d)", newly_retired[1].name or newly_retired[1].seed_key, eval_result.effective_year)
      else
        headline = string.format("Production Wrap-Up: %d Models Retired (%d)", r_count, eval_result.effective_year)
      end
      post_news_guarded(state, headline, table.concat(lines, "\n"))
    else
      local mid = math.ceil(r_count / 2)
      local part1 = {}
      local part2 = {}
      for i = 1, r_count do
        if i <= mid then
          part1[#part1 + 1] = newly_retired[i]
        else
          part2[#part2 + 1] = newly_retired[i]
        end
      end
      for part_idx, items in ipairs({ part1, part2 }) do
        local lines = {
          string.format(
            "Production ceased in Era Year %d (Game Year %d) — Part %d/2 (existing aircraft remain operable):",
            eval_result.effective_year,
            game_year,
            part_idx
          ),
        }
        for _, item in ipairs(items) do
          lines[#lines + 1] = format_model_line(item)
        end
        local headline = string.format("Production Wrap-Up (%d/2): %d Retired (%d)", part_idx, #items, eval_result.effective_year)
        post_news_guarded(state, headline, table.concat(lines, "\n"))
      end
    end
  end
end

function M.reconcile(opts)
  opts = opts or {}
  local state = M.ensure_state()
  local settings = M.get_settings()
  local timeline = M.get_effective_timeline(settings)
  local game_year = math.max(1, math.floor((game and type(game.year) == "function" and tonumber(game.year())) or 1))
  local aircraft_types = (game and type(game.aircraft_types) == "function" and game.aircraft_types()) or {}

  local eval_result = M.evaluate_catalog(aircraft_types, timeline, game_year, settings)
  local desired = eval_result.desired

  local by_key = {}
  for _, model in ipairs(aircraft_types) do
    if model and type(model.seed_key) == "string" and model.seed_key ~= "" then
      by_key[model.seed_key] = model
    end
  end

  local newly_unlocked = {}
  local newly_retired = {}

  -- Deterministic iteration over managed aircraft in catalog order.
  for _, model in ipairs(aircraft_types) do
    local key = model and model.seed_key
    if type(key) == "string" and desired[key] ~= nil then
      local target = desired[key]
      if model.catalog_active ~= target then
        if game and game.catalog and type(game.catalog.set_active) == "function" then
          local ok, why = game.catalog.set_active(key, target)
          if not ok and game.log then
            game.log("catalog.set_active failed for " .. key .. ": " .. tostring(why))
          end
        end
      end

      local prev = state.known_active[key]
      if prev == false and target == true then
        local rec = {
          seed_key = key,
          name = model.name or key,
          manufacturer = model.manufacturer or "",
          segment = model.segment or "",
          seats = model.seats or 0,
          range_km = model.range_km or 0,
          cruise_speed_kph = model.cruise_speed_kph or 0,
          game_year = game_year,
          effective_year = eval_result.effective_year,
        }
        newly_unlocked[#newly_unlocked + 1] = rec
        state.recent_unlocks[#state.recent_unlocks + 1] = {
          seed_key = rec.seed_key,
          name = rec.name,
          manufacturer = rec.manufacturer,
          game_year = game_year,
          effective_year = eval_result.effective_year,
        }
      elseif prev == true and target == false then
        local rec = {
          seed_key = key,
          name = model.name or key,
          manufacturer = model.manufacturer or "",
          segment = model.segment or "",
          seats = model.seats or 0,
          range_km = model.range_km or 0,
          cruise_speed_kph = model.cruise_speed_kph or 0,
          game_year = game_year,
          effective_year = eval_result.effective_year,
        }
        newly_retired[#newly_retired + 1] = rec
        state.recent_retired[#state.recent_retired + 1] = {
          seed_key = rec.seed_key,
          name = rec.name,
          manufacturer = rec.manufacturer,
          game_year = game_year,
          effective_year = eval_result.effective_year,
        }
      end
      state.known_active[key] = target
    end
  end

  -- Clean up any stale keys in known_active that are no longer managed.
  for key, _ in pairs(state.known_active) do
    if desired[key] == nil or by_key[key] == nil then
      state.known_active[key] = nil
    end
  end

  trim_history(state.recent_unlocks, MAX_RECENT_HISTORY)
  trim_history(state.recent_retired, MAX_RECENT_HISTORY)

  if opts.announce and settings.post_news then
    if opts.is_initial then
      post_initial_news(state, game_year, eval_result, settings)
    else
      post_yearly_news(state, game_year, eval_result, newly_unlocked, newly_retired)
    end
  end

  state.last_year = game_year

  return {
    effective_year = eval_result.effective_year,
    end_year = eval_result.end_year,
    counts = eval_result.counts,
    newly_unlocked = newly_unlocked,
    newly_retired = newly_retired,
    segment_protected = eval_result.segment_protected,
    detected_packs = eval_result.detected_packs,
  }
end

local VANILLA_CASH_PROFILES = {
  ["1935"] = { scale = 0.08, min_cash = 1500000, max_cash = 3000000 },
  ["1950"] = { scale = 0.12, min_cash = 3000000, max_cash = 6000000 },
  ["1958"] = { scale = 0.25, min_cash = 6000000, max_cash = 14000000 },
}

local function find_player_airline()
  if not (game and type(game.airlines) == "function") then
    return nil
  end
  local ok, airlines = pcall(game.airlines)
  if not ok or type(airlines) ~= "table" then
    return nil
  end
  for _, a in ipairs(airlines) do
    if a and a.is_player then
      return a
    end
  end
  return nil
end

--- Scales down vanilla starting scenario cash and startup loans once per world
--- so early-era starts match ~$1M-$4M propliner prices.
--- Skips custom Ages of Aviation scenarios ("aoa_*") and 1980+ starts.
function M.maybe_rebalance_vanilla_cash()
  local state = M.ensure_state()
  if state.aoa_cash_adjusted then
    return false, "already_adjusted"
  end

  local settings = M.get_settings()
  if not settings.rebalance_vanilla_cash then
    state.aoa_cash_adjusted = true
    return false, "disabled"
  end

  local scenario_id = nil
  if game and game.scenario and type(game.scenario.current) == "function" then
    local ok, cur = pcall(game.scenario.current)
    if ok and type(cur) == "string" and cur ~= "" then
      scenario_id = cur
    end
  end

  -- Wait until HQ / founding scenario has actually been chosen.
  if not scenario_id then
    return false, "no_scenario"
  end

  -- Never modify custom Ages of Aviation scenarios.
  if string.sub(scenario_id, 1, 4) == "aoa_" then
    state.aoa_cash_adjusted = true
    return false, "custom_scenario"
  end

  local profile = VANILLA_CASH_PROFILES[tostring(settings.starting_era)]
  if not profile then
    state.aoa_cash_adjusted = true
    return false, "era_unscaled"
  end

  local player = find_player_airline()
  if not player or type(player.balance) ~= "number" or player.balance <= profile.min_cash then
    state.aoa_cash_adjusted = true
    return false, "no_adjustment_needed"
  end

  local balance = player.balance
  local target_cash = math.floor(balance * profile.scale + 0.5)
  if target_cash < profile.min_cash then
    target_cash = profile.min_cash
  elseif target_cash > profile.max_cash then
    target_cash = profile.max_cash
  end
  if target_cash >= balance then
    state.aoa_cash_adjusted = true
    return false, "within_cap"
  end

  local deduct = math.floor(balance - target_cash)
  local ratio = target_cash / balance

  local ok_charge, why_charge = false, "charge_unavailable"
  if game and game.player and type(game.player.charge) == "function" and deduct > 0 then
    ok_charge, why_charge = game.player.charge(deduct, "Ages of Aviation: era-scaled starting cash (" .. tostring(settings.starting_era) .. ")")
    if not ok_charge then
      if game.log then
        game.log("Could not adjust vanilla starting cash: " .. tostring(why_charge))
      end
      return false, tostring(why_charge)
    end
  else
    return false, "charge_unavailable"
  end

  -- Proportionally forgive startup loans so leveraged vanilla scenarios do not bankrupt immediately.
  if game and type(game.loans) == "function" and game.player and type(game.player.forgive_loan) == "function" then
    local ok_loans, loans = pcall(game.loans, player.id)
    if ok_loans and type(loans) == "table" then
      for _, loan in ipairs(loans) do
        local principal = tonumber(loan and (loan.principal_outstanding or loan.principal_original)) or 0
        if loan and loan.id and principal > 0 then
          local keep = math.floor(principal * ratio + 0.5)
          local forgive = math.floor(principal - keep)
          if forgive > 0 then
            pcall(game.player.forgive_loan, loan.id, "Ages of Aviation: era-scaled loan adjustment", forgive)
          end
        end
      end
    end
  end

  state.aoa_cash_adjusted = true
  state.aoa_adjusted_scenario = scenario_id
  state.aoa_adjusted_deducted = deduct
  state.aoa_adjusted_target = target_cash

  if game and game.log then
    local after_player = find_player_airline()
    local after_bal = after_player and after_player.balance or "unknown"
    game.log(string.format(
      "Adjusted vanilla scenario '%s' for era %s: before=$%d deducted=$%d target=$%d after=$%s (ratio %.2f)",
      scenario_id, tostring(settings.starting_era), balance, deduct, target_cash, tostring(after_bal), ratio
    ))
  end
  return true, deduct
end

--- Safety pass on week 1 in case Flightline overwrote the founding balance after headquarters_founded.
function M.ensure_vanilla_cash_applied()
  local state = M.ensure_state()
  if not state.aoa_cash_adjusted or not state.aoa_adjusted_target then
    return false
  end
  if state.aoa_cash_verified then
    return false
  end
  local settings = M.get_settings()
  if not settings.rebalance_vanilla_cash then
    state.aoa_cash_verified = true
    return false
  end
  local player = find_player_airline()
  if not player or type(player.balance) ~= "number" then
    return false
  end
  local target = tonumber(state.aoa_adjusted_target) or 0
  if target > 0 and player.balance > target * 1.5 and (game.year() or 1) == 1 then
    local deduct = math.floor(player.balance - target)
    if deduct > 0 and game and game.player and type(game.player.charge) == "function" then
      local ok, why = game.player.charge(deduct, "Ages of Aviation: era-scaled starting cash (" .. tostring(settings.starting_era) .. ")")
      if ok and game.log then
        game.log(string.format("Re-applied vanilla cash adjustment on week start: deducted $%d (target $%d)", deduct, target))
      elseif not ok and game.log then
        game.log("Could not re-apply vanilla cash adjustment: " .. tostring(why))
      end
    end
  end
  state.aoa_cash_verified = true
  return true
end

local ERA_COST_CURVES = {
  ["cost.crew"]                 = { { 1935, 0.42 }, { 1950, 0.50 }, { 1958, 0.57 }, { 1972, 0.68 }, { 1990, 0.81 }, { 2010, 0.92 }, { 2030, 1.00 } },
  ["cost.maintenance"]          = { { 1935, 0.52 }, { 1950, 0.59 }, { 1958, 0.65 }, { 1972, 0.74 }, { 1990, 0.85 }, { 2010, 0.94 }, { 2030, 1.00 } },
  ["airport.movement_fees"]     = { { 1935, 0.38 }, { 1950, 0.47 }, { 1958, 0.54 }, { 1972, 0.66 }, { 1990, 0.80 }, { 2010, 0.91 }, { 2030, 1.00 } },
  ["airport.passenger_charges"] = { { 1935, 0.38 }, { 1950, 0.47 }, { 1958, 0.54 }, { 1972, 0.66 }, { 1990, 0.80 }, { 2010, 0.91 }, { 2030, 1.00 } },
  ["fuel.price"]                = { { 1935, 0.65 }, { 1950, 0.72 }, { 1958, 0.76 }, { 1972, 0.83 }, { 1990, 0.90 }, { 2010, 0.96 }, { 2030, 1.00 } },
  ["cost.base_upkeep"]          = { { 1935, 0.42 }, { 1950, 0.50 }, { 1958, 0.57 }, { 1972, 0.68 }, { 1990, 0.81 }, { 2010, 0.92 }, { 2030, 1.00 } },
  ["cost.base_build"]           = { { 1935, 0.42 }, { 1950, 0.50 }, { 1958, 0.57 }, { 1972, 0.68 }, { 1990, 0.81 }, { 2010, 0.92 }, { 2030, 1.00 } },
  ["aircraft.lease_rate"]       = { { 1935, 0.50 }, { 1950, 0.58 }, { 1958, 0.64 }, { 1972, 0.73 }, { 1990, 0.84 }, { 2010, 0.93 }, { 2030, 1.00 } },
  ["demand.passengers"]         = { { 1935, 0.50 }, { 1950, 0.65 }, { 1958, 0.74 }, { 1972, 0.88 }, { 1990, 1.07 }, { 2010, 1.29 }, { 2030, 1.50 } },
}

local function compute_effective_year_continuous(week, start_year, pace, end_year)
  local w = math.max(1, tonumber(week) or 1)
  local elapsed_years = (w - 1) / 52.0
  local sy = tonumber(start_year) or 1950
  local ey = tonumber(end_year) or 2030
  if pace == "realistic" then
    return sy + elapsed_years
  end
  local target_years = M.PACE_YEARS[pace] or 40
  local span = math.max(1, ey - sy)
  local step = math.max(1.0, span / math.max(1, target_years - 1))
  return sy + elapsed_years * step
end

local function interpolate_curve(points, year)
  if year <= points[1][1] then
    return points[1][2]
  end
  for i = 2, #points do
    local x0, y0 = points[i - 1][1], points[i - 1][2]
    local x1, y1 = points[i][1], points[i][2]
    if year <= x1 then
      local t = (year - x0) / math.max(1, x1 - x0)
      return y0 + (y1 - y0) * t
    end
  end
  return points[#points][2]
end

function M.compute_era_cost_multiplier(effective_year, knob)
  local curve = ERA_COST_CURVES[knob]
  if not curve then
    return 1.0
  end
  return interpolate_curve(curve, tonumber(effective_year) or 2030)
end

--- Registers smooth weekly year-based cost multiplier formulas using Flightline's game.formula API.
--- Automatically adapts to the player's Starting Era and Campaign Pace (20/40/60/~80y).
function M.register_era_cost_formulas()
  if not (game and type(game.formula) == "function") then
    return
  end
  for knob, _ in pairs(ERA_COST_CURVES) do
    local ok, why = game.formula(knob, function(ctx)
      local settings = M.get_settings()
      if not settings.era_cost_scaling then
        return 1.0
      end
      local week = math.max(1, math.floor(tonumber(ctx and ctx.week) or 1))
      local start_year = tonumber(settings.starting_era) or 1950
      local timeline = M.get_effective_timeline(settings)
      local end_year = tonumber(timeline and timeline.TIMELINE_END_YEAR) or 2030
      local eff_year = compute_effective_year_continuous(week, start_year, settings.timeline_pace, end_year)
      return M.compute_era_cost_multiplier(eff_year, knob)
    end)
    if not ok and game.log then
      game.log("Could not register formula for " .. knob .. ": " .. tostring(why))
    end
  end
end

--- Rebates the era-scaled portion of any factory cabin surcharge detected on player aircraft orders.
--- Compares order.purchase_price against catalog model.price (zero exploit if no surcharge is present).
function M.maybe_rebate_cabin_surcharge(event)
  local settings = M.get_settings()
  if not settings.era_cost_scaling then
    return false, "disabled"
  end
  if not (event and event.order_id) then
    return false, "no_order_id"
  end
  local player = find_player_airline()
  if not player or (event.airline_id ~= nil and event.airline_id ~= player.id) then
    return false, "not_player"
  end

  local state = M.ensure_state()
  if type(state.rebated_orders) ~= "table" then
    state.rebated_orders = {}
  end
  local order_key = tostring(event.order_id)
  if state.rebated_orders[order_key] then
    return false, "already_rebated"
  end

  if not (game and type(game.orders) == "function" and type(game.aircraft_types) == "function") then
    return false, "api_unavailable"
  end

  local ok_orders, orders = pcall(game.orders, player.id)
  if not ok_orders or type(orders) ~= "table" then
    return false, "orders_unavailable"
  end
  local order = nil
  for _, o in ipairs(orders) do
    if o and tostring(o.id) == order_key then
      order = o
      break
    end
  end
  if not order then
    return false, "order_not_found"
  end

  local type_id = event.type_id or order.type_id
  local ok_types, types = pcall(game.aircraft_types)
  if not ok_types or type(types) ~= "table" then
    return false, "types_unavailable"
  end
  local model = nil
  for _, m in ipairs(types) do
    if m and m.id == type_id then
      model = m
      break
    end
  end
  if not model then
    return false, "model_not_found"
  end

  local purchase_price = tonumber(order.purchase_price) or 0
  local list_price = tonumber(model.price) or 0
  local surcharge = purchase_price - list_price

  local week = math.max(1, math.floor(tonumber(event.week or (game.week and game.week())) or 1))
  local start_year = tonumber(settings.starting_era) or 1950
  local timeline = M.get_effective_timeline(settings)
  local end_year = tonumber(timeline and timeline.TIMELINE_END_YEAR) or 2030
  local eff_year = compute_effective_year_continuous(week, start_year, settings.timeline_pace, end_year)
  local era_mult = M.compute_era_cost_multiplier(eff_year, "cost.base_build")
  local discount = math.max(0.0, math.min(0.65, 1.0 - era_mult))

  state.rebated_orders[order_key] = true

  if surcharge <= 0 or discount <= 0.01 then
    if game.log then
      game.log(string.format(
        "aircraft_ordered %s (%s): purchase=$%d list=$%d surcharge=$%d era=%.1f mult=%.2f (no rebate)",
        order_key, tostring(model.name or model.seed_key), purchase_price, list_price, surcharge, eff_year, era_mult
      ))
    end
    return false, "no_surcharge"
  end

  local rebate = math.floor(surcharge * discount + 0.5)
  if rebate <= 0 then
    return false, "zero_rebate"
  end

  if game.player and type(game.player.grant_cash) == "function" then
    local reason = string.format(
      "Ages of Aviation: %d%% era cabin rebate (%s, Y%d)",
      math.floor(discount * 100 + 0.5),
      tostring(model.name or model.seed_key),
      math.floor(eff_year + 0.5)
    )
    local ok, why = game.player.grant_cash(rebate, reason)
    if game.log then
      if ok then
        game.log(string.format(
          "aircraft_ordered %s (%s): purchase=$%d list=$%d surcharge=$%d era=%.1f discount=%d%% rebate=$%d",
          order_key, tostring(model.name or model.seed_key), purchase_price, list_price, surcharge,
          eff_year, math.floor(discount * 100 + 0.5), rebate
        ))
      else
        game.log("Cabin rebate grant failed for order " .. order_key .. ": " .. tostring(why))
      end
    end
    return ok == true, rebate
  end
  return false, "grant_unavailable"
end

function M.migrate(previous_version, version)
  local state = M.ensure_state()
  state.schema_version = 1
  if game and game.log then
    game.log("Migrated Ages of Aviation state from " .. tostring(previous_version) .. " to " .. tostring(version))
  end
  return state
end

return M
