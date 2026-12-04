// mode: campaign fresh=0 snapshot=0
// mods: mod_events_delayed_fix@dev mod_edf_probe mod_modern_hooks
// include: lib/edf.nut

// Event rate on several seeds, with the mod: PROBE lines only, too slow for the suite (a new campaign per seed).
local seeds = ["edf-1", "edf-2", "edf-3", "edf-4", "edf-5", "edf-6"];
local days = 30;
local function rateTest(_seed) {
    return function (t) {
        yield t.newCampaign({seed = _seed});
        local fired = ::EDFProbe.fired.len(), selected = ::EDFProbe.selected.len(), sel = ::EDFProbe.selections;
        yield t.days(days, {events = true, quiet = true, speed = 16.0});
        t.probe("fired, selected, selections", [::EDFProbe.fired.len() - fired,
            ::EDFProbe.selected.len() - selected, ::EDFProbe.selections - sel]);
        t.probe("selected ids", ::EDFProbe.selected.slice(selected));
    };
}
foreach (seed in seeds) test("rate " + seed, rateTest(seed));
