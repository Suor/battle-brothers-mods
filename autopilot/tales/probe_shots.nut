// mode: campaign seed=bbtest-battle fresh=1
// mods: mod_autopilot_new@dev mod_ap_probe stdlib@dev
// needs: ui
// include: lib/helpers.nut

// Screenshots of the UI: the turn bar with Autopilot's buttons. Run with --env app, by name (not a tale_ file, so
// suites skip it).

local BAR = "Screens.TacticalScreen.getModule('TurnSequenceBarModule')";

test("the turn bar", function (t) {
    t.state.shot <- null;
    yield t.battle({entities = ::Tales.thugs(3), fight = false, maxFrames = 6000, player = function (t) {
        if (!::APT.playerTurnReady() || t.state.shot != null) return;
        t.state.shot = t.shot("turn_bar");
        t.probe("bar", t.js("(function (b) { var o = b.offset(); return [o.left, o.top, b.outerWidth(), b.outerHeight()]; })("
            + BAR + ".mWaitAll.button.closest('.l-button').parent())"));
        ::Tales.killAll();
    }});
    t.probe("shot", t.state.shot);
});


// The AI popup with its third button, then that button pressed: only the active bro goes on AI.
local DIALOG = "Screens.DialogScreen";
test("the AI popup", function (t) {
    t.state.phase <- "press";
    t.state.res <- {};
    yield t.battle({entities = ::Tales.thugs(3), fight = false, maxFrames = 6000, player = function (t) {
        switch (t.state.phase) {
            case "press":
                if (!::APT.playerTurnReady()) return;
                ::Tactical.TurnSequenceBar.onAIButtonPressed();
                t.state.phase = "shot";
                return;
            case "shot":
                if (!::APT.dialogReady() || !t.js(DIALOG + ".mContainer.css('opacity') == 1")) return;
                t.state.res.shot <- t.shot("ai_popup");
                t.state.res.buttons <- t.js(DIALOG + ".mButtonBar.find('.l-button-text, .label').map(function () { return $(this).text(); }).get()");
                t.state.res.layout <- t.js("(function (d) { var x = function (s) { var e = d.mContainer.find(s); return [Math.round(e.offset().left), Math.round(e.outerWidth())]; };"
                    + " return {dialog: x('.l-dialog-container > div'), text: x('.dialog-text'), bar: x('.l-button-bar')}; })(" + DIALOG + ")");
                t.state.res.active <- ::Tactical.TurnSequenceBar.getActiveEntity().getName();
                t.js(DIALOG + ".mButtonBar.find('.l-autopilot-one-button > *').first().click()");
                t.state.phase = "check";
                return;
            case "check":
                if (::APT.dialogShown()) return;
                t.state.res.onAI <- ::APT.company().filter(@(_, b) ::Autopilot.isUnderAIControl(b)).map(@(b) b.getName());
                t.state.res.isOnAI <- ::Tactical.TurnSequenceBar.m.IsOnAI;
                ::Tactical.State.showDialogPopup("Other", "Another popup", @() null, null);
                t.state.phase = "other";
                return;
            case "other":
                if (!::APT.dialogReady()) return;
                t.state.res.otherButtons <- t.js(DIALOG + ".mButtonBar.find('.l-button-text, .label').map(function () { return $(this).text(); }).get()");
                ::APT.cancelDialog();
                t.state.phase = "done";
                ::Tales.killAll();
                return;
        }
    }});
    t.probe("res", t.state.res);
});

