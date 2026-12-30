import * as flightline from "./flightline.js";
import { BASE_END_YEAR, TIMELINE_DATA } from "./timeline_data.js";

const PACE_YEARS = { arcade: 20, casual: 40, standard: 60 };
const PACE_LABELS = {
  arcade: "Arcade · 20y",
  casual: "Casual · 40y",
  standard: "Standard · 60y",
  realistic: "Realistic · 1:1",
};
const SEGMENT_ORDER = [
  "commuter_very_small",
  "small_regional",
  "large_regional",
  "single_aisle",
  "small_widebody",
  "large_widebody",
  "very_large",
];
const SEGMENT_LABELS = {
  commuter_very_small: "Commuter",
  small_regional: "Small Regional",
  large_regional: "Large Regional",
  single_aisle: "Single-Aisle",
  small_widebody: "Small Widebody",
  large_widebody: "Large Widebody",
  very_large: "Very Large",
};

const ERAS = [
  { id: "pioneer", title: "Pioneer & Propliners", from: 1928, to: 1957 },
  { id: "jet-dawn", title: "Jet Dawn", from: 1958, to: 1969 },
  { id: "widebody", title: "Widebody & Supersonic", from: 1970, to: 1987 },
  { id: "glass", title: "Glass Cockpit", from: 1988, to: 2006 },
  { id: "composite", title: "Composites & NEO/MAX", from: 2007, to: 2025 },
  { id: "nextgen", title: "Next-Gen Horizon", from: 2026, to: 2040 },
];

const uiState = {
  tab: "ledger",
  sortKey: "unlockY0",
  sortDir: "asc",
  search: "",
  mfg: "all",
  segment: "all",
  status: "all",
  source: "all",
  eraId: "all",
  selectedY0: null,
  minSeats: 0,
  minRange: 0,
};

let appData = {
  week: 1,
  gameYear: 1,
  startYear: 1950,
  endYear: BASE_END_YEAR,
  pace: "casual",
  enableRetirement: false,
  unlockAll: false,
  manageHE: true,
  effectiveYear: 1950,
  models: [],
  counts: { total: 0, active: 0, locked: 0, retired: 0 },
  packs: { classics: 0, modern: 0 },
};

const $ = (id) => document.getElementById(id);

function esc(str) {
  return String(str ?? "")
    .replaceAll("&", "&amp;")
    .replaceAll("<", "&lt;")
    .replaceAll(">", "&gt;")
    .replaceAll('"', "&quot;");
}

function computeEffectiveYear(gameYear, startYear, pace, endYear) {
  const gy = Math.max(1, Math.floor(Number(gameYear) || 1));
  if (pace === "realistic") return Math.floor(startYear + (gy - 1));
  const targetYears = PACE_YEARS[pace] || 40;
  const span = Math.max(1, endYear - startYear);
  const step = Math.max(1.0, span / Math.max(1, targetYears - 1));
  return Math.floor(startYear + (gy - 1) * step + 1e-6);
}

function computeUnlockGameYear(introYear, startYear, pace, endYear) {
  if (introYear <= startYear) return 1;
  if (pace === "realistic") return 1 + Math.ceil(introYear - startYear);
  const targetYears = PACE_YEARS[pace] || 40;
  const span = Math.max(1, endYear - startYear);
  const step = Math.max(1.0, span / Math.max(1, targetYears - 1));
  return 1 + Math.ceil((introYear - startYear) / step - 1e-9);
}

function guessSegment(seats) {
  if (seats <= 19) return "commuter_very_small";
  if (seats <= 75) return "small_regional";
  if (seats <= 115) return "large_regional";
  if (seats <= 230) return "single_aisle";
  if (seats <= 300) return "small_widebody";
  if (seats <= 420) return "large_widebody";
  return "very_large";
}

function eraForYear(year) {
  return ERAS.find((e) => year >= e.from && year <= e.to) || ERAS[ERAS.length - 1];
}

const ERA_COST_CURVES = {
  "cost.crew": { label: "Crew / Staff", points: [[1935, 0.42], [1950, 0.50], [1958, 0.57], [1972, 0.68], [1990, 0.81], [2010, 0.92], [2030, 1.0]] },
  "cost.maintenance": { label: "Maintenance", points: [[1935, 0.52], [1950, 0.59], [1958, 0.65], [1972, 0.74], [1990, 0.85], [2010, 0.94], [2030, 1.0]] },
  "airport.movement_fees": { label: "Airport & ATC Fees", points: [[1935, 0.38], [1950, 0.47], [1958, 0.54], [1972, 0.66], [1990, 0.80], [2010, 0.91], [2030, 1.0]] },
  "airport.passenger_charges": { label: "Passenger Charges", points: [[1935, 0.38], [1950, 0.47], [1958, 0.54], [1972, 0.66], [1990, 0.80], [2010, 0.91], [2030, 1.0]] },
  "fuel.price": { label: "Fuel Price", points: [[1935, 0.65], [1950, 0.72], [1958, 0.76], [1972, 0.83], [1990, 0.90], [2010, 0.96], [2030, 1.0]] },
  "cost.base_upkeep": { label: "Base Upkeep", points: [[1935, 0.42], [1950, 0.50], [1958, 0.57], [1972, 0.68], [1990, 0.81], [2010, 0.92], [2030, 1.0]] },
  "cost.base_build": { label: "Base Build & Upgrades", points: [[1935, 0.42], [1950, 0.50], [1958, 0.57], [1972, 0.68], [1990, 0.81], [2010, 0.92], [2030, 1.0]] },
  "aircraft.lease_rate": { label: "Lease Rate", points: [[1935, 0.50], [1950, 0.58], [1958, 0.64], [1972, 0.73], [1990, 0.84], [2010, 0.93], [2030, 1.0]] },
  "demand.passengers": { label: "Passenger Demand", points: [[1935, 0.50], [1950, 0.65], [1958, 0.74], [1972, 0.88], [1990, 1.07], [2010, 1.29], [2030, 1.50]] },
};

