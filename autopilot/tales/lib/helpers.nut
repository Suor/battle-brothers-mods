// Shared helpers for the Autopilot New scenarios, loaded by `// include: lib/helpers.nut`.

::APT <- {};

// The early-access company named as seed bbtest-battle's worldgen names it, found by their weapons: the code env
// starts it without worldgen, with the same gear and other names. Before the fresh save, so every test sees them.
::APT.SeedNames <- {["weapon.woodcutters_axe"] = "Bertel", ["weapon.light_crossbow"] = "Torkel",
                    ["weapon.militia_spear"] = "Wendel"};
::APT.nameCompany <- function () {
    local bros = ::World.getPlayerRoster().getAll(), named = {};
    foreach (bro in bros) {
        local main = bro.getItems().getItemAtSlot(::Const.ItemSlot.Mainhand);
        if (main == null || !(main.getID() in ::APT.SeedNames)) return;
        named[main.getID()] <- bro;
    }
    if (bros.len() != 3 || named.len() != 3) return;
    foreach (id, bro in named) {
        bro.setName(::APT.SeedNames[id]);
        bro.setTitle("");
    }
}
::Tales.setupCampaign(@() ::APT.nameCompany());

::APT.bag <- function (_bro, _script) {
    local item = typeof _script == "string" ? ::new(_script) : _script;
    _bro.getItems().addToBag(item);
    return item;
}

::APT.clearBag <- function (_bro) {
    local items = _bro.getItems();
    foreach (item in items.getAllItemsAtSlot(::Const.ItemSlot.Bag)) items.removeFromBag(item);
}

// Runs _do, a quick switch to _weapon from _e's bag, and tells what it did.
::APT.quickSwap <- function (_e, _weapon, _do) {
    local items = _e.getItems(), main = items.getItemAtSlot(::Const.ItemSlot.Mainhand), ap = _e.getActionPoints();
    local cost = items.getActionCost([_weapon, main]);
    local error = ::Tales.tryCall(_do);
    return {error = error, inHand = items.getItemAtSlot(::Const.ItemSlot.Mainhand) == _weapon,
            oldInBag = main != null && main.isInBag(), spent = ap - _e.getActionPoints(), cost = cost};
}

// Torkel with a short bow and an empty quiver; _bag goes into his cleared bag.
::APT.emptyQuiverArcher <- function (_bag) {
    local torkel = ::Tales.byName("Torkel");
    ::Tales.equip(torkel, "scripts/items/weapons/short_bow");
    local quiver = ::Tales.equip(torkel, "scripts/items/ammo/quiver_of_arrows");
    quiver.setAmmo(0);
    ::APT.clearBag(torkel);
    foreach (script in _bag) ::APT.bag(torkel, script);
    return torkel;
}

::APT.company <- function () {
    return ::Tactical.Entities.getInstancesOfFaction(::Const.Faction.Player)
        .filter(@(_, u) u != null && u.isAlive());
}

::APT.probeReset <- function () {
    ::APProbe.uses = [];
    ::APProbe.behaviors = [];
    ::APProbe.on = true;
}
// Probe records of autopilot bros only, optionally of one bro: skills used and behaviors picked.
::APT.autoUses <- function (_who = null) {
    return ::APProbe.uses.filter(@(_, u) u.ok && u.auto && (_who == null || u.who == _who));
}
::APT.autoBehaviors <- function (_who = null) {
    return ::APProbe.behaviors.filter(@(_, b) b.auto && (_who == null || b.who == _who));
}