// A full company holding the line against bandits, the shield wall button hovered: the turn bar's buttons in a battle.
// Run with --env app: ui draws no map.
// [background, level, weapon, offhand, armor, helmet, formation slot]; slots 0-8 front row, 9-17 second.
local company = [
    ["hedge_knight_background",    9, "weapons/greatsword",     null,                    "armor/reinforced_mail_hauberk", "helmets/closed_flat_top_helmet", 4],
    ["retired_soldier_background", 8, "weapons/fighting_spear", "shields/heater_shield", "armor/mail_hauberk",            "helmets/nasal_helmet_with_mail", 3],
    ["militia_background",         7, "weapons/fighting_spear", "shields/kite_shield",   "armor/scale_armor",             "helmets/kettle_hat_with_mail",   5],
    ["brawler_background",         7, "weapons/winged_mace",    "shields/kite_shield",   "armor/lamellar_harness",        "helmets/nasal_helmet_with_mail", 2],
    ["squire_background",          6, "weapons/noble_sword",    "shields/heater_shield", "armor/mail_hauberk",            "helmets/flat_top_with_mail",     6],
    ["deserter_background",        6, "weapons/military_pick",  "shields/heater_shield", "armor/scale_armor",             "helmets/kettle_hat_with_mail",   1],
    ["sellsword_background",       8, "weapons/greataxe",       null,                    "armor/lamellar_harness",        "helmets/flat_top_with_mail",     7],
    ["farmhand_background",        6, "weapons/billhook",       null,                    "armor/mail_shirt",              "helmets/kettle_hat_with_mail",   13],
    ["lumberjack_background",      5, "weapons/longaxe",        null,                    "armor/basic_mail_shirt",        "helmets/mail_coif",              15],
    ["hunter_background",          7, "weapons/war_bow",        "ammo/quiver_of_arrows", "armor/padded_leather",          "helmets/padded_kettle_hat",      12],
    ["poacher_background",         5, "weapons/hunting_bow",    "ammo/quiver_of_arrows", "armor/gambeson",                "helmets/full_aketon_cap",        16],
    ["witchhunter_background",     5, "weapons/crossbow",       "ammo/quiver_of_bolts",  "armor/padded_leather",          "helmets/full_aketon_cap",        14],
];
local perks = {
    melee = ["perk.colossus", "perk.recover", "perk.steel_brow", "perk.quick_hands", "perk.battle_forged",
        "perk.reach_advantage", "perk.berserk", "perk.killing_frenzy", "perk.indomitable"],
    ranged = ["perk.fast_adaption", "perk.recover", "perk.quick_hands", "perk.pathfinder", "perk.bullseye",
        "perk.footwork", "perk.anticipation", "perk.head_hunter", "perk.overwhelm"]
};
local function levelUp(_bro, _level, _ranged) {
    _bro.m.XP = ::Const.LevelXP[_level - 1];
    _bro.updateLevel();
    local picks = _ranged ? [["rangeSkill", "fatigue", "hitpoints"], ["rangeSkill", "initiative", "rangeDefense"]]
        : [["hitpoints", "meleeSkill", "meleeDefense"], ["meleeSkill", "fatigue", "bravery"]];
    for (local i = 0; _bro.getLevelUps() > 0; i++) {
        local up = _bro.getAttributeLevelUpValues();
        local v = {hitpointsIncrease = 0, braveryIncrease = 0, maxFatigueIncrease = 0, initiativeIncrease = 0,
            meleeSkillIncrease = 0, rangeSkillIncrease = 0, meleeDefenseIncrease = 0, rangeDefenseIncrease = 0};
        foreach (a in picks[i % 2]) v[(a == "fatigue" ? "maxFatigue" : a) + "Increase"] = up[a + "Increase"];
        _bro.setAttributeLevelUpValues(v);
    }
}
local function setupCompany(t) {
    foreach (bro in t.roster()) ::World.getPlayerRoster().remove(bro);
    foreach (i, row in company) {
        local bro = ::Tales.hire(row[0], row[6]);
        foreach (j, path in [row[2], row[3], row[4], row[5]]) {
            if (path == null) continue;
            local item = ::new("scripts/items/" + path);
            if (::std.Util.isKindOf(item, "ammo")) item.setAmmo(item.getAmmoMax() - 3 - i % 5);
            else {
                local wear = row[6] <= 8 ? [0.91, 0.68, 0.78, 0.84][j] : [0.96, 1.0, 0.88, 0.93][j];
                item.setCondition(item.getConditionMax() * (wear - (i % 4) * 0.05));
            }
            ::Tales.equip(bro, item);
        }
        local ranged = row[2].find("bow") != null;
        levelUp(bro, row[1], ranged);
        foreach (p in perks[ranged ? "ranged" : "melee"]) if (bro.getPerkPoints() > 0) bro.unlockPerk(p);
        bro.setHitpoints(bro.getHitpointsMax() * [1.0, 0.82, 0.93, 0.71][i % 4]);
    }
}
local bandits = [];
foreach (u in [["BanditLeader", "bandit_leader", 0], ["BanditRaider", "bandit_raider", 0], ["BanditRaider", "bandit_raider", 0],
        ["BanditRaider", "bandit_raider", 0], ["BanditRaider", "bandit_raider", 0], ["BanditThug", "bandit_thug", 0],
        ["BanditThug", "bandit_thug", 0], ["BanditThug", "bandit_thug", 0], ["BanditMarksman", "bandit_marksman", 1],
        ["BanditMarksman", "bandit_marksman", 1], ["BanditPoacher", "bandit_poacher", 1]])
    bandits.push(::Tales.unit(u[0], "enemies/" + u[1], u[2]));