function computeContinuousEffectiveYear(week, startYear, pace, endYear) {
  const elapsedYears = (Math.max(1, Number(week) || 1) - 1) / 52.0;
  if (pace === "realistic") return startYear + elapsedYears;
  const targetYears = PACE_YEARS[pace] || 40;
  const span = Math.max(1, endYear - startYear);
  const step = Math.max(1.0, span / Math.max(1, targetYears - 1));
  return startYear + elapsedYears * step;
}

function interpCurve(points, year) {
  if (year <= points[0][0]) return points[0][1];
  for (let i = 1; i < points.length; i++) {
    const [x0, y0] = points[i - 1];
    const [x1, y1] = points[i];
    if (year <= x1) return y0 + ((y1 - y0) * (year - x0)) / Math.max(1, x1 - x0);
  }
  return points[points.length - 1][1];
}

function unwrapSettings(raw) {
  if (!raw || typeof raw !== "object") return {};
  if (Array.isArray(raw)) {
    const out = {};
    for (const item of raw) {
      if (item && typeof item.key === "string" && "value" in item) out[item.key] = item.value;
    }
    return out;
  }
  for (const wrapper of ["settings", "values", "data", "ages-of-aviation"]) {
    const inner = raw[wrapper];
    if (inner && typeof inner === "object" && !Array.isArray(inner) && Object.keys(inner).length > 0) {
      return inner;
    }
  }
  return raw;
}

function readSetting(settings, key, fallback) {
  if (!settings || typeof settings !== "object") return fallback;
  if (settings[key] !== undefined && settings[key] !== null) return settings[key];
  const prefixed = `ages-of-aviation:${key}`;
  if (settings[prefixed] !== undefined && settings[prefixed] !== null) return settings[prefixed];
  const dotted = `ages-of-aviation.${key}`;
  if (settings[dotted] !== undefined && settings[dotted] !== null) return settings[dotted];
  return fallback;
}

function toBool(value, fallback) {
  if (typeof value === "boolean") return value;
  if (typeof value === "string") {
    const lower = value.trim().toLowerCase();
    if (lower === "true" || lower === "1") return true;
    if (lower === "false" || lower === "0") return false;
  }
  if (typeof value === "number") return value !== 0;
  return fallback;
}

async function loadGameData() {
  try {
    const [weekRes, catalogRes, settingsRes] = await Promise.all([
      flightline.read("week"),
      flightline.read("catalog"),
      flightline.read("settings").catch(() => ({})),
    ]);

    const week = Math.max(1, Number(weekRes?.week || 1));
    const gameYear = Math.floor((week - 1) / 52) + 1;
    const settings = unwrapSettings(settingsRes);

    const pace = String(readSetting(settings, "timeline_pace", "casual")).trim().toLowerCase();
    const startYear = Number(readSetting(settings, "starting_era", 1950)) || 1950;
    const enableRetirement = toBool(readSetting(settings, "enable_retirement", false), false);
    const unlockAll = toBool(readSetting(settings, "unlock_all", false), false);
    const manageHE = toBool(readSetting(settings, "manage_hangar_expansion", true), true);
    const eraCostScaling = toBool(readSetting(settings, "era_cost_scaling", true), true);
    const rebalanceVanillaCash = toBool(readSetting(settings, "rebalance_vanilla_cash", true), true);

    const validPace = PACE_YEARS[pace] || pace === "realistic" ? pace : "casual";
    const catalog = Array.isArray(catalogRes) ? catalogRes : [];

    const liveMap = new Map();
    for (const m of catalog) {
      if (m && m.seedKey) liveMap.set(m.seedKey, m);
    }

    // Auto-detect whether Real-World Names mod is active by checking live active models.
    let realHits = 0;
    let vanillaHits = 0;
    for (const [seedKey, live] of liveMap.entries()) {
      const entry = TIMELINE_DATA[seedKey];
      if (!entry || entry.pack || !entry.realName) continue;
      if (live.name === entry.realName && entry.realName !== entry.name) realHits++;
      else if (live.manufacturer === entry.realManufacturer && entry.realManufacturer !== entry.manufacturer) realHits++;
      else if (live.name === entry.name && entry.realName !== entry.name) vanillaHits++;
      else if (live.manufacturer === entry.manufacturer && entry.realManufacturer !== entry.manufacturer) vanillaHits++;
    }
    const useRealNames = realHits > 0 && realHits >= vanillaHits;

    const hasHEClassics = catalog.some((m) => TIMELINE_DATA[m.seedKey]?.pack === "classics");
    const hasHEModern = catalog.some((m) => TIMELINE_DATA[m.seedKey]?.pack === "modern");

    let endYear = BASE_END_YEAR;
    let classics = 0;
    let modern = 0;

    for (const [seedKey, entry] of Object.entries(TIMELINE_DATA)) {
      if (entry.pack === "classics" && (!manageHE || !hasHEClassics)) continue;
      if (entry.pack === "modern" && (!manageHE || !hasHEModern)) continue;
      if (entry.intro > endYear) endYear = entry.intro;
      if (entry.pack === "classics") classics++;
      if (entry.pack === "modern") modern++;
    }

    const effectiveYear = computeEffectiveYear(gameYear, startYear, validPace, endYear);

    const models = [];
    let active = 0;
    let locked = 0;
    let retired = 0;

    for (const [seedKey, entry] of Object.entries(TIMELINE_DATA)) {
      if (entry.pack === "classics" && (!manageHE || !hasHEClassics)) continue;
      if (entry.pack === "modern" && (!manageHE || !hasHEModern)) continue;

      const live = liveMap.get(seedKey) || null;
      const unlockGameYr = unlockAll
        ? 1
        : computeUnlockGameYear(entry.intro, startYear, validPace, endYear);
      const unlockY0 = unlockGameYr - 1;
      const retireY0 =
        typeof entry.retire === "number"
          ? computeUnlockGameYear(entry.retire + 1, startYear, validPace, endYear) - 1
          : null;

      let status = "active";
      let guarded = false;
      if (!unlockAll) {
        if (entry.intro > effectiveYear) {
          status = "upcoming";
        } else if (enableRetirement && typeof entry.retire === "number" && effectiveYear > entry.retire) {
          if (live && live.catalogActive) {
            status = "active";
            guarded = true;
          } else {
            status = "retired";
          }
        } else if (!live || !live.catalogActive) {
          status = "retired";
        }
      }

      if (status === "active") active++;
      else if (status === "upcoming") locked++;
      else retired++;

      const seats = live ? Math.floor(Number(live.seats) || 0) : (entry.seats || 0);
      const rangeKm = live ? Math.round(Number(live.rangeKm) || 0) : (entry.rangeKm || 0);
      const speed = live ? Math.round(Number(live.cruiseSpeedKph) || 0) : (entry.cruiseSpeedKph || 0);
      const segKey = entry.segment || (seats > 0 ? guessSegment(seats) : "unknown");
      const source = entry.pack || "vanilla";
      const eraObj = eraForYear(entry.intro);
      const eta = status === "upcoming" ? Math.max(0, unlockGameYr - gameYear) : status === "active" ? 0 : -1;

      const fallbackName = useRealNames ? (entry.realName || entry.name || seedKey) : (entry.name || seedKey);
      const fallbackMfg = useRealNames ? (entry.realManufacturer || entry.manufacturer || "") : (entry.manufacturer || "");

      models.push({
        seedKey,
        name: (live && live.name) || fallbackName,
        manufacturer: (live && live.manufacturer) || fallbackMfg,
        seats,
        rangeKm,
        speed,
        segmentKey: segKey,
        segment: SEGMENT_LABELS[segKey] || (segKey === "unknown" ? "—" : segKey),
        intro: entry.intro,
        retire: entry.retire ?? null,
        eraId: eraObj.id,
        unlockGameYr,
        unlockY0,
        retireY0,
        eta,
        status,
        guarded,
        source,
      });
    }

    appData = {
      week,
      gameYear,
      startYear,
      endYear,
      pace: validPace,
      enableRetirement,
      unlockAll,
      manageHE,
      eraCostScaling,
      rebalanceVanillaCash,
      effectiveYear,
      models,
      counts: { total: models.length, active, locked, retired },
      packs: { classics, modern },
    };

    populateFilterOptions();
    renderAll();
    const now = new Date();
    $("meta-clock").textContent = now.toLocaleTimeString([], { hour: "2-digit", minute: "2-digit", second: "2-digit" });
  } catch (err) {
    $("meta-clock").textContent = `Error: ${err.message || err}`;
  }
}

