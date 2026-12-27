// mode: campaign seed=bbtest-battle fresh=1
// mods: mod_stupid_game@dev mod_hooks mod_msu stdlib@dev

local ID = "trait.sg_tempered";
local function bonuses(_bro) {
    local ret = {};
    foreach (key in ["Cultist" "Endurance" "Quickness" "Resolve" "Mad" "TeamPlayer" "Finger" "Ear"])
        if (::StupidGame.has(_bro, key)) ret[key] <- _bro.getFlags().get("sg." + key);
    return ret;
}
local function newOnes(_bro) {
    local trait = _bro.getSkills().getSkillByID(ID);
    return trait == null ? null : trait.m.New;
}
local function resultIcons(_bro) {
    return ::UIDataHelper.convertStatisticsEntityToUIData(_bro).injuries.map(@(i) i.id);
}
local function smash(_victim, _killer, _fatality = ::Const.FatalityType.Smashed) {
    local skill = _killer == null ? null : ::Tales.attack(_killer);
    _victim.kill(_killer, skill, _fatality);
}
local function plain(_text) {
    local re = regexp(@"\[/?color[^\]]*\]"), m;
    while ((m = re.search(_text)) != null) _text = _text.slice(0, m.begin) + _text.slice(m.end);
    return _text;
}
local function day() { return ::World.getTime().Days }
// Closures made outside a test: in 3.0 those made in a generator lose its locals after a yield
local function byId(_id) { return @() ::Tales.byId(_id) }
// The bro on turn kills all bros but `_keep - 1` others, or they just die; he can't die mid-turn
local Butcher = {id = null};
local Stood = {ids = []};
local function massacre(_keep, _byButcher, _fatality = ::Const.FatalityType.Smashed) {
    return function () {
        local butcher = ::Tactical.TurnSequenceBar.getActiveEntity();
        if (butcher == null || !butcher.isPlayerControlled()) return false;
        Butcher.id = butcher.getID();
        local others = ::Tactical.Entities.getInstancesOfFaction(::Const.Faction.Player)
            .filter(@(_, b) b.getID() != Butcher.id);
        foreach (bro in others.slice(_keep - 1)) smash(bro, _byButcher ? butcher : null, _fatality);
    }
}
local butcher = @() ::Tales.byId(Butcher.id);
// All but _keep struck down, they'll live
local function strikeDown(_keep) {
    return function () {
        local ret = massacre(_keep, false, ::Const.FatalityType.None)();
        Stood.ids = ::Tactical.Entities.getInstancesOfFaction(::Const.Faction.Player).filter(@(_, b) b.isAlive()).map(@(b) b.getID());
        return ret;
    }
}
local function smashEach(_killerIds) {
    return function () {
        foreach (i, enemy in ::Tales.hostiles()) smash(enemy, ::Tales.byId(_killerIds[i]));
    }
}
local function strip(_nakedId, _dressedId) {
    return function () {
        foreach (id in [_nakedId, _dressedId]) {
            local bro = ::Tales.byId(id);
            foreach (slot in [::Const.ItemSlot.Head, ::Const.ItemSlot.Body])
                if (id == _nakedId) bro.getItems().getItemAtSlot(slot).setArmor(0);
            bro.setHitpoints(::Math.floor(bro.getHitpointsMax() * 0.2));
        }
    }
}

test("a plain battle gives nothing", function (t) {
    ::Tales.toughen();
    yield t.battle({entities = ::Tales.thugs(2)});
    t.eq(t.roster().map(@(b) b.getSkills().hasSkill(ID)), array(t.roster().len(), false), "tempered");
});

test("cultist: one rank a battle, 5 kills, then 6", function (t) {
    local bro = ::Tales.hireTough("sellsword_background");
    local killer = byId(bro.getID());

    yield t.battle({entities = ::Tales.thugs(7), player = ::Tales.scripted([], killer)});
    t.eq(bro.getCombatStats().Kills, 7, "kills");
    t.eq(bonuses(bro), {Cultist = 1}, "rank 1 only");
    t.eq(newOnes(bro), ["Cultist"], "new");
    t.eq(resultIcons(bro), [ID], "shown with injuries after battle");

    yield t.battle({entities = ::Tales.thugs(5), player = ::Tales.scripted([], killer)});
    t.eq(bonuses(bro), {Cultist = 1}, "5 kills don't make rank 2");
    t.eq(newOnes(bro), [], "nothing new");
    t.eq(resultIcons(bro), [], "not shown");

    yield t.battle({entities = ::Tales.thugs(6), player = ::Tales.scripted([], killer)});
    t.eq(bonuses(bro), {Cultist = 2}, "6 kills make rank 2");
});

test("endurance: naked at a quarter of health", function (t) {
    local naked = ::Tales.hireTough(), dressed = ::Tales.hireTough();
    foreach (bro in [naked, dressed]) {
        ::Tales.equip(bro, "scripts/items/armor/padded_surcoat");
        ::Tales.equip(bro, "scripts/items/helmets/hood");
    }
    yield t.battle({entities = ::Tales.thugs(1),
        player = ::Tales.scripted([strip(naked.getID(), dressed.getID())], byId(naked.getID()))});
    t.eq(bonuses(naked), {Endurance = day()}, "naked");
    t.eq(bonuses(dressed), {}, "dressed");
});

