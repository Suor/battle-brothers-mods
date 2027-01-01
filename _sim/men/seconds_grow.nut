// Men for the place of a polearm, `Sim.Second`: raised as the others, but none is hired without the
// perks he is there for
::Grow.Roles.sergeant <- {favor = "++0-+-0-", arms = "Pole", weapon = "polearm",
    hired = ::Grow.Hands, needs = ["rally_the_troops"],
    wants = {["rally_the_troops"] = 5, ["fortified_mind"] = 3, ["inspiring_presence"] = 3,
        ["rf_command"] = 2, ["rf_supporter"] = 1.5}};
// A lute takes both hands, the sword is for when it isn't played
::Grow.Roles.bard <- {favor = "+00-+-0-", arms = "One", weapon = "sword", hired = ["minstrel"],
    needs = ["bard_music", "bard_rousing"],
    wants = {["bard_music"] = 5, ["bard_rousing"] = 5, ["duelist"] = 0}};

local perkValue = ::Grow.perkValue;
::Grow.perkValue <- function (_id, _r, _weapon) {
    local name = _id.slice(5);
    return name in _r.wants ? _r.wants[name] : perkValue(_id, _r, _weapon);
};
// The best for the role of the first ::Grow.Hires who can learn it
::Grow.recruit <- function (_role, _place) {
    local r = ::Grow.Roles[_role], roster = ::World.getPlayerRoster(), best = null, top = null;
    foreach (b in clone roster.getAll()) roster.remove(b);
    ::Math.seedRandom(::Grow.Company * 1009 + _place * 17 + 5);
    local seen = 0;
    for (local fit = 0; fit < ::Grow.Hires; seen++) {
        if (seen > 5000) throw "nobody can be a " + _role;
        local b = roster.create("scripts/entity/tactical/player"), score = 0.0;
        b.setStartValuesEx([r.hired[::Math.rand(0, r.hired.len() - 1)] + "_background"]);
        local tree = b.getPerkTree(), p = b.getBaseProperties();
        if (!tree.hasPerk("perk.mastery." + r.weapon)
            || ::std.Array.any(r.needs, @(k) !tree.hasPerk("perk." + k))) {
            roster.remove(b);
            continue;
        }
        fit++;
        foreach (j, a in ::Grow.Attributes) {
            local mult = j == ::Grow.mainOf(_role) ? ::Grow.Main
                : r.favor[j] == '+' ? 1.0 : r.favor[j] == '-' ? 0.1 : 0.4;
            score += mult * (p[a] + 7.0 * b.getTalents()[j])
                / (j == ::Grow.mainOf(_role) ? 2.0 : [3.0, 3.0, 3.0, 4.0, 2.0, 3.0, 2.0, 3.0][j]);
        }
        if (best == null || score > top) {
            if (best != null) roster.remove(best);
            best = b; top = score;
        } else roster.remove(b);
    }
    ::logInfo("SEEN|" + ::Grow.Company + "|" + seen + "|END");
    return {b = best, w = r.weapon};
};
local dump = ::Grow.dump;
::Grow.dump <- function (_role, _place, _w, _b, _taken, _offers, _alts) {
    // Cards may not have shown it yet: then it's in place of the least of what he took
    local taken = clone _taken, needs = ::Grow.Roles[_role].needs;
    foreach (k in needs) if (taken.find(k) == null) {
        local least = null;
        foreach (i, p in taken) if (needs.find(p) == null && (least == null
            || ::Grow.perkValue("perk." + p, ::Grow.Roles[_role], _w)
                < ::Grow.perkValue("perk." + taken[least], ::Grow.Roles[_role], _w))) least = i;
        taken[least] = k;
    }
    dump(_role, _place, _w, _b, taken, _offers, _alts);
};