function populateFilterOptions() {
  const mfgSel = $("filter-mfg");
  const curMfg = mfgSel.value || uiState.mfg;
  const mfgs = [...new Set(appData.models.map((m) => m.manufacturer).filter(Boolean))].sort((a, b) =>
    a.localeCompare(b)
  );
  mfgSel.innerHTML =
    '<option value="all">All</option>' +
    mfgs.map((m) => `<option value="${esc(m)}">${esc(m)}</option>`).join("");
  if (mfgs.includes(curMfg)) mfgSel.value = curMfg;

  const segSel = $("filter-segment");
  const curSeg = segSel.value || uiState.segment;
  segSel.innerHTML =
    '<option value="all">All</option>' +
    SEGMENT_ORDER.map((k) => `<option value="${k}">${esc(SEGMENT_LABELS[k])}</option>`).join("");
  if (curSeg !== "all") segSel.value = curSeg;
}

function getFilteredModels(opts = {}) {
  const { ignoreYear = false, ignoreTab = false } = opts;
  const q = uiState.search.trim().toLowerCase();
  return appData.models.filter((m) => {
    if (!ignoreTab) {
      if (uiState.tab === "available" && m.status !== "active") return false;
      if (uiState.tab === "ledger" && uiState.status !== "all" && m.status !== uiState.status) return false;
    }
    if (uiState.eraId !== "all" && m.eraId !== uiState.eraId) return false;
    if (!ignoreYear && uiState.tab === "ledger" && uiState.selectedY0 !== null && m.unlockY0 !== uiState.selectedY0) {
      return false;
    }
    if (uiState.mfg !== "all" && m.manufacturer !== uiState.mfg) return false;
    if (uiState.segment !== "all" && m.segmentKey !== uiState.segment) return false;
    if (uiState.source !== "all" && m.source !== uiState.source) return false;
    if (m.seats < uiState.minSeats) return false;
    if (m.rangeKm < uiState.minRange) return false;
    if (q) {
      const hay = `${m.name} ${m.manufacturer} ${m.segment} ${m.intro} ${m.seedKey}`.toLowerCase();
      if (!hay.includes(q)) return false;
    }
    return true;
  });
}

function sortModels(list) {
  const key = uiState.sortKey;
  const dir = uiState.sortDir === "desc" ? -1 : 1;
  return [...list].sort((a, b) => {
    const va = a[key];
    const vb = b[key];
    if (typeof va === "string" && typeof vb === "string") {
      const cmp = va.localeCompare(vb);
      if (cmp !== 0) return cmp * dir;
    } else if (va !== vb) {
      return (va < vb ? -1 : 1) * dir;
    }
    if (a.intro !== b.intro) return a.intro - b.intro;
    return a.name.localeCompare(b.name);
  });
}

function statusHtml(status, guarded = false) {
  if (status === "active") {
    return guarded
      ? '<span class="status-tag status-active">Active · Guard</span>'
      : '<span class="status-tag status-active">Available</span>';
  }
  if (status === "upcoming") return '<span class="status-tag status-upcoming">Locked</span>';
  return '<span class="status-tag status-retired">Retired</span>';
}

