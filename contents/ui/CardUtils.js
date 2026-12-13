// Shared card configuration decoding. Never writes configuration.
function parseCards(raw) {
    if (!raw || raw.trim() === "")
        raw = '[{"title":"WIDGET","icon":"utilities-terminal","command":"konsole"},{"title":"WIDGET","icon":"system-file-manager","command":"dolphin"},{"title":"WIDGET","icon":"org.kde.plasma.systemmonitor","command":"plasma-systemmonitor"},{"title":"WIDGET","icon":"preferences-system","command":"systemsettings"}]';
    const parsed = JSON.parse(raw);
    if (!Array.isArray(parsed))
        return [];
    return parsed.map(function(value) {
        const entry = value || {};
        return { title: asString(entry.title), icon: asString(entry.icon),
                 command: asString(entry.command) };
    });
}

function asString(value) {
    return value === undefined || value === null ? "" : String(value);
}