local function strikeNaked(_id) {
    return function () {
        local bro = ::Tales.byId(_id);
        foreach (slot in [::Const.ItemSlot.Head, ::Const.ItemSlot.Body]) {
            local item = bro.getItems().getItemAtSlot(slot);
            if (item != null) item.setArmor(0);
        }
        bro.setHitpoints(1);
        bro.kill(null, null, ::Const.FatalityType.None);
    }
}

test("endurance: not for one struck down with a scar", function (t) {
    local naked = ::Tales.hireTough(), dressed = ::Tales.hireTough();
    ::World.Assets.m.IsSurvivalGuaranteed = true;
    yield t.battle({entities = ::Tales.thugs(1),
        player = ::Tales.scripted([strikeNaked(naked.getID())], byId(dressed.getID()))});
    ::World.Assets.m.IsSurvivalGuaranteed = false;
    local bro = ::Tales.byId(naked.getID());
    t.eq(bro.getSkills().query(::Const.SkillType.PermanentInjury).len(), 1, "scarred");
    local got = bonuses(bro);
    foreach (scar in ["Finger" "Ear"]) if (scar in got) delete got[scar];
    t.eq(got, {}, "no endurance");
});

test("quickness: 100+ kills, 2 a battle", function (t) {
    local quick = ::Tales.hireTough(), slow = ::Tales.hireTough();
    quick.getLifetimeStats().Kills = 198; quick.getLifetimeStats().Battles = 99;
    slow.getLifetimeStats().Kills = 197; slow.getLifetimeStats().Battles = 99;
    local killers = [quick.getID(), quick.getID(), slow.getID()];
    yield t.battle({entities = ::Tales.thugs(3), player = ::Tales.scripted([smashEach(killers)])});
    t.eq([quick.getLifetimeStats(), slow.getLifetimeStats()].map(@(s) [s.Kills, s.Battles]),
        [[200, 100], [198, 100]], "kills, battles");
    t.eq([bonuses(quick), bonuses(slow)], [{Quickness = day()}, {}], "quick, slow");
});

test("a massacre: resolve, mad, team player", function (t) {
    while (t.roster().len() < 10) ::Tales.hireTough();
    ::Tales.toughen();
    local levelUps = {};
    foreach (bro in t.roster()) levelUps[bro.getID()] <- bro.m.LevelUps;

    yield t.battle({entities = ::Tales.thugs(1), player = ::Tales.scripted([massacre(2, true)], butcher)});

    t.eq(t.roster().len(), 2, "survivors");
    local b = butcher(), last = t.roster().filter(@(_, x) x.getID() != Butcher.id)[0];
    t.eq(bonuses(b), {Cultist = 1, Resolve = day(), Mad = day(), TeamPlayer = day()}, "butcher");
    t.eq(bonuses(last), {Resolve = day(), Mad = day()}, "the other one");
    t.eq(last.m.LevelUps, levelUps[last.getID()] + 1, "gifted");
    t.eq(newOnes(last), ["Resolve", "Mad"], "new");
});

test("the struck down count as fallen", function (t) {
    while (t.roster().len() < 10) ::Tales.hireTough();
    ::Tales.toughen();
    ::World.Assets.m.IsSurvivalGuaranteed = true;
    yield t.battle({entities = ::Tales.thugs(1),
        player = ::Tales.scripted([strikeDown(5)], butcher)});
    t.eq(t.roster().len(), 10, "all back");
    local resolved = t.roster().filter(@(_, b) ::StupidGame.has(b, "Resolve")).map(@(b) b.getID());
    resolved.sort();
    Stood.ids.sort();
    t.eq(resolved, Stood.ids, "those who stood got resolve, the struck down didn't");
});

test("mad: only for those who stood, not the struck down", function (t) {
    while (t.roster().len() < 10) ::Tales.hireTough();
    ::Tales.toughen();
    ::World.Assets.m.IsSurvivalGuaranteed = true;
    yield t.battle({entities = ::Tales.thugs(1), player = ::Tales.scripted([strikeDown(2)], butcher)});
    ::World.Assets.m.IsSurvivalGuaranteed = false;
    t.eq(t.roster().len(), 10, "all back");
    local mad = t.roster().filter(@(_, b) ::StupidGame.has(b, "Mad")).map(@(b) b.getID());
    mad.sort();
    Stood.ids.sort();
    t.eq(mad, Stood.ids, "mad");
});

test("half dead is not enough with fewer than 10 in battle", function (t) {
    while (t.roster().len() > 9) ::World.getPlayerRoster().remove(t.roster().top());
    while (t.roster().len() < 9) ::Tales.hireTough();
    ::Tales.toughen();
    yield t.battle({entities = ::Tales.thugs(1), player = ::Tales.scripted([massacre(3, false)], butcher)});
    t.eq(t.roster().map(@(b) bonuses(b)), [{}, {}, {}], "bonuses");
});