function packHtml(source) {
  if (source === "classics") return '<span class="pack-tag">HE1</span>';
  if (source === "modern") return '<span class="pack-tag">HE2</span>';
  return "";
}

function renderHeader() {
  const { gameYear, week, effectiveYear, startYear, endYear, pace, enableRetirement, unlockAll, counts, packs } = appData;
  const unlocked = counts.total - counts.locked;
  const pct = counts.total > 0 ? Math.round((unlocked / counts.total) * 100) : 0;

  $("header-subtitle").textContent = unlockAll
    ? `Sandbox Override · All ${counts.total} Models Open`
    : `Historical Fleet Progression · ${startYear}–${endYear}`;
  $("dial-era").textContent = effectiveYear;
  $("kpi-year").textContent = `Y${gameYear - 1}`;
  $("kpi-week").textContent = `Yr ${gameYear} · W${((week - 1) % 52) + 1}`;
  $("kpi-active").textContent = counts.active;
  $("kpi-total").textContent = `of ${counts.total}`;
  $("kpi-locked").textContent = counts.locked;
  $("kpi-retired").textContent = `${counts.retired} retired`;
  $("ribbon-progress-text").textContent = `${unlocked} / ${counts.total} models unlocked (${pct}%)`;

  $("pace-badge").textContent = unlockAll ? "Sandbox" : PACE_LABELS[pace] || pace;
  $("pace-badge").className = `tag ${unlockAll ? "tag-warn" : "tag-brass"}`;
  $("era-badge").textContent = `Start ${startYear}`;
  $("retire-badge").textContent = enableRetirement ? "Retirement On" : "Retirement Off";
  $("retire-badge").className = `tag ${enableRetirement ? "tag-warn" : ""}`;

  const heTotal = packs.classics + packs.modern;
  const packBadge = $("pack-badge");
  if (heTotal > 0) {
    packBadge.classList.remove("hidden");
    packBadge.textContent = `+${heTotal} Hangar Expansion`;
  } else {
    packBadge.classList.add("hidden");
  }
}

function renderEraRibbon() {
  const ribbon = $("era-ribbon");
  const { effectiveYear } = appData;
  const segCount = ERAS.length;
  let needlePct = 0;

  const html = ERAS.map((era, idx) => {
    const eraModels = appData.models.filter((m) => m.eraId === era.id);
    const unlocked = eraModels.filter((m) => m.status !== "upcoming").length;
    const pct = eraModels.length ? Math.round((unlocked / eraModels.length) * 100) : 0;
    const activeClass = uiState.eraId === era.id ? " active" : "";

    if (effectiveYear >= era.from && effectiveYear <= era.to) {
      const within = (effectiveYear - era.from) / Math.max(1, era.to - era.from);
      needlePct = ((idx + within) / segCount) * 100;
    } else if (effectiveYear > era.to) {
      needlePct = ((idx + 1) / segCount) * 100;
    }

    return `<button type="button" class="era-seg${activeClass}" data-era="${era.id}">
      <div class="era-seg-years">${era.from}–${era.to}</div>
      <div class="era-seg-name">${esc(era.title)}</div>
      <div class="era-seg-count">${unlocked}/${eraModels.length} unlocked</div>
      <div class="era-seg-bar"><div class="era-seg-fill" style="width:${pct}%"></div></div>
    </button>`;
  }).join("");

  needlePct = Math.max(1.5, Math.min(98.5, needlePct));
  ribbon.innerHTML = `${html}<div class="now-needle" style="left:${needlePct.toFixed(1)}%"><span class="now-label">NOW</span></div>`;

  $("btn-clear-era").classList.toggle("hidden", uiState.eraId === "all");

  ribbon.querySelectorAll(".era-seg").forEach((btn) => {
    btn.addEventListener("click", () => {
      const id = btn.dataset.era;
      uiState.eraId = uiState.eraId === id ? "all" : id;
      uiState.selectedY0 = null;
      renderAll();
    });
  });
}

function renderYearRail() {
  const baseList = getFilteredModels({ ignoreYear: true });
  const groups = new Map();
  for (const m of baseList) {
    if (!groups.has(m.unlockY0)) groups.set(m.unlockY0, []);
    groups.get(m.unlockY0).push(m);
  }
  const curY0 = appData.gameYear - 1;
  const years = [...groups.keys()].sort((a, b) => a - b);

  $("btn-clear-year").classList.toggle("hidden", uiState.selectedY0 === null);

  const listEl = $("year-rail-list");
  if (years.length === 0) {
    listEl.innerHTML = '<div class="muted" style="padding:12px;font-size:11px">No years match</div>';
    return;
  }

  listEl.innerHTML = years
    .map((y0) => {
      const items = groups.get(y0);
      const minE = Math.min(...items.map((m) => m.intro));
      const maxE = Math.max(...items.map((m) => m.intro));
      const eraLbl = minE === maxE ? `${minE}` : `${minE}–${String(maxE).slice(-2)}`;
      const unlocked = y0 <= curY0 || appData.unlockAll;
      const cls = [
        "year-btn",
        unlocked ? "unlocked" : "",
        y0 === curY0 ? "current" : "",
        uiState.selectedY0 === y0 ? "active" : "",
      ].filter(Boolean).join(" ");
      return `<button type="button" class="${cls}" data-y0="${y0}">
        <span class="yr-code">Y${y0}</span>
        <span class="yr-era">${eraLbl}</span>
        <span class="yr-cnt">${items.length}</span>
      </button>`;
    })
    .join("");

  listEl.querySelectorAll(".year-btn").forEach((btn) => {
    btn.addEventListener("click", () => {
      const y0 = Number(btn.dataset.y0);
      uiState.selectedY0 = uiState.selectedY0 === y0 ? null : y0;
      renderLedger();
    });
  });
}

