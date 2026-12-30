// Flightline mod page SDK, protocol 1. Copy this file (and flightline.d.ts)
// into your mod's ui/ folder and import it from your page:
//
//   <script type="module">
//     import * as flightline from "./flightline.js";
//     await flightline.ready;
//     const { routes } = await flightline.read("routes");
//   </script>
//
// Your page runs in a sandboxed frame with no internet access and no access
// to the game's DOM. You can fetch files inside your own mod folder, and
// everything else goes through the game's bridge (50 requests a second,
// 256 KiB per message).

const PROTOCOL = 1;
const TIMEOUT_MS = 15000;

const pending = new Map();
const listeners = new Map();
let nextId = 1;

// Forward script errors to the mod's log on the Mods page.
function report(level, text) {
    try {
        window.parent.postMessage({ flightline: PROTOCOL, id: nextId++, method: "log", params: { level, text: String(text).slice(0, 1000) || "error" } }, "*");
    } catch {
        // Nothing to report through.
    }
}
const where = (file, line) => {
    const path = String(file || "").replace(/^.*\/__mods\/[^/]+\//, "");
    return path ? `${path}${line ? ` line ${line}` : ""}: ` : "";
};
window.addEventListener("error", (event) => {
    report("error", `${where(event.filename, event.lineno)}${event.message || "script error"}`);
});
window.addEventListener("unhandledrejection", (event) => {
    const reason = event.reason instanceof Error ? event.reason.message : String(event.reason);
    report("error", `Unhandled promise rejection: ${reason}`);
});

window.addEventListener("message", (event) => {
    if (event.source !== window.parent) return;
    const message = event.data;
    if (!message || message.flightline !== PROTOCOL) return;
    if (typeof message.id === "number") {
        const request = pending.get(message.id);
        if (!request) return;
        pending.delete(message.id);
        clearTimeout(request.timer);
        if (message.ok) request.resolve(message.result);
        else request.reject(new Error(String(message.error || "request failed")));
        return;
    }
    if (typeof message.event === "string") {
        for (const handler of listeners.get(message.event) || []) {
            try {
                handler(message.data);
            } catch (error) {
                console.error(error);
            }
        }
    }
});

// The game's own keys keep working after a click in this page: H, Space and
// Esc go on to the game unless the page used the key or the player is typing.
const GAME_KEYS = ["KeyH", "Space", "Escape"];
const TYPING = "input, textarea, select, [contenteditable]:not([contenteditable=false])";
const PRESSABLE = "button, a[href], summary, audio, video, [role], [tabindex]";
function passKey(event) {
    if (event.defaultPrevented || event.repeat || event.isComposing || event.ctrlKey || event.altKey || event.metaKey) return;
    if (!GAME_KEYS.includes(event.code)) return;
    const target = event.target instanceof Element ? event.target : document.body;
    // Space presses the button that has the keyboard.
    if (target.closest(TYPING) || (event.code === "Space" && target.closest(PRESSABLE))) return;
    // Space would scroll the page too.
    event.preventDefault();
    call("key", { code: event.code }).catch(() => undefined);
}
// Added again at the start of each key, so the page's own listeners run first.
window.addEventListener("keydown", () => {
    window.removeEventListener("keydown", passKey);
    window.addEventListener("keydown", passKey, { once: true });
}, true);

function call(method, params) {
    return new Promise((resolve, reject) => {
        const id = nextId++;
        const timer = setTimeout(() => {
            if (pending.delete(id)) reject(new Error(`${method} timed out`));
        }, TIMEOUT_MS);
        pending.set(id, { resolve, reject, timer });
        window.parent.postMessage({ flightline: PROTOCOL, id, method, params: params || {} }, "*");
    });
}

/** Resolves once the game has answered the handshake, with `{ protocol, modId, theme }`. */
export const ready = call("hello", {});

/**
 * Reads game data. Queries: "airline", "routes", "fleet", "finances",
 * "airports", "airport", "catalog", "loans", "fuel", "bases", "inbox",
 * "newsroom", "rankings", "airlines", "countries", "partnerships",
 * "settings", "week", and "panels".
 */
export function read(query, args) {
    return call("read", args === undefined ? { query } : { query, args });
}

/**
 * Runs an airline action through the game's normal checks. Gameplay commands
 * require the "ui-commands" permission in mod.json.
 */
export function command(name, args) {
    return call("command", { name, args: args || {} });
}

/**
 * Triggers one of this mod's own Lua panel actions registered via
 * `game.ui.on_action(panelId, fn)`.
 */
export function panelAction(panelId, actionId, value) {
    return call("panelAction", value === undefined ? { panelId, actionId } : { panelId, actionId, value });
}

/**
 * Per-mod persistent key-value storage (up to 64 KiB and 128 keys), scoped
 * strictly to this mod id.
 */
export const storage = {
    get(key) {
        return call("storage", { op: "get", key });
    },
    set(key, value) {
        return call("storage", { op: "set", key, value });
    },
    delete(key) {
        return call("storage", { op: "delete", key });
    },
    keys() {
        return call("storage", { op: "keys" });
    },
};

/** Opens a game window, e.g. `{ kind: "routes" }` or `{ kind: "airport", entityKey: "123" }`. */
export function openWindow(target) {
    return call("openWindow", { target });
}

/** The game's resolved theme: `{ dark, tokens: { "--background": "#fff", ... } }`. */
export function theme() {
    return call("theme", {});
}

/**
 * Listens for "week" (`{ week }`), "theme" (same shape as theme()), or
 * "world-updated". Returns a function that stops listening.
 */
export function on(event, handler) {
    let set = listeners.get(event);
    if (!set) {
        set = new Set();
        listeners.set(event, set);
        call("on", { event }).catch((error) => {
            if (listeners.get(event) === set) listeners.delete(event);
            console.error(error);
        });
    }
    set.add(handler);
    return () => {
        set.delete(handler);
        if (set.size === 0) {
            listeners.delete(event);
            call("off", { event }).catch(() => undefined);
        }
    };
}

/**
 * Copies the game's theme tokens onto this page's root element, and keeps
 * them in step, so `var(--background)` and other theme variables match the game.
 */
export async function useGameTheme(root = document.documentElement) {
    const apply = (value) => {
        if (!value || typeof value !== "object") return;
        for (const [name, tokenValue] of Object.entries(value.tokens || {})) root.style.setProperty(name, tokenValue);
        root.classList.toggle("dark", value.dark === true);
        // A see-through tile: the browser paints a page solid when its color-scheme is not its frame's.
        if (value.tokens?.["--background"] === "transparent") root.style.colorScheme = "light";
    };
    apply((await ready).theme);
    return on("theme", apply);
}