test("an immortal needs one of them dead for resolve, a player character doesn't", function (t) {
    while (t.roster().len() < 10) ::Tales.hireTough();
    ::Tales.toughen();
    foreach (bro in t.roster()) {
        local trait = ::new("scripts/skills/traits/iron_jaw_trait");
        trait.m.ID = "trait.immortal_warrior";
        bro.getSkills().add(trait);
        bro.getFlags().set("IsPlayerCharacter", true);
    }
    // Only the butcher stays immortal, so no immortal dies
    local mortalize = function () {
        local butcher = ::Tactical.TurnSequenceBar.getActiveEntity();
        if (butcher == null || !butcher.isPlayerControlled()) return false;
        local others = ::Tactical.Entities.getInstancesOfFaction(::Const.Faction.Player)
            .filter(@(_, b) b.getID() != butcher.getID());
        foreach (bro in others) bro.getSkills().removeByID("trait.immortal_warrior");
        return massacre(2, false)();
    }
    yield t.battle({entities = ::Tales.thugs(1), player = ::Tales.scripted([mortalize], butcher)});

    local b = butcher(), last = t.roster().filter(@(_, x) x.getID() != Butcher.id)[0];
    t.eq([bonuses(b), bonuses(last)], [{Mad = day()}, {Resolve = day(), Mad = day()}], "immortal, mortal");
});

test("finger and ear: no other scars, kept after they're gone", function (t) {
    local finger = ::Tales.hire(), ear = ::Tales.hire(), both = ::Tales.hire(), nosy = ::Tales.hire();
    finger.getSkills().add(::new("scripts/skills/injury_permanent/missing_finger_injury"));
    ear.getSkills().add(::new("scripts/skills/injury_permanent/missing_ear_injury"));
    both.getSkills().add(::new("scripts/skills/injury_permanent/missing_finger_injury"));
    both.getSkills().add(::new("scripts/skills/injury_permanent/missing_ear_injury"));
    nosy.getSkills().add(::new("scripts/skills/injury_permanent/missing_finger_injury"));
    nosy.getSkills().add(::new("scripts/skills/injury_permanent/missing_nose_injury"));
    local ids = [finger, ear, both, nosy].map(@(b) b.getID());

    yield t.battle({entities = ::Tales.thugs(1)});
    local got = ids.map(@(id) bonuses(::Tales.byId(id)));
    t.eq(got, [{Finger = day()}, {Ear = day()}, {Finger = day(), Ear = day()}, {}], "bonuses");

    local bro = ::Tales.byId(ids[2]);
    bro.getSkills().removeByID("injury.missing_finger");
    bro.getSkills().removeByID(ID);
    t.save("tempered");
    yield t.load("tempered");
    bro = ::Tales.byId(ids[2]);
    t.eq([bonuses(bro).len(), bro.getSkills().hasSkill(ID), newOnes(bro)], [2, true, []], "kept, trait back");
});

test("trait gives what flags say", function (t) {
    local bro = ::Tales.hire();
    local vals = @(p) [p.MeleeDefense, p.RangedDefense, p.Bravery, p.Hitpoints, p.FatigueRecoveryRate];
    local was = vals(bro.getCurrentProperties());
    bro.getFlags().set("sg.Cultist", 5);
    bro.getFlags().set("sg.Finger", 1);
    bro.getFlags().set("sg.Mad", 1);
    ::StupidGame.refresh(bro);
    local now = vals(bro.getCurrentProperties());
    t.eq([now[0] - was[0], now[1] - was[1], now[2] - was[2], now[3] - was[3], now[4] - was[4]],
        [5 + 5 + 5, 5 + 5, 10 + 5, 20 + 5, 2], "deltas");
    local rows = bro.getSkills().getSkillByID(ID).getTooltip().slice(2);
    t.eq(rows.map(@(e) [e.icon, plain(e.text)]), [
        ["ui/icons/ambition_tooltip.png", "Killed 9+ in a single battle"],
        ["ui/icons/bravery.png", "+10 Resolve"],
        ["ui/icons/morale.png", "No morale check upon allies dying"],
        ["ui/icons/morale.png", "No morale check upon losing hitpoints"],
        ["ui/icons/fatigue.png", "+2 Fatigue Recovery per turn"],
        ["ui/icons/health.png", "+20 Hitpoints"],
        ["ui/icons/melee_defense.png", "+5 Melee Defense"],
        ["ui/icons/ranged_defense.png", "+5 Ranged Defense"],
        ["ui/icons/morale.png", "Not affected by fresh injuries"],
        ["ui/icons/ambition_tooltip.png", "The last one standing on day 1"],
        ["ui/icons/special.png", "+5 to all attributes"],
        ["ui/icons/morale.png", "Immune to mental attacks"],
        ["ui/icons/ambition_tooltip.png", "Lost a finger on day 1"],
        ["ui/icons/melee_defense.png", "+5 Melee Defense"]
    ], "tooltip rows");
});