function renderLedger() {
  renderYearRail();
  const list = sortModels(getFilteredModels());
  const tbody = $("table-body");
  const empty = $("table-empty");

  const yrSuffix = uiState.selectedY0 !== null ? ` in Y${uiState.selectedY0}` : "";
  $("results-summary").textContent = `${list.length} of ${appData.counts.total} aircraft${yrSuffix}`;

  document.querySelectorAll("#aircraft-table thead th").forEach((th) => {
    const isSorted = th.dataset.sort === uiState.sortKey;
    th.classList.toggle("sorted", isSorted);
    const base = th.textContent.replace(/ [▲▼]$/, "");
    th.textContent = isSorted ? `${base} ${uiState.sortDir === "asc" ? "▲" : "▼"}` : base;
  });

  if (list.length === 0) {
    tbody.innerHTML = "";
    empty.classList.remove("hidden");
    return;
  }
  empty.classList.add("hidden");

  tbody.innerHTML = list
    .map((m) => {
      const era = m.retire ? `${m.intro}–${m.retire}` : `${m.intro}+`;
      const eta = m.status === "upcoming" ? `+${m.eta}y` : m.status === "active" ? "Now" : "End";
      const seatsTxt = m.seats > 0 ? m.seats : "—";
      const rangeTxt = m.rangeKm > 0 ? `${m.rangeKm.toLocaleString()} km` : "—";
      const speedTxt = m.speed > 0 ? `${m.speed} kph` : "—";
      return `<tr>
        <td class="model-name">${esc(m.name)}${packHtml(m.source)}</td>
        <td>${esc(m.manufacturer)}</td>
        <td>${esc(m.segment)}</td>
        <td class="num">${seatsTxt}</td>
        <td class="num">${rangeTxt}</td>
        <td class="num">${speedTxt}</td>
        <td class="num brass"><strong>Y${m.unlockY0}</strong></td>
        <td class="num muted">${eta}</td>
        <td class="num muted">${era}</td>
        <td>${statusHtml(m.status, m.guarded)}</td>
      </tr>`;
    })
    .join("");
}

function renderChronology() {
  const wrap = $("view-chronology");
  const list = getFilteredModels({ ignoreYear: true }).sort(
    (a, b) => a.unlockY0 - b.unlockY0 || a.intro - b.intro || a.name.localeCompare(b.name)
  );
  $("results-summary").textContent = `${list.length} aircraft on timeline`;

  if (list.length === 0) {
    wrap.innerHTML = '<div class="panel empty-state">No aircraft match your current filters.</div>';
    return;
  }

  const byY0 = new Map();
  for (const m of list) {
    if (!byY0.has(m.unlockY0)) byY0.set(m.unlockY0, []);
    byY0.get(m.unlockY0).push(m);
  }

  let lastEraId = null;
  const curY0 = appData.gameYear - 1;
  const chunks = [];

  for (const [y0, items] of byY0.entries()) {
    const primaryEra = eraForYear(items[0].intro);
    if (primaryEra.id !== lastEraId) {
      lastEraId = primaryEra.id;
      chunks.push(`<div class="era-banner">
        <h3>${esc(primaryEra.title)}</h3>
        <span class="micro-meta">${primaryEra.from}–${primaryEra.to}</span>
      </div>`);
    }
    const minE = Math.min(...items.map((m) => m.intro));
    const maxE = Math.max(...items.map((m) => m.intro));
    const eraLbl = minE === maxE ? `${minE}` : `${minE}–${maxE}`;
    const isUnlocked = y0 <= curY0 || appData.unlockAll;
    const plaques = items
      .map(
        (m) => `<article class="plaque">
          <div class="plaque-top">
            <div class="plaque-name">${esc(m.name)}${packHtml(m.source)}</div>
            ${statusHtml(m.status, m.guarded)}
          </div>
          <div class="plaque-mfg">${esc(m.manufacturer)} · ${esc(m.segment)}</div>
          <div class="plaque-specs">
            <span>${m.seats > 0 ? `${m.seats} seats` : "Seats —"}</span>
            <span>${m.rangeKm > 0 ? `${m.rangeKm.toLocaleString()} km` : "Range —"}</span>
            <span>${m.intro}${m.retire ? `–${m.retire}` : "+"}</span>
          </div>
        </article>`
      )
      .join("");

    chunks.push(`<div class="station${isUnlocked ? " is-unlocked" : ""}">
      <div class="station-head">
        <span class="station-yr">Y${y0}</span>
        <span class="micro-meta">Era ${eraLbl} · ${items.length} model${items.length === 1 ? "" : "s"}</span>
      </div>
      <div class="plaque-grid">${plaques}</div>
    </div>`);
  }

  wrap.innerHTML = chunks.join("");
}

function renderShowroom() {
  const wrap = $("view-available");
  const list = getFilteredModels({ ignoreYear: true });
  $("results-summary").textContent = `${list.length} available models`;

  if (list.length === 0) {
    wrap.innerHTML = '<div class="panel empty-state">No currently available aircraft match your filters.</div>';
    return;
  }

  const groups = new Map();
  for (const seg of SEGMENT_ORDER) groups.set(seg, []);
  for (const m of list) {
    if (!groups.has(m.segmentKey)) groups.set(m.segmentKey, []);
    groups.get(m.segmentKey).push(m);
  }

  const html = [];
  for (const [segKey, items] of groups.entries()) {
    if (items.length === 0) continue;
    items.sort((a, b) => b.intro - a.intro || b.seats - a.seats);
    const cards = items
      .map(
        (m) => `<article class="plaque">
          <div class="plaque-top">
            <div class="plaque-name">${esc(m.name)}${packHtml(m.source)}</div>
            <span class="tag tag-brass">Y${m.unlockY0}</span>
          </div>
          <div class="plaque-mfg">${esc(m.manufacturer)}</div>
          <div class="plaque-specs">
            <span>${m.seats} seats</span>
            <span>${m.rangeKm.toLocaleString()} km</span>
            <span>${m.speed} kph</span>
          </div>
        </article>`
      )
      .join("");
    html.push(`<section class="seg-group">
      <div class="seg-head">
        <h3>${esc(SEGMENT_LABELS[segKey] || segKey)}</h3>
        <span class="micro-meta">${items.length} available</span>
      </div>
      <div class="plaque-grid">${cards}</div>
    </section>`);
  }

  wrap.innerHTML = html.join("");
}

