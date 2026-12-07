// Each companion type unleashed next to its wild kin, compared.

::ACT.Kin <- [
    ["Wardog", "scripts/entity/tactical/wardog"], ["Warhound", "scripts/entity/tactical/warhound"],
    ["Warwolf", "scripts/entity/tactical/warwolf"], ["Direwolf", "scripts/entity/tactical/enemies/direwolf"],
    ["DirewolfFrenzied", "scripts/entity/tactical/enemies/direwolf_high"],
    ["Hyena", "scripts/entity/tactical/enemies/hyena"], ["HyenaFrenzied", "scripts/entity/tactical/enemies/hyena_high"],
    ["Spider", "scripts/entity/tactical/enemies/spider"], ["Snake", "scripts/entity/tactical/enemies/serpent"],
    ["Nacho", "scripts/entity/tactical/enemies/ghoul"], ["Alp", "scripts/entity/tactical/enemies/alp"],
    ["Unhold", "scripts/entity/tactical/enemies/unhold"], ["Schrat", "scripts/entity/tactical/enemies/schrat"],
    ["Noodle", "scripts/entity/tactical/enemies/lindwurm"],
];

local function skillIDs(_actor) {
    local ids = [];
    foreach (s in _actor.getSkills().m.Skills) if (!s.isGarbage()) ids.push(s.getID());
    return ids;
}

// The kin's perks and effects: actives are AC's own versions, terrain and special.* are not the kit,
// a perk's effect comes with the perk.
local function kit(_ids) {
    return _ids.filter(@(_, id) id.find("perk.") == 0
        || id.find("effects.") == 0 && _ids.find("perk." + id.slice(8)) == null);
}

// A test: every companion type unleashed next to its kin has the kin's perks and effects and its Reach.
::ACT.kinGaps <- function (t) {
    local restore = "Reforged" in ::getroottable() ? ::Tales.tolerateRfAI() : @() null;
    ::Tales.toughen();
    t.state.id <- t.roster()[0].getID();
    local out = t.state.out <- {missing = {}, reach = {}};
    yield t.battle({spawn = "BanditRaiders", resources = 40, player = ::Tales.scripted([function (t) {
        local bro = ::Tactical.getEntityByID(t.state.id), used = {};
        foreach (p in ::ACT.Kin) {
            local c = ::ACT.unleash(bro, ::Const.Companions.TypeList[p[0]], ::Tales.freeTile(used));
            local e = ::Tales.spawn(p[1], ::Tales.freeTile(used), ::Const.Faction.PlayerAnimals);
            local have = skillIDs(c);
            c.getSkills().update();
            e.getSkills().update();
            t.state.out.missing[p[0]] <- kit(skillIDs(e)).filter(@(_, id) have.find(id) == null);
            if ("Reforged" in ::getroottable())
                t.state.out.reach[p[0]] <- [c.getCurrentProperties().getReach(), e.getCurrentProperties().getReach()];
        }
    }], @(t) ::Tactical.getEntityByID(t.state.id))});
    restore();
    local none = {}, same = {};
    foreach (p in ::ACT.Kin) none[p[0]] <- [];
    foreach (k, r in out.reach) same[k] <- [r[1], r[1]];
    t.eq(out.missing, none, "the kin's perks and effects the companion lacks");
    t.eq(out.reach, same, "[companion, kin] Reach");
}