// Bandits close enough to fill the frame, a shield bro's turn: the camera is on the shield wall.
local function lineReady(_e) {
    local offhand = _e.getItems().getItemAtSlot(::Const.ItemSlot.Offhand);
    if (offhand == null || !::std.Util.isKindOf(offhand, "shield")) return false;
    local near = 99;
    foreach (h in ::Tales.hostiles()) {
        local d = h.getTile().getDistanceTo(_e.getTile());
        if (d < near) near = d;
    }
    return ::Time.getRound() >= 2 && near <= 4 || ::Time.getRound() >= 5;
}
// The tile midway between the company and the bandits.
local function battleCenter() {
    local sums = [[0, 0, 0], [0, 0, 0]];
    foreach (i, units in [::APT.company(), ::Tales.hostiles()])
        foreach (u in units) {
            local tile = u.getTile();
            sums[i][0] += tile.SquareCoords.X; sums[i][1] += tile.SquareCoords.Y; sums[i][2]++;
        }
    local x = (sums[0][0] / sums[0][2] + sums[1][0] / sums[1][2]) / 2, y = (sums[0][1] / sums[0][2] + sums[1][1] / sums[1][2]) / 2;
    return ::Tactical.getTileSquare(x, y);
}

local UI_READY = "(function (b) { return b.mShieldWall.container.hasClass('display-block')"
    + " && b.mContainer.css('opacity') == 1 && b.mSkillsContainer.css('opacity') == 1 && b.mStatsContainer.css('opacity') == 1; })(" + BAR + ")";
// vanilla fades a tooltip in to 0.99
local TIP_READY = "$('.tooltip-module').hasClass('display-block') && $('.tooltip-module').css('opacity') >= 0.99";

test("the turn bar in a battle", function (t) {
    setupCompany(t);
    t.state.phase <- "wait";
    t.state.shots <- [];
    yield t.battle({entities = bandits, fight = false, maxFrames = 20000, player = function (t) {
        local e = ::Tactical.TurnSequenceBar.getActiveEntity();
        switch (t.state.phase) {
            case "wait":
                if (!::APT.playerTurnReady()) return;
                if (!lineReady(e)) { ::Tactical.TurnSequenceBar.onNextTurnButtonPressed(); return; }
                ::Tactical.getCamera().moveToTile(battleCenter());
                t.state.phase = "ui";
                return;
            case "ui":
                if (::Tactical.getCamera().isMoving() || !t.js(UI_READY)) return;
                t.state.shots.push(t.shot("turn_bar_battle"));
                local at = t.js("(function (b) { var o = b.offset(); return [o.left + b.outerWidth() * 0.85, o.top + b.outerHeight() * 0.85]; })("
                    + BAR + ".mShieldWall.button)");
                ::UI.setCursorPosition(at[0].tointeger(), at[1].tointeger());
                t.js(BAR + ".mShieldWall.button.trigger('mouseenter')");
                t.state.phase = "tip";
                return;
            case "tip":
                if (!t.js("$('.tooltip-module').hasClass('display-block')")) return;
                // Above the whole button block, as it would sit over a top-row button: it hides half the buttons else.
                // Moved while fading in, so the shot's frame, painted some frames behind the page, has it moved.
                t.js("(function (b, tip) { var top = Math.min.apply(null, b.mEndTurnButtonContainer.parent().children()"
                    + ".map(function () { return $(this).offset().top; }).get());"
                    + " tip.css('top', (top - tip.outerHeight() - 6) + 'px'); })(" + BAR + ", $('.tooltip-module'))");
                t.state.phase = "fade";
                return;
            case "fade":
                if (!t.js(TIP_READY)) return;
                t.state.shots.push(t.shot("turn_bar_battle_tooltip"));
                t.state.phase = "done";
                ::Tales.killAll();
                return;
        }
    }});
    t.probe("shots", t.state.shots);
});
