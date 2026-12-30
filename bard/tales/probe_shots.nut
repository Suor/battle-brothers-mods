// mode: campaign seed=bard-shots fresh=1
// mods: mod_bard@dev stdlib@dev

// Screenshots of a battle for the mod page: a horn in the front line, a drum behind it.
// Run by _docs/screenshots.md with -r mod_nicknames@dev.

// [background, level, weapon, offhand, armor, helmet, x, y]: the front stands at x = 14
local company = [
    ["minstrel_background", 8, "weapons/arming_sword", "tools/bard_horn",
        "armor/barbarians/hide_and_bone_armor", "helmets/nasal_helmet", 14, 14],
    ["minstrel_background", 7, "weapons/barbarians/drum_item", null,
        "armor/leather_lamellar", "helmets/closed_mail_coif", 13, 14],
    ["sellsword_background", 9, "weapons/warbrand", null,
        "armor/lamellar_harness", "helmets/flat_top_with_mail", 14, 12],
    ["retired_soldier_background", 8, "weapons/fighting_spear", "shields/heater_shield",
        "armor/mail_hauberk", "helmets/nasal_helmet_with_mail", 14, 13],
    ["brawler_background", 7, "weapons/winged_mace", "shields/kite_shield",
        "armor/lamellar_harness", "helmets/nasal_helmet", 14, 15],
    ["barbarian_background", 8, "weapons/greataxe", null,
        "armor/barbarians/rugged_scale_armor", "helmets/barbarians/closed_scrap_metal_helmet", 14, 16],
    ["squire_background", 7, "weapons/noble_sword", "shields/heater_shield",
        "armor/mail_hauberk", "helmets/kettle_hat_with_mail", 14, 11],
    ["hedge_knight_background", 9, "weapons/longaxe", null,
        "armor/reinforced_mail_hauberk", "helmets/closed_flat_top_helmet", 13, 12],
    ["militia_background", 7, "weapons/billhook", null,
        "armor/scale_armor", "helmets/kettle_hat", 13, 13],
    ["hunter_background", 8, "weapons/war_bow", null,
        "armor/mail_shirt", "helmets/hunters_hat", 13, 15],
    ["witchhunter_background", 7, "weapons/crossbow", null,
        "armor/padded_leather", "helmets/witchhunter_hat", 13, 16]
];
local foes = [["BarbarianMarauder", "barbarian_marauder", 15, 11],
    ["BarbarianThrall", "barbarian_thrall", 15, 12], ["BarbarianMarauder", "barbarian_marauder", 15, 13],
    ["BarbarianChampion", "barbarian_champion", 15, 14], ["BarbarianThrall", "barbarian_thrall", 15, 15],
    ["BarbarianMarauder", "barbarian_marauder", 15, 16], ["BarbarianThrall", "barbarian_thrall", 16, 13],
    ["BarbarianDrummer", "barbarian_drummer", 17, 14]];

local function hire(_row) {
    local bro = ::Tales.hire(_row[0]);
    bro.getItems().clear();
    foreach (i in [2, 3, 4, 5]) {
        if (_row[i] == null) continue;
        local item = ::new("scripts/items/" + _row[i]);
        if (i > 2) item.setCondition(item.getConditionMax() * (0.75 + (_row[7] + i) % 4 * 0.07));
        ::Tales.equip(bro, item);
    }
    bro.m.XP = ::Const.LevelXP[_row[1] - 1];
    bro.updateLevel();
    bro.setHitpoints(bro.getHitpointsMax());
    return bro;
}

// Again each frame till all are there: one's tile may be taken by another yet to go
local function stage(t) {
    local nav = ::Tactical.getNavigator(), left = 0;
    local place = function (_actor, _x, _y) {
        local tile = ::Tactical.getTileSquare(_x, _y);
        if (_actor.getTile().ID == tile.ID) return;
        left++;
        if (tile.IsEmpty && !nav.isTravelling(_actor))
            nav.teleport(_actor, tile, null, null, false);
    };
    foreach (i, bro in t.state.bros) place(bro, company[i][6], company[i][7]);
    foreach (i, foe in ::Tales.hostiles()) place(foe, foes[i][2], foes[i][3]);
    return left == 0;
}
local function hurt(t) {
    foreach (i, bro in t.state.bros) {
        bro.setFatigue(35 + i * 7 % 30);
        bro.setHitpoints(bro.getHitpointsMax() * (0.6 + i * 13 % 40 / 100.0));
        bro.setDirty(true);
    }
    foreach (i, foe in ::Tales.hostiles()) foe.setHitpoints(foe.getHitpointsMax() * (0.7 + i % 3 * 0.1));
}
local function hideBars(t) {
    if (::Settings.getTempGameplaySettings().ShowOverlayStats)
        ::Tactical.State.topbar_options_onToggleStatsOverlaysButtonClicked();
    t.js("$('.turnsequencebar-module .stats-panel').css('visibility', 'hidden'), true");
}
local shoot = @(_name) @(t) t.shot(_name);
local function blow(_i, _skill) {
    return function (t) {
        local bro = t.state.bros[_i];
        bro.setActionPoints(9);
        bro.setFatigue(0);
        bro.getSkills().getSkillByID(_skill).use(bro.getTile());
    };
}

test("a battle", function (t) {
    foreach (bro in t.roster()) ::World.getPlayerRoster().remove(bro);
    t.state.bros <- company.map(@(row) hire(row));
    t.state.bros[0].getSkills().add(::new("scripts/skills/perks/perk_bard_music"));
    t.state.bros[0].getBaseProperties().Initiative = 900;
    local steps = [stage, ::Tales.wait(60), hurt, hideBars,
        @(t) ::Tactical.getCamera().moveToTile(::Tactical.getTileSquare(15, 14)), ::Tales.wait(120),
        shoot("before"), blow(0, "actives.bard_horn")];
    foreach (i, n in [10, 15, 20, 20]) steps.extend([::Tales.wait(n), shoot("horn_" + i)]);
    steps.extend([::Tales.wait(150), blow(1, "actives.bard_drum"), ::Tales.wait(25), shoot("drum")]);
    yield t.battle({faction = "Barbarians", terrain = "tactical.tundra", player = ::Tales.scripted(steps, @() null),
        entities = foes.map(@(f) ::Tales.unit(f[0], "humans/" + f[1]))});
});