function renderCurve() {
  const models = getFilteredModels({ ignoreYear: true, ignoreTab: true });
  $("results-summary").textContent = `${models.length} aircraft analyzed`;
  const maxY = Math.max(1, ...models.map((m) => m.unlockY0));
  const counts = new Array(maxY + 1).fill(0);
  for (const m of models) counts[m.unlockY0] = (counts[m.unlockY0] || 0) + 1;

  let cum = 0;
  const cumPts = counts.map((c, y) => {
    cum += c;
    return { y, cum };
  });
  const total = Math.max(1, cum);
  const maxBar = Math.max(1, ...counts);
  const curY0 = Math.min(maxY, Math.max(0, appData.gameYear - 1));

  const W = 640;
  const H = 220;
  const padL = 42;
  const padR = 16;
  const padT = 18;
  const padB = 28;
  const x = (y) => padL + (y / maxY) * (W - padL - padR);
  const yCum = (v) => padT + (1 - v / total) * (H - padT - padB);
  const yBar = (v) => padT + (1 - v / maxBar) * (H - padT - padB);

  const line = cumPts.map((p, i) => `${i === 0 ? "M" : "L"}${x(p.y).toFixed(1)},${yCum(p.cum).toFixed(1)}`).join(" ");
  const area = `${line} L${x(maxY).toFixed(1)},${yCum(0).toFixed(1)} L${x(0).toFixed(1)},${yCum(0).toFixed(1)} Z`;
  const ticks = [...new Set([0, 0.25, 0.5, 0.75, 1].map((t) => Math.round(maxY * t)))];

  $("curve-caption").textContent = `${models.length} models · Y0–Y${maxY} (${PACE_LABELS[appData.pace] || appData.pace})`;
  $("cumulative-chart").innerHTML = `<svg viewBox="0 0 ${W} ${H}" preserveAspectRatio="none">
    <defs>
      <linearGradient id="brassArea" x1="0" y1="0" x2="0" y2="1">
        <stop offset="0%" stop-color="#d8b36a" stop-opacity="0.34"/>
        <stop offset="100%" stop-color="#d8b36a" stop-opacity="0.02"/>
      </linearGradient>
    </defs>
    ${[0, 0.25, 0.5, 0.75, 1].map((t) => {
      const yy = yCum(total * t).toFixed(1);
      return `<line x1="${padL}" y1="${yy}" x2="${W - padR}" y2="${yy}" stroke="rgba(242,237,226,0.08)"/>
        <text x="${padL - 8}" y="${Number(yy) + 4}" text-anchor="end" fill="#98a2b3" font-size="10.5">${Math.round(total * t)}</text>`;
    }).join("")}
    ${ticks.map((tk) => `<text x="${x(tk).toFixed(1)}" y="${H - 8}" text-anchor="middle" fill="#98a2b3" font-size="10.5">Y${tk}</text>`).join("")}
    <path d="${area}" fill="url(#brassArea)"/>
    <path d="${line}" fill="none" stroke="#f0dca8" stroke-width="2.2"/>
    <line x1="${x(curY0).toFixed(1)}" y1="${padT}" x2="${x(curY0).toFixed(1)}" y2="${H - padB}" stroke="#8dc49f" stroke-width="1.5" stroke-dasharray="4 3"/>
    <text x="${x(curY0) + 5}" y="${padT + 11}" fill="#8dc49f" font-size="10" font-weight="700">Now Y${curY0}</text>
  </svg>`;

  const bw = Math.max(2, (W - padL - padR) / (maxY + 1) - 1.5);
  $("density-chart").innerHTML = `<svg viewBox="0 0 ${W} ${H}" preserveAspectRatio="none">
    ${[0, 0.5, 1].map((t) => {
      const yy = yBar(maxBar * t).toFixed(1);
      return `<line x1="${padL}" y1="${yy}" x2="${W - padR}" y2="${yy}" stroke="rgba(242,237,226,0.08)"/>
        <text x="${padL - 8}" y="${Number(yy) + 4}" text-anchor="end" fill="#98a2b3" font-size="10.5">${Math.round(maxBar * t)}</text>`;
    }).join("")}
    ${counts.map((c, idx) => {
      if (c === 0) return "";
      const bh = Math.max(2, yBar(0) - yBar(c));
      const fill = idx <= curY0 ? "#8dc49f" : "#d8b36a";
      return `<rect x="${(x(idx) - bw / 2).toFixed(1)}" y="${yBar(c).toFixed(1)}" width="${bw.toFixed(1)}" height="${bh.toFixed(1)}" fill="${fill}" opacity="0.82" rx="1"/>`;
    }).join("")}
    ${ticks.map((tk) => `<text x="${x(tk).toFixed(1)}" y="${H - 8}" text-anchor="middle" fill="#98a2b3" font-size="10.5">Y${tk}</text>`).join("")}
  </svg>`;

  $("segment-matrix").innerHTML = SEGMENT_ORDER.map((segKey) => {
    const segModels = models.filter((m) => m.segmentKey === segKey);
    if (segModels.length === 0) return "";
    segModels.sort((a, b) => a.unlockY0 - b.unlockY0 || a.intro - b.intro);
    const first = segModels[0];
    return `<div class="matrix-card">
      <div class="matrix-title">${esc(SEGMENT_LABELS[segKey])}</div>
      <div class="matrix-yr">Y${first.unlockY0}</div>
      <div class="matrix-sub">First: ${esc(first.name)} (${first.intro})</div>
      <div class="matrix-sub">${segModels.length} model${segModels.length === 1 ? "" : "s"} total</div>
    </div>`;
  }).join("");
}

