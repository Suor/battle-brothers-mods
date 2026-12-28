// mode: campaign seed=bbtest-battle fresh=1
// mods: mod_fun_facts@dev !mod_hooks stdlib@dev
// include: lib/helpers.nut

// Without Adam's modhooks the player roster is the engine's own instance, not a table.

test("a deserter goes to the obituary with his facts", function (t) {
    t.eq("mods_hookNewObject" in getroottable(), false, "Adam's modhooks loaded");
    local bro = t.roster()[2], name = bro.getName(), ff = bro.m.FunFacts;
    ::FFT.desert(bro);
    yield t.until(::FFT.eventDone, 600, "the event answered");
    t.eq(::Tales.byName(name), null, "he left the roster");
    local fallen = ::World.Statistics.getFallen();
    t.eq(fallen.map(@(f) [f.Name, f.FunFacts == ff]), [[name, true]], "the obituary");
});