// The popup is shown and its fade is over: answering it mid-fade leaves vanilla's tactical menu stack
// with an entry nothing pops (the real page's fades; the stub shows popups at once).
::APT.dialogReady <- function () {
    local d = ::DialogScreen;
    return d.isVisible() && !d.isAnimating();
}
// Confirms the open "AI Control"/"Wait"/"Shield Wall" popup, as its Ok button does.
::APT.confirmDialog <- function () {
    if (!::APT.dialogReady()) return false;
    ::DialogScreen.onOkPressed();
    return true;
}
::APT.cancelDialog <- function () {
    if (!::APT.dialogReady()) return false;
    ::DialogScreen.onCancelPressed();
    return true;
}
::APT.dialogShown <- function () {
    local d = ::DialogScreen;
    return d.isVisible() || d.isAnimating();
}

// The turn bar is ready for a player's input on the active entity.
::APT.playerTurnReady <- function () {
    if (!::Tales.inBattle()) return false;
    local ts = ::Tactical.State;
    if (ts.isBattleEnded() || ::LoadingScreen.isVisible()) return false;
    local bar = ::Tactical.TurnSequenceBar, e = bar.getActiveEntity();
    return e != null && e.isPlayerControlled() && e.isTurnStarted() && !bar.m.IsLocked
        && !ts.isInputLocked() && !::Time.hasEventScheduled(::TimeUnit.Virtual);
}

// The `player` of t.battle() that hands the company to Autopilot: presses the AI button
// (onAIButtonPressed, what the button and Q call) on the first player turn and confirms the
// popup. Bros left under human control (ignored, skipped, cancelled) end their turns at once.
// Options:
//   before = function (_e, t) {} - steps run on the first player turns before pressing, one per
//            frame; a function or an array; a step may return false to be retried, "pass" to
//            end this turn and be retried on the next player turn
//   press = false: never press AI
//   each = function (_st, t) {} - called every battle frame once AI is confirmed
//   stuckFrames = 2400: a turn of one entity longer than this (40 s of game time) is recorded
//            in st.stuck and ended with initNextTurn(), so a freeze is reported, not timed out
// Returns {fn, st}: st.pressed, st.confirmed, st.stuck = [{who, round, frames}], st.turns (turn
// starts per name), st.maxTurnFrames, st.dialogs (times the enemy retreat dialog showed).
::APT.pilot <- function (_opts = null) {
    local opts = {before = null, press = true, each = null, stuckFrames = 2400};
    if (_opts != null) foreach (k, v in _opts) opts[k] <- v;
    local steps = opts.before == null ? [] : typeof opts.before == "array" ? opts.before : [opts.before];
    local st = {step = 0, pressed = false, confirmed = false, stuck = [], turnOf = null,
                turnFrames = 0, turns = {}, maxTurnFrames = 0, frame = 0, retreatDialogs = 0};
    local fn = function () {
        if (!::Tales.inBattle()) return;
        local ts = ::Tactical.State;
        if (ts.isBattleEnded() || ::LoadingScreen.isVisible()) return;
        st.frame++;
        local bar = ::Tactical.TurnSequenceBar, e = bar.getActiveEntity();
        if (ts.m.TacticalDialogScreen.isVisible()) st.retreatDialogs++;

        // Freeze watch
        local id = e == null ? null : e.getID();
        if (id != st.turnOf) {
            st.turnOf = id;
            st.turnFrames = 0;
            if (e != null) {
                local n = e.getName();
                st.turns[n] <- (n in st.turns ? st.turns[n] : 0) + 1;
            }
        } else if (!ts.isPaused() && !::APT.dialogShown()) {
            st.turnFrames++;
            if (st.turnFrames > st.maxTurnFrames) st.maxTurnFrames = st.turnFrames;
            if (st.turnFrames == opts.stuckFrames && e != null) {
                st.stuck.push({who = e.getName(), round = ::Time.getRound(), frames = st.turnFrames});
                bar.initNextTurn();
                return;
            }
        }

        if (st.step < steps.len()) {
            if (!::APT.playerTurnReady() && !::APT.dialogShown()) return;
            local r = ::Tales.callWith(steps[st.step], [e, ::Tales.ctx()]);
            if (r == "pass") bar.onNextTurnButtonPressed();
            else if (r != false) st.step++;
            return;
        }
        if (opts.press && !st.pressed) {
            if (!::APT.playerTurnReady()) return;
            bar.onAIButtonPressed();
            st.pressed = true;
            return;
        }
        if (opts.press && !st.confirmed) {
            if (::APT.confirmDialog()) st.confirmed = true;
            return;
        }
        if (opts.each != null && ::Tales.callWith(opts.each, [st, ::Tales.ctx()]) == false) return;
        if (::APT.dialogShown()) return;
        if (::APT.playerTurnReady() && ::APT.humanTurn(e) && !ts.isAutoRetreat())
            bar.onNextTurnButtonPressed();
    };
    return {fn = fn, st = st};
}