function renderGuide() {
  const wrap = $("view-guide");
  const { week, startYear, endYear, pace, effectiveYear, eraCostScaling, rebalanceVanillaCash, enableRetirement, unlockAll } = appData;
  const contYear = computeContinuousEffectiveYear(week, startYear, pace, endYear);
  const span = Math.max(1, endYear - startYear);
  const step = pace === "realistic" ? 1.0 : Math.max(1.0, span / Math.max(1, (PACE_YEARS[pace] || 40) - 1));
  const totalGameYears = pace === "realistic" ? span : Math.ceil(span / step);

  $("results-summary").textContent = `Mechanics Guide · ${PACE_LABELS[pace] || pace}`;

  const costRows = Object.entries(ERA_COST_CURVES).map(([, cfg]) => {
    const liveMult = eraCostScaling ? interpCurve(cfg.points, contYear) : 1.0;
    return `<tr>
      <td>${esc(cfg.label)}</td>
      <td class="num"><span class="guide-live-pill">${liveMult.toFixed(2)}×</span></td>
      <td class="num">${cfg.points[0][1].toFixed(2)}×</td>
      <td class="num">${cfg.points[1][1].toFixed(2)}×</td>
      <td class="num">${cfg.points[2][1].toFixed(2)}×</td>
      <td class="num">${cfg.points[3][1].toFixed(2)}×</td>
      <td class="num">${cfg.points[4][1].toFixed(2)}×</td>
      <td class="num">${cfg.points[5][1].toFixed(2)}×</td>
      <td class="num">${cfg.points[6][1].toFixed(2)}×</td>
    </tr>`;
  }).join("");

  wrap.innerHTML = `
    <div class="guide-card">
      <h3>Live Era-Scaled Operating Costs (${eraCostScaling ? "ENABLED" : "DISABLED"})</h3>
      <p>Operating costs scale <strong>continuously every single week</strong> based on your exact simulated era year (<strong>${contYear.toFixed(1)}</strong> right now, advancing at <strong>${step.toFixed(2)} historical yrs / game yr</strong> under <strong>${esc(PACE_LABELS[pace] || pace)}</strong>). Because it interpolates smoothly from 1935 all the way to 2030, costs rise gently across the whole campaign with zero sudden jumps.</p>
      <table class="guide-table">
        <thead>
          <tr>
            <th>Cost Knob</th>
            <th class="num">Live Now</th>
            <th class="num">1935</th>
            <th class="num">1950</th>
            <th class="num">1958</th>
            <th class="num">1972</th>
            <th class="num">1990</th>
            <th class="num">2010</th>
            <th class="num">2030</th>
          </tr>
        </thead>
        <tbody>${costRows}</tbody>
      </table>
    </div>

    <div class="guide-grid">
      <div class="guide-card">
        <h3>Campaign Paces & Unlock Timing</h3>
        <p>Every aircraft unlocks when the simulated era year reaches its historical entry-into-service year. Game years are shown starting from <strong>Y0</strong> (campaign start = Game Year 1).</p>
        <table class="guide-table">
          <thead><tr><th>Pace</th><th class="num">Length</th><th class="num">Rate (from ${startYear})</th></tr></thead>
          <tbody>
            <tr><td>Arcade</td><td class="num">20 yrs (Y0–Y19)</td><td class="num">${(span / 19).toFixed(2)}× / yr</td></tr>
            <tr><td>Casual (default)</td><td class="num">40 yrs (Y0–Y39)</td><td class="num">${(span / 39).toFixed(2)}× / yr</td></tr>
            <tr><td>Standard</td><td class="num">60 yrs (Y0–Y59)</td><td class="num">${Math.max(1, span / 59).toFixed(2)}× / yr</td></tr>
            <tr><td>Realistic</td><td class="num">${span} yrs (Y0–Y${span})</td><td class="num">1.00× / yr (1:1)</td></tr>
          </tbody>
        </table>
        <p class="muted" style="font-size:11px;color:var(--aoa-muted)">Current run spans ~${totalGameYears} game years (${startYear} → ${endYear}).</p>
      </div>

      <div class="guide-card">
        <h3>Vanilla Starting Cash & Loan Rebalancing (${rebalanceVanillaCash ? "ON" : "OFF"})</h3>
        <p>Flightline's built-in starting scenarios grant $47M–$155M tuned for modern jets. When you pick a <strong>vanilla</strong> scenario in an early era, Ages of Aviation automatically scales starting cash down <strong>once per world</strong> and forgives startup loans by the exact same ratio:</p>
        <ul>
          <li><strong>1935 start:</strong> 8% of vanilla cash (clamped $1.5M–$3.0M)</li>
          <li><strong>1950 start:</strong> 12% of vanilla cash (clamped $3.0M–$6.0M)</li>
          <li><strong>1958 start:</strong> 25% of vanilla cash (clamped $6.0M–$14.0M)</li>
          <li><strong>1980 start:</strong> unchanged</li>
        </ul>
        <p style="font-size:11px;color:var(--aoa-muted)">Note: Flightline's top-bar cash HUD repaints the deduction on Week 1. The 5 custom <strong>Ages of Aviation</strong> scenarios are already balanced and never modified.</p>
      </div>

      <div class="guide-card">
        <h3>Custom Founding Scenarios</h3>
        <p>Three purpose-built cards appear in <em>Choose Starting Scenario</em> alongside vanilla's 7 defaults (10 total):</p>
        <table class="guide-table">
          <thead><tr><th>Scenario</th><th class="num">Cash</th><th class="num">Loan</th><th>Fleet</th></tr></thead>
          <tbody>
            <tr><td>Airmail Barnstormer</td><td class="num">$1.5M</td><td class="num">—</td><td>1× leased Trimotor</td></tr>
            <tr><td>Regional Propliner</td><td class="num">$3.5M</td><td class="num">$1.5M</td><td>2× owned DC-3</td></tr>
            <tr><td>Postwar Flag Carrier</td><td class="num">$8.0M</td><td class="num">$4.0M</td><td>2× owned DC-4</td></tr>
          </tbody>
        </table>
      </div>

      <div class="guide-card">
        <h3>Retirement, Packs & Compatibility</h3>
        <ul>
          <li><strong>Production Retirement (${enableRetirement ? "ON" : "OFF"}):</strong> When enabled, outdated models leave factory orders after their production ends while keeping your existing fleet flying.</li>
          <li><strong>Segment Protection (<code>Active · Guard</code>):</strong> At least one aircraft per already-unlocked segment stays on sale so you are never locked out of a class.</li>
          <li><strong>Sandbox Mode (${unlockAll ? "ON" : "OFF"}):</strong> Flip <em>Unlock All Aircraft</em> live in Mod Settings to open every model immediately.</li>
          <li><strong>Hangar Expansion:</strong> Automatically detected and scheduled (up to 377 models, extending the timeline horizon to <strong>2035</strong> when Modern is installed).</li>
          <li><strong>Real-World Names:</strong> Automatically detected — shows real aircraft &amp; manufacturer names when installed, or pure vanilla names when not.</li>
          <li><strong>Newspaper Updates:</strong> Groups milestone releases cleanly under Flightline's 5 stories/week cap.</li>
        </ul>
      </div>
    </div>
  `;
}

