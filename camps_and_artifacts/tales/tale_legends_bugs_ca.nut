// mode: campaign seed=bbtest-battle fresh=1
// matrix: legends19, legends20
// mods: mod_camps_and_artifacts@dev mod_fixes@dev stdlib@dev
//       legends19: mod_legends==19.4.23
//       legends20: mod_legends==20.0.0
// include: lib/helpers.nut

// BUGS.md KB4, KB7, KB16, KB17 on the real Legends 19.4.23 and 20.0.0 (Legends brings
// its own mod_hooks, so no hackflow shim). Without mod_fixes a barbarian's AI may hang a battle.

test("Legends and C&A are loaded", function (t) {
    t.ok(::mods_getRegisteredMod("mod_legends") != null, "mod_legends");
    t.ok(::mods_getRegisteredMod("mod_camps_and_artifacts") != null, "mod_camps_and_artifacts");
    local body = t.roster()[0].getItems().getItemAtSlot(::Const.ItemSlot.Body);
    t.probe("a starting bro's body armor", body == null ? null : body.ClassName);
});

// #7: a plain Handgonne showed as "Famed" with C&A (Legends + SSU).
test("CA-KB7 legends: a plain Handgonne isn't Famed", function (t) {
    local g = ::new("scripts/items/weapons/oriental/handgonne");
    t.eq(g.isItemType(::Const.Items.ItemType.Named), false, "Named flag");
    t.eq(g.isItemType(::Const.Items.ItemType.Artifact), false, "Artifact flag");
    local text = "";
    foreach (row in g.getTooltip()) if ("text" in row && row.text != null) text += row.text + "\n";
    t.probe("name", g.getName());
    t.eq(text.find("Famed"), null, "CA-KB7: tooltip has no 'Famed'");
});

// #16: artifact armor isn't Legends' layered armor; vanilla attachments from camp loot don't fit layered armor.
test("CA-KB16 legends: artifact body armors are Legends layered armor",
     {xfail = "a known limitation, how to lift it is an open question of PLAN_legends.md"},
     function (t) {
    local notLayered = [];
    foreach (s in ::CAT.artifactScripts("armor/")) {
        local a = ::new(s);
        if (!::isKindOf(a, "legend_armor")) notLayered.push(a.ClassName);
    }
    t.probe("artifact armors", ::CAT.artifactScripts("armor/").len());
    t.eq(notLayered, [], "CA-KB16: artifact armors without Legends layers");
});

test("CA-KB16 legends: armor attachments C&A camps drop fit a bro's layered armor", function (t) {
    local bro = t.roster()[0];
    local body = bro.getItems().getItemAtSlot(::Const.ItemSlot.Body);
    t.ok(body != null && ::isKindOf(body, "legend_armor"), "the bro wears layered armor");
    local loot = [], fits = {};
    foreach (name in ["noble_tower", "noble_barracks", "citystate_tower", "citystate_barracks",
            "nomad_heretic", "bandit_usurper"]) {
        local camp = ::new("scripts/entity/world/locations/" + name + "_location");
        for (local i = 0; i < 100; i++) camp.onDropLootForPlayer(loot);
    }
    foreach (item in loot) {
        if (item == null || item.ClassName in fits) continue;
        if (item.ClassName.find("_upgrade") == null) continue;
        fits[item.ClassName] <- false;
        try {
            item.onUse(bro);
            fits[item.ClassName] = body.getUpgrade(item.getType()) == item;
        } catch (e) { t.log(item.ClassName + ": " + e); }
    }
    local want = {};
    foreach (name in ["metal_plating", "metal_pauldrons", "mail_patch", "leather_shoulderguards",
            "leather_neckguard", "joint_cover", "heraldic_plates", "double_mail"])
        want["legend_" + name + "_upgrade"] <- true;
    t.eq(fits, want, "CA-KB16: the dropped attachments, all put on a layered armor");
});

// #17 (the Legends part, SSU doesn't boot on Legends 19.4): every faction's C&A camp action updates.
test("CA-KB17 legends: every faction updates without errors, also after a load", function (t) {
    local errs = t.state.errs <- [];
    local run = function (t) {
        foreach (f in ::World.FactionManager.getFactions()) {
            if (f == null) continue;
            foreach (a in f.m.Deck) {
                if (a.getID().find("camp_action") == null) continue;
                try { a.update(false); } catch (e) { t.state.errs.push([f.ClassName, a.getID(), e]); }
            }
        }
    };
    run(t);
    t.save("ca_kb17_lg");
    yield t.load("ca_kb17_lg");
    run(t);
    t.eq(errs, [], "CA-KB17: camp action errors");
    yield t.days(3, {quiet = true});
});

// #4: a barbarian using Barbarian Fury crashed the game (Legends + C&A). AI plays both sides against barbarians.
test("CA-KB4 legends: battles against barbarians with Barbarian Fury end without errors", function (t) {
    foreach (i in [0, 1, 2]) {
        ::Tales.toughen();
        yield t.battle({spawn = "Barbarians", faction = "Barbarians", resources = 200, terrain = "tactical.snow"});
        t.probe("battle " + i, t.result);
    }
    t.ok(true, "no errors");
});

// #18: Legends' cultist perks read the layers of the worn head/body item; an artifact one has none. The error leaves
// the bro's skill container mid-update, and a save with him in them doesn't load.
local cultPerks = function () {
    return "LegendDedication" in ::Legends.Perk ? ["LegendDedication", "LegendPenance"] : ["LegendSpecCultHood", "LegendSpecCultArmor"];
};
local cultBro = function (t, name) {
    local bro = ::Tales.hire("farmhand_background", null, name);
    // no game path hands a bro a given perk but the perk tree's UI
    foreach (p in cultPerks()) ::Legends.Perks.grant(bro, ::Legends.Perk[p]);
    return bro;
};
local stuck = function (bro) {
    bro.getSkills().add(::new("scripts/skills/traits/strong_trait"));
    return {updating = bro.getSkills().m.IsUpdating, strongAdded = bro.getSkills().hasSkill("trait.strong")};
};

test("CA-KB18 legends: a cultist bro takes artifact armor and helmet without errors", function (t) {
    t.probe("perks", cultPerks());
    local control = cultBro(t, "Control");
    t.eq(stuck(control), {updating = false, strongAdded = true}, "a cultist bro in Legends armor updates");

    local bro = cultBro(t, "Cultist");
    local errs = [];
    foreach (s in ["scripts/items/helmets/artifact/artifact_wolf_helmet", "scripts/items/armor/artifact/artifact_black_leather_armor"]) {
        try { ::Tales.equip(bro, s); } catch (e) { errs.push(e); }
    }
    t.probe("equip errors", errs);
    t.eq(errs, [], "CA-KB18: equipping artifacts on a cultist bro");
    t.eq(stuck(bro), {updating = false, strongAdded = true}, "CA-KB18: the bro's skills still update");

    t.save("ca_kb18_lg");
    yield t.load("ca_kb18_lg");
    local loaded = ::Tales.byName("Cultist");
    t.ok(loaded != null, "the save loads with the bro");
    t.probe("after load", stuck(loaded));
    foreach (slot in ["Head", "Body"]) {
        local e = null;
        try { loaded.getItems().unequip(loaded.getItems().getItemAtSlot(::Const.ItemSlot[slot])); } catch (err) { e = err; }
        t.probe("unequip " + slot, e);
    }
    t.probe("after unequip", stuck(loaded));
    yield t.days(2, {quiet = true});
    t.probe("after days", stuck(loaded));
});