// The active entity's turn is the player's to play: autopilot's isHumanControlled() when the mod
// is loaded, vanilla's isPlayerControlled() otherwise.
::APT.humanTurn <- function (_e) {
    if (_e == null || !_e.isPlayerControlled()) return false;
    if (!("Autopilot" in ::getroottable())) return true;
    return ::Tactical.TurnSequenceBar.isHumanControlled(_e);
}

// Nets the bro as throw_net.onUse does (effect + its own break free skill).
::APT.net <- function (_bro) {
    _bro.getSkills().add(::new("scripts/skills/effects/net_effect"));
    local breakFree = ::new("scripts/skills/actives/break_free_skill");
    breakFree.setDecal("net_destroyed");
    breakFree.setChanceBonus(0);
    _bro.getSkills().add(breakFree);
}

// Sets an Autopilot setting; one this version doesn't have (the released zip) is skipped.
::APT.setting <- function (_id, _value) {
    if (!::Autopilot.msu.ModSettings.hasSetting(_id)) return;
    local setting = ::getModSetting("mod_autopilot_new", _id);
    if (!setting.isLocked()) setting.set(_value);  // Throw Backup Weapons is locked without Legends
}
::APT.Defaults <- {player = true, dogsMode = "atwill", nets = true, freewake = true,
                   bombs = false, poisons = false, bandages = true, reload = true, recover = true,
                   verbose = false, throwBackup = true, enemyFixes = true};
// Every Autopilot setting back to its default (settings are root state a fresh=1 reload keeps).
::APT.resetSettings <- function () {
    foreach (k, v in ::APT.Defaults) ::APT.setting(k, v);
}

// A key event as the engine passes to onKeyInput: state 0 = released, modifier 1 = shift.
::APT.key <- function (_code, _state = 0, _modifier = 0) {
    return {getKey = @() _code, getState = @() _state, getModifier = @() _modifier};
}
::APT.Keys <- {Q = 27, H = 18, N = 24, V = 32, X = 34, Num1 = 1};

// Charms the bro for the first hostile's faction, as a hexe does (no master, so it lasts its turns).
::APT.charm <- function (_bro) {
    local c = ::new("scripts/skills/effects/charmed_effect");
    c.setMasterFaction(::Tales.hostiles()[0].getFaction());
    _bro.getSkills().add(c);
    return c;
}

// Runs the battle of the given spawn with the company on autopilot: it must end without a turn
// that never ends, with the bros acting. Who wins doesn't matter.
::APT.stress <- function (_t, _spawn, _faction = "Bandits") {
    ::APT.probeReset();
    local p = ::APT.pilot();
    local b = _t.battle({spawn = _spawn, resources = 120, player = p.fn, maxFrames = 40000, faction = _faction});
    local done = b.done;
    b.done = function () {
        done.call(this);
        _t.probe("result", _t.result);
        _t.probe("skills used", ::Tales.uniq(::APT.autoUses().map(@(u) u.what), true));
        _t.eq(p.st.stuck, [], "no stuck turn");
        _t.ok(p.st.confirmed, "AI on");
        _t.ok(::APT.autoUses().len() > 0, "the bros act");
    };
    return b;
}

