// mode: campaign seed=bbtest-battle
// stages: old -> dev
// mods: mod_camps_and_artifacts@dev stdlib@dev
//       old: mod_camps_and_artifacts
// include: lib/helpers.nut

// Camps of the nobles and city states, saved among their towns, and an artifact in the stash load
// from a campaign of the released Camps and Artifacts.

local function campFactions() {
    return ::World.FactionManager.getFactions().filter(function (_, f) {
        return f != null && (f.ClassName == "noble_faction" || f.ClassName == "city_state_faction");
    });
}

local function state() {
    local out = {towns = {}, camps = {}, stash = []};
    foreach (f in campFactions()) {
        out.towns[f.getName()] <- f.getSettlements().map(@(s) s.getName());
        out.camps[f.getName()] <- f.ca_getCamps().map(@(c) [c.ClassName, c.getName(), c.getFaction() == f.getID()]);
    }
    foreach (item in ::World.Assets.getStash().getItems())
        if (item != null && item.isItemType(::Const.Items.ItemType.Artifact)) out.stash.push(::CAT.itemStats(item));
    return ::Tales.repr(out);
}

stage("old", function () {
    test("camps get built", function (t) {
        yield t.days(10, {quiet = true, speed = 16.0});
        ::World.Assets.getStash().add(::new("scripts/items/weapons/artifact/artifact_greatsword"));
        local n = 0;
        foreach (f in campFactions()) n += f.ca_getCamps().len();
        t.ok(n > 0, n + " camps");
        ::World.Flags.set("CAT_saved", state());
        t.save("camps");
    });
});

test("loads as it was", function (t) {
    yield t.load("camps");
    t.eq(state(), ::World.Flags.get("CAT_saved"));
});
