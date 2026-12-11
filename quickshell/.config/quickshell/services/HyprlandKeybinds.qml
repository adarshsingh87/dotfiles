pragma Singleton
pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Hyprland

/**
 * Hyprland keybinds for the cheatsheet, read live from `hyprctl binds -j`.
 * The config is Lua now, so the old .conf comment parser (get_keybinds.py) has nothing to read.
 * A bind shows up when it has a description: `{ description = "Section: What it does" }`.
 * Binds without one stay hidden.
 */
Singleton {
    id: root
    property var keybinds: ({ children: [] })

    // modmask bits from Hyprland (wlr keyboard modifiers)
    readonly property var modBits: [[64, "Super"], [4, "Ctrl"], [8, "Alt"], [1, "Shift"]]
    readonly property var sectionOrder: ["Window", "Workspace", "App", "Shell", "Utilities", "Media", "Screen", "Session"]
    readonly property var directionKeys: ({ "Left": "←", "Right": "→", "Up": "↑", "Down": "↓", "Page_Up": "PgUp", "Page_Down": "PgDn" })
    property int columnCount: 4

    function modsFromMask(mask) {
        return root.modBits.filter(([bit, _]) => (mask & bit) !== 0).map(([_, name]) => name);
    }

    // "Window: Focus left" -> ["Window", "Focus left"]; no prefix -> "Other"
    function splitDescription(description) {
        const idx = description.indexOf(":");
        if (idx < 0) return ["Other", description.trim()];
        return [description.slice(0, idx).trim(), description.slice(idx + 1).trim()];
    }

    // Collapse a run of binds that only differ by a trailing number (workspace 1..10)
    // or a trailing direction (focus left/right/up/down) into one cheatsheet row.
    function collapse(entries) {
        const groups = new Map();
        const order = [];
        for (const e of entries) {
            let kind = "single", base = e.comment, tail = "";
            const num = e.comment.match(/^(.*\S)\s+(\d+)$/);
            const dir = e.comment.match(/^(.*\S)\s+(left|right|up|down)$/i);
            if (num && /^\d$/.test(e.key)) { kind = "number"; base = num[1]; tail = num[2]; }
            else if (dir) { kind = "direction"; base = dir[1]; tail = dir[2].toLowerCase(); }
            // Keep arrow-key and letter (hjkl) variants of the same action on separate rows
            const keyClass = e.key in root.directionKeys ? "arrow" : "other";
            const id = `${kind}|${keyClass}|${e.mods.join("+")}|${base}`;
            if (!groups.has(id)) { groups.set(id, { kind, base, items: [] }); order.push(id); }
            groups.get(id).items.push(Object.assign({}, e, { tail }));
        }
        const out = [];
        for (const id of order) {
            const g = groups.get(id);
            if (g.kind === "single" || g.items.length < 2) {
                for (const e of g.items) out.push({ mods: e.mods, key: e.key, comment: e.comment });
            } else if (g.kind === "number") {
                out.push({ mods: g.items[0].mods, key: "Hash", comment: `${g.base} #` });
            } else {
                out.push({
                    mods: g.items[0].mods,
                    key: g.items.map(e => root.directionKeys[e.key] ?? e.key).join("/"),
                    comment: `${g.base} ${g.items.map(e => e.tail).join("/")}`,
                });
            }
        }
        return out;
    }

    function buildKeybinds(binds) {
        const sections = new Map();
        const seen = new Set();
        for (const b of binds) {
            if (!b.has_description || (b.submap !== "" && b.submap_universal !== "true")) continue;
            if (b.key.startsWith("XF86")) continue; // dedicated media/brightness keys explain themselves
            const [section, comment] = root.splitDescription(b.description);
            const mods = root.modsFromMask(b.modmask);
            const id = `${mods.join("+")}|${b.key}|${b.description}`;
            if (seen.has(id)) continue; // same combo registered twice (e.g. press + release)
            seen.add(id);
            if (!sections.has(section)) sections.set(section, []);
            sections.get(section).push({ mods, key: b.key, comment });
        }
        const rank = name => {
            const i = root.sectionOrder.indexOf(name);
            return i < 0 ? root.sectionOrder.length : i;
        };
        const ordered = [...sections.keys()]
            .sort((a, b) => rank(a) - rank(b) || a.localeCompare(b))
            .map(name => ({ name, children: [], keybinds: root.collapse(sections.get(name)) }));

        // Fill columns left to right, starting a new one once a column holds its share of rows.
        // Each section title counts as two rows.
        const weight = s => s.keybinds.length + 2;
        const total = ordered.reduce((sum, s) => sum + weight(s), 0);
        const target = total / root.columnCount;
        const columns = [];
        let current = null, filled = 0;
        for (const s of ordered) {
            if (!current || (filled + weight(s) / 2 > target && columns.length < root.columnCount)) {
                current = { name: "", keybinds: [], children: [] };
                columns.push(current);
                filled = 0;
            }
            current.children.push(s);
            filled += weight(s);
        }
        return { name: "", keybinds: [], children: columns };
    }

    Connections {
        target: Hyprland

        function onRawEvent(event) {
            if (event.name == "configreloaded")
                getKeybinds.running = true;
        }
    }

    Process {
        id: getKeybinds
        running: true
        command: ["hyprctl", "binds", "-j"]

        stdout: StdioCollector {
            id: bindsCollector
            onStreamFinished: {
                try {
                    root.keybinds = root.buildKeybinds(JSON.parse(bindsCollector.text));
                } catch (e) {
                    console.error("[HyprlandKeybinds] Error reading binds:", e);
                }
            }
        }
    }
}