// Six bros: the three of the start and three recruits with a bow, a pike and a shield.
::APT.stressCompany <- function () {
    local archer = ::Tales.hireTough("hunter_background", 9, "Hans", true);
    ::Tales.equip(archer, "scripts/items/weapons/hunting_bow");
    ::Tales.equip(archer, "scripts/items/ammo/quiver_of_arrows");
    ::Tales.equip(::Tales.hireTough("farmhand_background", 3, "Jorg", true), "scripts/items/weapons/pike");
    local shield = ::Tales.hireTough("farmhand_background", 5, "Lutz", true);
    ::Tales.equip(shield, "scripts/items/weapons/arming_sword");
    ::Tales.equip(shield, "scripts/items/shields/kite_shield");
    ::Tales.equip(::Tales.byName("Wendel"), "scripts/items/tools/throwing_net");
    ::APT.bag(::Tales.byName("Wendel"), "scripts/items/shields/wooden_shield");
    ::Tales.toughen(null, true);
}

// The bro's walk (engage_melee) never scores on AI, while moves planned on it still do
::APT.noWalk <- function (_bro) {
    local enable = _bro.enableAIControl;
    _bro.enableAIControl <- function () {
        enable();
        local walk = this.getAIAgent().getBehavior(::Const.AI.Behavior.ID.EngageMelee);
        walk.evaluate <- function (_entity) { this.m.Score = 0; return true; };
    };
}

// _name kept back, the rest of the company fit, _foes thugs coming. At the end of each of his turns t.state.ends gets
// [round, foes in no zone of control who can reach him next turn, all who can, tiles to the nearest ally].
::APT.behindLine <- function (_t, _name, _foes = 3, _before = null) {
    ::APT.probeReset();
    local last = {who = null}, keepSafe = ::new("scripts/ai/tactical/behaviors/ai_keep_safe");
    local ends = _t.state.ends <- [];
    local p = ::APT.pilot({before = _before, each = function (_st, t) {
        local e = ::Tactical.TurnSequenceBar.getActiveEntity(), who = e == null ? null : e.getName();
        local found = ::APT.company().filter(@(_, b) b.getName() == _name);  // a guest is no bro
        if (last.who == _name && who != _name && found.len() > 0 && found[0].isPlacedOnMap()) {
            local bro = found[0];
            local free = 0, reach = 0, ally = 99, tile = bro.getTile();
            foreach (h in ::Tales.hostiles()) {
                local d = keepSafe.queryActorTurnsNearTarget(h, tile, bro);
                if (d.Turns <= 1.0) reach++;
                if (d.Turns <= 1.0 && d.InZonesOfControl == 0) free++;
            }
            foreach (a in ::APT.company())
                if (a.getID() != bro.getID()) ally = ::Math.min(ally, a.getTile().getDistanceTo(tile));
            ends.push([::Time.getRound(), free, reach, ally]);
        }
        last.who = who;
    }});
    return _t.battle({entities = ::Tales.thugs(_foes), player = p.fn, maxFrames = 30000});
}