function renderAll() {
  renderHeader();
  renderEraRibbon();

  document.querySelectorAll(".tab").forEach((b) => {
    b.classList.toggle("active", b.dataset.tab === uiState.tab);
  });

  $("view-ledger").classList.toggle("hidden", uiState.tab !== "ledger");
  $("view-chronology").classList.toggle("hidden", uiState.tab !== "chronology");
  $("view-available").classList.toggle("hidden", uiState.tab !== "available");
  $("view-curve").classList.toggle("hidden", uiState.tab !== "curve");
  $("view-guide").classList.toggle("hidden", uiState.tab !== "guide");
  $("filter-bar").classList.toggle("hidden", uiState.tab === "curve" || uiState.tab === "guide");
  $("field-status").classList.toggle("hidden", uiState.tab !== "ledger");

  if (uiState.tab === "ledger") renderLedger();
  else if (uiState.tab === "chronology") renderChronology();
  else if (uiState.tab === "available") renderShowroom();
  else if (uiState.tab === "curve") renderCurve();
  else renderGuide();
}

function bindEvents() {
  document.querySelectorAll(".tab").forEach((btn) => {
    btn.addEventListener("click", () => {
      uiState.tab = btn.dataset.tab;
      renderAll();
    });
  });

  document.querySelectorAll("#aircraft-table thead th").forEach((th) => {
    th.addEventListener("click", () => {
      const key = th.dataset.sort;
      if (uiState.sortKey === key) uiState.sortDir = uiState.sortDir === "asc" ? "desc" : "asc";
      else {
        uiState.sortKey = key;
        uiState.sortDir = key === "seats" || key === "rangeKm" || key === "speed" ? "desc" : "asc";
      }
      renderLedger();
    });
  });

  $("filter-search").addEventListener("input", (e) => { uiState.search = e.target.value; uiState.selectedY0 = null; renderAll(); });
  $("filter-mfg").addEventListener("change", (e) => { uiState.mfg = e.target.value; uiState.selectedY0 = null; renderAll(); });
  $("filter-segment").addEventListener("change", (e) => { uiState.segment = e.target.value; uiState.selectedY0 = null; renderAll(); });
  $("filter-status").addEventListener("change", (e) => { uiState.status = e.target.value; uiState.selectedY0 = null; renderAll(); });
  $("filter-source").addEventListener("change", (e) => { uiState.source = e.target.value; uiState.selectedY0 = null; renderAll(); });
  $("filter-seats").addEventListener("input", (e) => { uiState.minSeats = Math.max(0, Number(e.target.value) || 0); uiState.selectedY0 = null; renderAll(); });
  $("filter-range").addEventListener("input", (e) => { uiState.minRange = Math.max(0, Number(e.target.value) || 0); uiState.selectedY0 = null; renderAll(); });

  $("btn-clear-era").addEventListener("click", () => { uiState.eraId = "all"; uiState.selectedY0 = null; renderAll(); });
  $("btn-clear-year").addEventListener("click", () => { uiState.selectedY0 = null; renderLedger(); });

  $("btn-reset").addEventListener("click", () => {
    uiState.search = "";
    uiState.mfg = "all";
    uiState.segment = "all";
    uiState.status = "all";
    uiState.source = "all";
    uiState.eraId = "all";
    uiState.selectedY0 = null;
    uiState.minSeats = 0;
    uiState.minRange = 0;
    uiState.sortKey = "unlockY0";
    uiState.sortDir = "asc";
    $("filter-search").value = "";
    $("filter-mfg").value = "all";
    $("filter-segment").value = "all";
    $("filter-status").value = "all";
    $("filter-source").value = "all";
    $("filter-seats").value = "0";
    $("filter-range").value = "0";
    renderAll();
  });

  $("btn-refresh").addEventListener("click", () => loadGameData());
}

async function init() {
  bindEvents();
  await flightline.useGameTheme();
  await loadGameData();
  flightline.on("week", () => loadGameData());
  flightline.on("world-updated", () => loadGameData());
}

init();
