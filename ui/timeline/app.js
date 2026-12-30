import * as flightline from "./flightline.js";
import { BASE_END_YEAR, TIMELINE_DATA } from "./timeline_data.js";

const PACE_YEARS = { arcade: 20, casual: 40, standard: 60 };
const PACE_LABELS = {
  arcade: "Arcade · 20y",
  casual: "Casual · 40y",
  standard: "Standard · 60y",
  realistic: "Realistic · 1:1",
};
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
  { id: "jet-dawn", title: "Dawn of the Jet Age", from: 1958, to: 1969 },
  { id: "widebody", title: "Widebody & Supersonic", from: 1970, to: 1987 },
  { id: "glass", title: "Glass Cockpit Era", from: 1988, to: 2006 },
  { id: "composite", title: "Composites & NEO/MAX", from: 2007, to: 2025 },
  { id: "nextgen", title: "Next-Gen Horizon", from: 2026, to: 2040 },
];

const uiState = {
  tab: "timeline",
  sortKey: "unlockY0",
  sortDir: "asc",
  search: "",
  mfg: "all",
  segment: "all",
  status: "all",
  source: "all",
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

function readSetting(settings, key, fallback) {
  if (!settings || typeof settings !== "object") return fallback;
  if (settings[key] !== undefined) return settings[key];
  const prefixed = `ages-of-aviation:${key}`;
  if (settings[prefixed] !== undefined) return settings[prefixed];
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
    const settings = settingsRes || {};

    const pace = String(readSetting(settings, "timeline_pace", "casual"));
    const startYear = Number(readSetting(settings, "starting_era", 1950)) || 1950;
    const enableRetirement = Boolean(readSetting(settings, "enable_retirement", false));
    const unlockAll = Boolean(readSetting(settings, "unlock_all", false));
    const manageHE = readSetting(settings, "manage_hangar_expansion", true) !== false;

    const validPace = PACE_YEARS[pace] || pace === "realistic" ? pace : "casual";
    const catalog = Array.isArray(catalogRes) ? catalogRes : [];

    let endYear = BASE_END_YEAR;
    let classics = 0;
    let modern = 0;

    for (const m of catalog) {
      const entry = TIMELINE_DATA[m.seedKey];
      if (!entry) continue;
      if (entry.pack && !manageHE) continue;
      if (entry.intro > endYear) endYear = entry.intro;
      if (entry.pack === "classics") classics++;
      if (entry.pack === "modern") modern++;
    }

    const effectiveYear = computeEffectiveYear(gameYear, startYear, validPace, endYear);

    const models = [];
    let active = 0;
    let locked = 0;
    let retired = 0;

    for (const m of catalog) {
      const entry = TIMELINE_DATA[m.seedKey];
      if (!entry) continue;
      if (entry.pack && !manageHE) continue;

      const unlockGameYr = unlockAll
        ? 1
        : computeUnlockGameYear(entry.intro, startYear, validPace, endYear);
      const unlockY0 = unlockGameYr - 1;
      const retireY0 =
        typeof entry.retire === "number"
          ? computeUnlockGameYear(entry.retire + 1, startYear, validPace, endYear) - 1
          : null;

      let status = "active";
      if (!unlockAll) {
        if (entry.intro > effectiveYear) {
          status = "upcoming";
        } else if (enableRetirement && typeof entry.retire === "number" && effectiveYear > entry.retire) {
          status = m.catalogActive ? "active" : "retired";
        } else if (!m.catalogActive && entry.intro <= effectiveYear) {
          status = "retired";
        }
      }

      if (status === "active") active++;
      else if (status === "upcoming") locked++;
      else retired++;

      const segKey = guessSegment(Number(m.seats) || 0);
      const source = entry.pack || "vanilla";
      const eta = status === "upcoming" ? Math.max(0, unlockGameYr - gameYear) : status === "active" ? 0 : -1;

      models.push({
        seedKey: m.seedKey,
        name: m.name || m.seedKey,
        manufacturer: m.manufacturer || "",
        seats: Math.floor(Number(m.seats) || 0),
        rangeKm: Math.round(Number(m.rangeKm) || 0),
        speed: Math.round(Number(m.cruiseSpeedKph) || 0),
        price: Number(m.price) || 0,
        segmentKey: segKey,
        segment: SEGMENT_LABELS[segKey] || segKey,
        intro: entry.intro,
        retire: entry.retire ?? null,
        unlockGameYr,
        unlockY0,
        retireY0,
        eta,
        status,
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
      effectiveYear,
      models,
      counts: { total: models.length, active, locked, retired },
      packs: { classics, modern },
    };

    populateFilterOptions();
    renderAll();
    const now = new Date();
    $("meta-clock").textContent = `Updated ${now.toLocaleTimeString([], { hour: "2-digit", minute: "2-digit", second: "2-digit" })} · Year ${gameYear}, Week ${((week - 1) % 52) + 1}`;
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
    '<option value="all">All Manufacturers</option>' +
    mfgs.map((m) => `<option value="${esc(m)}">${esc(m)}</option>`).join("");
  if (mfgs.includes(curMfg)) mfgSel.value = curMfg;

  const segSel = $("filter-segment");
  const curSeg = segSel.value || uiState.segment;
  segSel.innerHTML =
    '<option value="all">All Segments</option>' +
    Object.entries(SEGMENT_LABELS)
      .map(([k, label]) => `<option value="${k}">${esc(label)}</option>`)
      .join("");
  if (curSeg !== "all") segSel.value = curSeg;
}

function getFilteredModels(ignoreTabStatus = false) {
  const q = uiState.search.trim().toLowerCase();
  return appData.models.filter((m) => {
    if (!ignoreTabStatus) {
      if (uiState.tab === "upcoming" && m.status !== "upcoming") return false;
      if (uiState.tab === "available" && m.status !== "active") return false;
      if (uiState.tab === "retired" && m.status !== "retired") return false;
      if (uiState.tab === "timeline" && uiState.status !== "all" && m.status !== uiState.status) return false;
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

function renderHeaderAndKPIs() {
  const { gameYear, week, effectiveYear, startYear, pace, enableRetirement, unlockAll, counts, packs } = appData;
  const unlocked = counts.total - counts.locked;
  const pct = counts.total > 0 ? Math.round((unlocked / counts.total) * 100) : 0;

  $("hero-era").textContent = `Era ${effectiveYear}`;
  $("hero-kicker").textContent = unlockAll ? "SANDBOX MODE · ALL UNLOCKED" : `TIMELINE HORIZON ${startYear}–${appData.endYear}`;
  $("hero-sub").textContent = `${unlocked} of ${counts.total} aircraft unlocked through ${effectiveYear}. Explore upcoming eras, filter by segment, or sort any column below.`;

  $("progress-fill").style.width = `${pct}%`;
  $("progress-left").textContent = `${unlocked} / ${counts.total} unlocked (${counts.active} available · ${counts.retired} retired)`;
  $("progress-right").textContent = `${pct}%`;

  const upcoming = appData.models.filter((m) => m.status === "upcoming").sort((a, b) => a.unlockY0 - b.unlockY0);
  const nextY0 = upcoming.length ? upcoming[0].unlockY0 : null;
  const nextBatch = nextY0 !== null ? upcoming.filter((m) => m.unlockY0 === nextY0) : [];

  $("kpi-year").textContent = `Y${gameYear - 1}`;
  $("kpi-year-sub").textContent = `Game Year ${gameYear} · Week ${((week - 1) % 52) + 1}`;
  $("kpi-active").textContent = counts.active;
  $("kpi-active-sub").textContent = `of ${counts.total} managed models`;
  $("kpi-locked").textContent = counts.locked;
  $("kpi-locked-sub").textContent = counts.retired > 0 ? `${counts.retired} retired from production` : "upcoming releases";

  if (unlockAll) {
    $("kpi-next").textContent = "All Open";
    $("kpi-next-sub").textContent = "sandbox override active";
  } else if (nextY0 !== null) {
    const inYrs = Math.max(0, nextY0 - (gameYear - 1));
    $("kpi-next").textContent = `Y${nextY0}`;
    $("kpi-next-sub").textContent = `${nextBatch.length} model${nextBatch.length === 1 ? "" : "s"} · in ${inYrs}y (${nextBatch[0].intro})`;
  } else {
    $("kpi-next").textContent = "Complete";
    $("kpi-next-sub").textContent = "every aircraft unlocked";
  }

  $("pace-badge").textContent = unlockAll ? "Sandbox" : PACE_LABELS[pace] || pace;
  $("pace-badge").className = `pill ${unlockAll ? "pill-warn" : "pill-accent"}`;
  $("era-badge").textContent = `Start ${startYear}`;
  $("retire-badge").textContent = enableRetirement ? "Retirement On" : "Retirement Off";
  $("retire-badge").className = `pill ${enableRetirement ? "pill-warn" : "pill-muted"}`;

  const heTotal = packs.classics + packs.modern;
  const packBadge = $("pack-badge");
  if (heTotal > 0) {
    packBadge.classList.remove("hidden");
    packBadge.textContent = `+${heTotal} Hangar Expansion`;
  } else {
    packBadge.classList.add("hidden");
  }
}

function statusHtml(status) {
  if (status === "active") return '<span class="status-badge status-active">Available</span>';
  if (status === "upcoming") return '<span class="status-badge status-upcoming">Locked</span>';
  return '<span class="status-badge status-retired">Retired</span>';
}

function packHtml(source) {
  if (source === "classics") return '<span class="pack-tag">HE1</span>';
  if (source === "modern") return '<span class="pack-tag">HE2</span>';
  return "";
}

function renderTable() {
  const list = sortModels(getFilteredModels());
  const tbody = $("table-body");
  const empty = $("table-empty");

  $("results-count").textContent = `Showing ${list.length} of ${appData.counts.total} aircraft`;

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
      const eta = m.status === "upcoming" ? `In ${m.eta}y` : m.status === "active" ? "Now" : "Ended";
      return `<tr>
        <td class="model-name">${esc(m.name)}${packHtml(m.source)}</td>
        <td>${esc(m.manufacturer)}</td>
        <td>${esc(m.segment)}</td>
        <td class="num">${m.seats}</td>
        <td class="num">${m.rangeKm.toLocaleString()} km</td>
        <td class="num">${m.speed} kph</td>
        <td class="num"><strong>Y${m.unlockY0}</strong></td>
        <td class="num muted">${eta}</td>
        <td class="num muted">${era}</td>
        <td>${statusHtml(m.status)}</td>
      </tr>`;
    })
    .join("");
}

function renderUpcomingMilestones() {
  const wrap = $("view-upcoming");
  const list = getFilteredModels().sort((a, b) => a.unlockY0 - b.unlockY0 || a.intro - b.intro || a.name.localeCompare(b.name));
  $("results-count").textContent = `Showing ${list.length} locked aircraft`;

  if (list.length === 0) {
    wrap.innerHTML = `<div class="card empty-state">${appData.unlockAll ? "Sandbox mode is active — all aircraft are unlocked." : "No locked aircraft match the current filters."}</div>`;
    return;
  }

  const groups = new Map();
  for (const m of list) {
    if (!groups.has(m.unlockY0)) groups.set(m.unlockY0, []);
    groups.get(m.unlockY0).push(m);
  }

  wrap.innerHTML = [...groups.entries()]
    .map(([y0, items]) => {
      const minEra = items[0].intro;
      const maxEra = items[items.length - 1].intro;
      const eraSpan = minEra === maxEra ? `${minEra}` : `${minEra}–${maxEra}`;
      const delta = Math.max(0, y0 - (appData.gameYear - 1));
      const chips = items
        .map(
          (m) => `<div class="ac-chip">
            <div class="ac-chip-name">${esc(m.name)}${packHtml(m.source)}</div>
            <div class="ac-chip-meta">${esc(m.manufacturer)} · ${m.seats} seats · ${m.rangeKm.toLocaleString()} km · ${m.intro}</div>
          </div>`
        )
        .join("");
      return `<article class="milestone-card">
        <div class="milestone-head">
          <div class="milestone-title">
            <span class="milestone-yr">Y${y0}</span>
            <span>Era ${eraSpan}</span>
            <span class="muted">(${items.length} model${items.length === 1 ? "" : "s"})</span>
          </div>
          <span class="pill pill-muted">In ${delta}y</span>
        </div>
        <div class="chip-grid">${chips}</div>
      </article>`;
    })
    .join("");
}

function renderRoadmap() {
  const models = getFilteredModels(true);
  const maxY = Math.max(1, ...models.map((m) => m.unlockY0));
  const countsByY = new Array(maxY + 1).fill(0);
  for (const m of models) countsByY[m.unlockY0] = (countsByY[m.unlockY0] || 0) + 1;

  let cum = 0;
  const points = countsByY.map((c, y) => {
    cum += c;
    return { y, cum };
  });
  const total = Math.max(1, cum);
  const W = 1000;
  const H = 220;
  const padL = 44;
  const padR = 18;
  const padT = 16;
  const padB = 30;
  const x = (y) => padL + (y / maxY) * (W - padL - padR);
  const y = (v) => padT + (1 - v / total) * (H - padT - padB);

  const linePath = points.map((p, i) => `${i === 0 ? "M" : "L"}${x(p.y).toFixed(1)},${y(p.cum).toFixed(1)}`).join(" ");
  const areaPath = `${linePath} L${x(maxY).toFixed(1)},${y(0).toFixed(1)} L${x(0).toFixed(1)},${y(0).toFixed(1)} Z`;
  const curY0 = Math.min(maxY, Math.max(0, appData.gameYear - 1));
  const curX = x(curY0).toFixed(1);

  const xTicks = [0, 0.25, 0.5, 0.75, 1].map((t) => Math.round(maxY * t));
  const uniqueTicks = [...new Set(xTicks)];

  $("chart-caption").textContent = `${models.length} aircraft · Y0 → Y${maxY} (${PACE_LABELS[appData.pace] || appData.pace})`;
  $("roadmap-chart").innerHTML = `<svg viewBox="0 0 ${W} ${H}" preserveAspectRatio="none">
    <defs>
      <linearGradient id="areaGrad" x1="0" y1="0" x2="0" y2="1">
        <stop offset="0%" stop-color="#7ae2bf" stop-opacity="0.34"/>
        <stop offset="100%" stop-color="#7ae2bf" stop-opacity="0.02"/>
      </linearGradient>
    </defs>
    ${[0, 0.25, 0.5, 0.75, 1]
      .map((t) => {
        const yy = y(total * t).toFixed(1);
        const val = Math.round(total * t);
        return `<line x1="${padL}" y1="${yy}" x2="${W - padR}" y2="${yy}" stroke="rgba(164,210,218,0.12)" stroke-width="1"/>
          <text x="${padL - 8}" y="${Number(yy) + 4}" text-anchor="end" fill="#8ea9b2" font-size="11">${val}</text>`;
      })
      .join("")}
    ${uniqueTicks
      .map((tk) => `<text x="${x(tk).toFixed(1)}" y="${H - 8}" text-anchor="middle" fill="#8ea9b2" font-size="11">Y${tk}</text>`)
      .join("")}
    <path d="${areaPath}" fill="url(#areaGrad)"/>
    <path d="${linePath}" fill="none" stroke="#7ae2bf" stroke-width="2.5"/>
    <line x1="${curX}" y1="${padT}" x2="${curX}" y2="${H - padB}" stroke="#f4c986" stroke-width="1.8" stroke-dasharray="4 4"/>
    <text x="${Number(curX) + 6}" y="${padT + 12}" fill="#f4c986" font-size="11" font-weight="700">Now (Y${curY0})</text>
  </svg>`;

  $("era-grid").innerHTML = ERAS.map((era) => {
    const eraModels = models.filter((m) => m.intro >= era.from && m.intro <= era.to);
    const unlocked = eraModels.filter((m) => m.status !== "upcoming").length;
    const pct = eraModels.length ? Math.round((unlocked / eraModels.length) * 100) : 0;
    const yMin = eraModels.length ? Math.min(...eraModels.map((m) => m.unlockY0)) : 0;
    const yMax = eraModels.length ? Math.max(...eraModels.map((m) => m.unlockY0)) : 0;
    const sample = eraModels.slice(0, 4).map((m) => m.name).join(", ");
    return `<div class="era-card">
      <div class="era-card-head">
        <div class="era-card-title">${esc(era.title)}</div>
        <span class="pill pill-muted">${era.from}–${era.to}</span>
      </div>
      <div class="era-card-range">${eraModels.length} aircraft · Unlocks Y${yMin}–Y${yMax} · ${pct}% unlocked</div>
      <div class="progress-track"><div class="progress-fill" style="width:${pct}%"></div></div>
      <div class="muted" style="font-size:11px">${esc(sample || "No models in this filter")}</div>
    </div>`;
  }).join("");
}

function renderAll() {
  renderHeaderAndKPIs();

  const isTable = uiState.tab === "timeline" || uiState.tab === "available" || uiState.tab === "retired";
  $("view-table-wrap").classList.toggle("hidden", !isTable);
  $("view-upcoming").classList.toggle("hidden", uiState.tab !== "upcoming");
  $("view-roadmap").classList.toggle("hidden", uiState.tab !== "roadmap");
  $("controls-bar").classList.toggle("hidden", uiState.tab === "roadmap");
  $("field-status").classList.toggle("hidden", uiState.tab !== "timeline");

  document.querySelectorAll(".tab").forEach((b) => {
    b.classList.toggle("active", b.dataset.tab === uiState.tab);
  });

  if (isTable) renderTable();
  else if (uiState.tab === "upcoming") renderUpcomingMilestones();
  else renderRoadmap();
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
      renderTable();
    });
  });

  $("filter-search").addEventListener("input", (e) => { uiState.search = e.target.value; renderAll(); });
  $("filter-mfg").addEventListener("change", (e) => { uiState.mfg = e.target.value; renderAll(); });
  $("filter-segment").addEventListener("change", (e) => { uiState.segment = e.target.value; renderAll(); });
  $("filter-status").addEventListener("change", (e) => { uiState.status = e.target.value; renderAll(); });
  $("filter-source").addEventListener("change", (e) => { uiState.source = e.target.value; renderAll(); });
  $("filter-seats").addEventListener("input", (e) => { uiState.minSeats = Math.max(0, Number(e.target.value) || 0); renderAll(); });
  $("filter-range").addEventListener("input", (e) => { uiState.minRange = Math.max(0, Number(e.target.value) || 0); renderAll(); });

  $("btn-reset").addEventListener("click", () => {
    uiState.search = "";
    uiState.mfg = "all";
    uiState.segment = "all";
    uiState.status = "all";
    uiState.source = "all";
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
