// mode: campaign seed=fixes-shots fresh=1
// mods: mod_fixes@dev mod_msu stdlib@dev

// Screenshots for the mod page: a taunt, the combat log, a temple and ammo to refill.
// Run by _docs/screenshots.md with -r mod_nicknames@dev.

// [background, level, weapon, offhand, armor, helmet, x, y]: the front stands at x = 14
local company = [
    ["retired_soldier_background", 9, "weapons/fighting_spear", "shields/heater_shield",
        "armor/mail_hauberk", "helmets/nasal_helmet_with_mail", 14, 14],
    ["sellsword_background", 9, "weapons/warbrand", null,
        "armor/lamellar_harness", "helmets/flat_top_with_mail", 14, 12],
    ["brawler_background", 7, "weapons/winged_mace", "shields/kite_shield",
        "armor/lamellar_harness", "helmets/nasal_helmet", 14, 13],
    ["squire_background", 7, "weapons/noble_sword", "shields/heater_shield",
        "armor/mail_hauberk", "helmets/kettle_hat_with_mail", 14, 15],
    ["hedge_knight_background", 9, "weapons/greataxe", null,
        "armor/reinforced_mail_hauberk", "helmets/closed_flat_top_helmet", 14, 16],
    ["militia_background", 7, "weapons/billhook", null,
        "armor/scale_armor", "helmets/kettle_hat", 13, 13],
    ["hunter_background", 8, "weapons/war_bow", null,
        "armor/mail_shirt", "helmets/hunters_hat", 13, 15],
    ["witchhunter_background", 7, "weapons/crossbow", null,
        "armor/padded_leather", "helmets/witchhunter_hat", 13, 14]
];
local foes = [["BanditRaider", "bandit_raider", 15, 12], ["BanditThug", "bandit_thug", 15, 13],
    ["BanditLeader", "bandit_leader", 15, 14], ["BanditRaider", "bandit_raider", 15, 15],
    ["BanditThug", "bandit_thug", 15, 16], ["BanditMarksman", "bandit_marksman", 17, 14]];

local function hire(_row) {
    local bro = ::Tales.hire(_row[0]);
    bro.getItems().clear();
    foreach (i in [2, 3, 4, 5]) {
        if (_row[i] == null) continue;
        local item = ::new("scripts/items/" + _row[i]);
        if (i > 2) item.setCondition(item.getConditionMax() * (0.75 + (_row[7] + i) % 4 * 0.07));
        ::Tales.equip(bro, item);
    }
    if (_row[2] == "weapons/war_bow") ::Tales.equip(bro, "scripts/items/ammo/quiver_of_arrows");
    if (_row[2] == "weapons/crossbow") ::Tales.equip(bro, "scripts/items/ammo/quiver_of_bolts");
    if (_row[2] == "weapons/war_bow" || _row[2] == "weapons/crossbow")
        bro.getItems().addToBag(::new("scripts/items/weapons/falchion"));
    bro.m.XP = ::Const.LevelXP[_row[1] - 1];
    bro.updateLevel();
    bro.setHitpoints(bro.getHitpointsMax());
    return bro;
}
local function setup(t) {
    foreach (bro in t.roster()) ::World.getPlayerRoster().remove(bro);
    t.state.bros <- company.map(@(row) hire(row));
}
local shoot = @(_name) @(t) t.shot(_name);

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
local function hitsOn(_i, _skill, _x, _y) {
    return function (t) {
        local bro = t.state.bros[_i];
        bro.setActionPoints(9);
        bro.setFatigue(0);
        bro.getSkills().getSkillByID(_skill).use(::Tactical.getTileSquare(_x, _y));
    };
}

test("a battle", function (t) {
    setup(t);
    local tank = t.state.bros[0];
    tank.getSkills().add(::new("scripts/skills/perks/perk_taunt"));
    tank.getBaseProperties().Initiative = 900;
    local steps = [stage, ::Tales.wait(60),
        @(t) ::Tactical.getCamera().moveToTile(::Tactical.getTileSquare(15, 14)), ::Tales.wait(120),
        hitsOn(0, "actives.taunt", 15, 14)];
    foreach (i, n in [12, 14, 8, 8, 8]) steps.extend([::Tales.wait(n), shoot("taunt_" + i)]);
    steps.push(::Tales.wait(120));
    foreach (n in [1, 2, 3]) steps.extend([hitsOn(0, "actives.thrust", 15, 14), ::Tales.wait(90)]);
    steps.extend([@(t) ::Tactical.EventLog.m.JSHandle.asyncCall("fixesToggle", null),
        ::Tales.wait(60), shoot("log")]);
    yield t.battle({terrain = "tactical.plains", player = ::Tales.scripted(steps, @() null),
        entities = foes.map(@(f) ::Tales.unit(f[0], "enemies/" + f[1]))});
});

test("a temple", function (t) {
    setup(t);
    foreach (i, id in ["injury/sickness_injury", "injury/cut_arm_injury", "injury/broken_leg_injury"])
        t.state.bros[i].getSkills().add(::new("scripts/skills/" + id));
    t.state.bros[0].getSkills().add(::new("scripts/skills/injury/injured_shoulder_injury"));
    t.state.bros[6].getItems().getItemAtSlot(::Const.ItemSlot.Ammo).setAmmo(2);
    t.state.bros[7].getItems().getItemAtSlot(::Const.ItemSlot.Ammo).setAmmo(3);
    ::World.Assets.setAmmo(0);
    ::World.State.updateTopbarAssets();
    yield t.frames(60);
    t.hover(".topbar-assets-module .is-ammo > *");
    yield t.frames(90);
    t.shot("ammo");
    t.js("$('.tooltip-module').addClass('display-none').removeClass('display-block')");
    t.state.town <- ::Tales.townWith("building.temple");
    ::World.State.enterLocation(t.state.town);
    yield t.until(@(t) ::World.State.getTownScreen().isVisible()
        && !::World.State.getTownScreen().isAnimating(), 200, "the town screen is shown");
    t.state.town.getBuilding("building.temple").onClicked(::World.State.getTownScreen());
    yield t.untilJs("$('.list-entry:visible .name').length > 0");
    yield t.frames(90);
    t.hover(".list-entry:visible .name");
    yield t.untilJs("$('.ui-control-tooltip-module:visible').css('opacity') > 0.98", 600);
    t.shot("temple");
});
