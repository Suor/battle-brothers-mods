// Test-only: Events Delayed Fix sees the game as 1.5.0.15, the rest of the mods see the real version.
local mod = ::Hooks.register("mod_edf_oldgame", "1.0.0", "Events Delayed Fix old game (bbtales)");
local real = null;
mod.queue("<mod_events_delayed_fix", function () {
    real = ::Hooks.getMod("vanilla").Version;
    ::Hooks.getMod("vanilla").Version = ::Hooks.SQClass.ModVersion("1.5.0-15");
});
mod.queue(">mod_events_delayed_fix", function () {
    ::Hooks.getMod("vanilla").Version = real;
});