// Torkel alone with a hunting bow and an arming sword in the bag; a 1-HP thug next to him, so he draws the sword and
// kills it, and two more rooted 3 tiles off: no foe adjacent after that, none coming. Kills the rest after round 6, so
// a bro who never goes for them doesn't run the battle out. t.state.turns: [round, main hand, agent] per turn of his.
::APT.archerDrawsSword <- function (_t) {
    ::Tales.toughen(null, true);
    ::APT.probeReset();
    local place = 18;
    foreach (bro in _t.roster()) if (bro.getName() != "Torkel") bro.setPlaceInFormation(place++);
    local bro = ::Tales.byName("Torkel");
    ::Tales.equip(bro, "scripts/items/weapons/hunting_bow");
    ::Tales.equip(bro, "scripts/items/ammo/quiver_of_arrows");
    ::APT.clearBag(bro);
    ::APT.bag(bro, "scripts/items/weapons/arming_sword");
    local turns = _t.state.turns <- [], last = {round = 0};
    local p = _t.state.p <- ::APT.pilot({
        before = function (_e, t) {
            local nav = ::Tactical.getNavigator(), hs = ::Tales.hostiles(), home = bro.getTile();
            hs[0].setHitpoints(1);
            nav.teleport(hs[0], ::Tales.freeNear(bro), null, null, false);
            local far = [];
            for (local x = 0; x < 32; x++)
                for (local y = 0; y < 32; y++) {
                    local tile = ::Tactical.getTileSquare(x, y);
                    if (tile.IsEmpty && tile.getDistanceTo(home) == 3) far.push(tile);
                }
            for (local i = 1; i < hs.len(); i++) {
                nav.teleport(hs[i], far[i * 3], null, null, false);
                hs[i].getSkills().add(::new("scripts/skills/effects/rooted_effect"));
            }
        },
        each = function (_st, t) {
            if (::Time.getRound() > 6) { ::Tales.killAll(); return; }
            local e = ::Tactical.TurnSequenceBar.getActiveEntity();
            if (e == null || e.getID() != bro.getID() || last.round == ::Time.getRound()) return;
            last.round = ::Time.getRound();
            local main = bro.getItems().getItemAtSlot(::Const.ItemSlot.Mainhand);
            turns.push([last.round, main.getID(), bro.getAIAgent().ClassName]);
        }});
    return _t.battle({entities = ::Tales.thugs(3), player = p.fn, maxFrames = 30000});
}

// Recover on AI, in a foe's zone of control, where vanilla never recovers: Wendel with 300 HP more (militia spear: Thrust is
// 4 AP), who doesn't walk, next to one sturdy thug; on his first turn his fatigue is set to
// _fatigue(max, Thrust's fatigue cost); the others pass round 1. Recover comes with its perk, _effects (paths under
// skills/, or skills) are added mid-battle. _foes thugs stand around him; _hitpoints, if given,
// are all he has.

::APT.recoverBattle <- function (_t, _fatigue, _effects = [], _foes = 1, _hitpoints = null) {
    ::APT.probeReset();
    local wendel = ::Tales.byName("Wendel");
    ::APT.noWalk(wendel);
    local p = ::APT.pilot({before = function (_e, t) {
        if (_e.getName() != "Wendel") return "pass";
        wendel.getSkills().add(::new("scripts/skills/perks/perk_recover"));
        foreach (effect in _effects)
            wendel.getSkills().add(typeof effect == "string" ? ::new("scripts/skills/" + effect) : effect);
        if (_hitpoints == null) wendel.getBaseProperties().Hitpoints += 300;
        wendel.getSkills().update();
        wendel.setHitpoints(_hitpoints == null ? wendel.getHitpointsMax() : _hitpoints);
        wendel.setActionPoints(wendel.getActionPointsMax());
        foreach (thug in ::Tales.hostiles()) {
            thug.getBaseProperties().Hitpoints += 300;
            thug.getSkills().update();
            thug.setHitpoints(thug.getHitpointsMax());
            local tiles = [];
            ::Tactical.queryTilesInRange(wendel.getTile(), 1, 1, false, [],
                @(_t, _tag) _tag.push(_t), tiles);
            local free = tiles.filter(@(_, t) t.IsEmpty)[0];
            ::Tactical.getNavigator().teleport(thug, free, null, null, false);
        }
        wendel.setFatigue(_fatigue(wendel.getFatigueMax(), wendel.getSkills().getSkillByID("actives.thrust").getFatigueCost()));
    }, each = function (_st, t) {
        if (::Time.getRound() > 2) ::Tales.killAll();
    }});
    return _t.battle({entities = ::Tales.thugs(_foes), player = p.fn, maxFrames = 30000});
}
