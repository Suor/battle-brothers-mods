// mode: campaign seed=bbtest-battle fresh=1
// mods: mod_reforged mod_autopilot_new@dev mod_ap_probe stdlib@dev
// include: lib/helpers.nut

// Autopilot with Reforged. Reforged AI battles aren't deterministic (runner README).

// Bros by their starting weapons
local function bro(_weapon) {
    foreach (b in ::World.getPlayerRoster().getAll()) {
        local w = b.getItems().getItemAtSlot(::Const.ItemSlot.Mainhand);
        if (w != null && w.getID() == _weapon) return b;
    }
}
local Spear = "weapon.militia_spear", Axe = "weapon.woodcutters_axe";

test("AI battle under Reforged: autopilot plays it through", function (t) {
    ::Tales.toughen(null, true);
    ::APT.probeReset();
    local errors = [], restore = ::Tales.catchErrors(errors);
    local p = ::APT.pilot();
    yield t.battle({spawn = "BanditRaiders", resources = 60, player = p.fn, maxFrames = 30000});
    restore();
    t.eq(::Tales.withoutRfAI(errors), [], "no errors");
    t.eq(p.st.stuck, [], "no stuck turn");
    t.eq(t.result.survivors.enemies, 0, "company wins");
    t.eq(::Tales.uniq(::APT.autoUses().map(@(u) u.who), true).len() > 0, true, "the bros act");
    t.probe("skills used", ::Tales.uniq(::APT.autoUses().map(@(u) u.what), true));
});

// BUGS.md KB3. The bro's first turn, ended by hand with all AP left: Recover (auto, at the
// end of turn) should reset Unstoppable as Recover used by hand does.
local function unstoppable(_seen, _byHand, _ap = null) {
    return function (_e) {
        local skills = _e.getSkills();
        if (!skills.hasSkill("perk.rf_unstoppable")) skills.add(::new("scripts/skills/perks/perk_rf_unstoppable"));
        if (!skills.hasSkill("perk.recover")) skills.add(::new("scripts/skills/perks/perk_recover"));
        local perk = skills.getSkillByID("perk.rf_unstoppable");
        perk.m.Stacks = 3;
        _e.setFatigue(40);
        _seen.who <- _e.getName();
        _seen.active <- [];
        // Whether the bro is the turn bar's active entity when Recover runs
        local recover = skills.getSkillByID("actives.recover");
        local use = recover.use;
        recover.use <- function (_tile, _forFree = false) {
            local active = ::Tactical.TurnSequenceBar.isActiveEntity(_e);
            local ret = use(_tile, _forFree);
            if (ret) _seen.active.push(active);
            return ret;
        };
        if (_byHand) recover.use(_e.getTile());
        if (_ap != null) {
            _e.getBaseProperties().ActionPoints = 20;
            skills.update();
            _e.setActionPoints(_ap);
        }
        _seen.perk <- perk;
    };
}

test("KB3 fixed: auto Recover at the end of turn resets Reforged Unstoppable", function (t) {
    ::Tales.toughen(null, true);
    local seen = t.state.seen <- {};
    local errors = [], restore = ::Tales.catchErrors(errors);
    local p = ::APT.pilot({press = false, each = @(_st) ::Tales.killAll(),
        before = [unstoppable(seen, false), @(_e) ::Tactical.TurnSequenceBar.onNextTurnButtonPressed(),
                  @(_e, t) t.state.seen.stacks <- t.state.seen.perk.m.Stacks]});
    yield t.battle({entities = ::Tales.thugs(3), player = p.fn, maxFrames = 6000});
    restore();
    t.probe("who", seen.who);
    t.eq(seen.active, [true], "Recover used once, by the active bro");
    t.eq(seen.stacks, 0, "Unstoppable stacks after an auto Recover");
});

test("KB3: \"Auto recover\" off keeps Unstoppable stacks at the end of turn", function (t) {
    ::Tales.toughen(null, true);
    ::APT.setting("recover", false);
    local seen = t.state.seen <- {};
    // Unstoppable also expires on a turn ended with over half the AP left; 10 of 20 pay Recover
    local p = ::APT.pilot({press = false, each = @(_st) ::Tales.killAll(),
        before = [unstoppable(seen, false, 10),
                  @(_e) ::Tactical.TurnSequenceBar.onNextTurnButtonPressed(),
                  @(_e, t) t.state.seen.stacks <- t.state.seen.perk.m.Stacks]});
    yield t.battle({entities = ::Tales.thugs(3), player = p.fn, maxFrames = 6000});
    ::APT.resetSettings();
    t.eq([seen.active, seen.stacks], [[], 3], "no Recover, Unstoppable stacks");
});

test("KB3 control: Recover used by hand resets Unstoppable", function (t) {
    ::Tales.toughen(null, true);
    local seen = t.state.seen <- {};
    local errors = [], restore = ::Tales.catchErrors(errors);
    local p = ::APT.pilot({press = false, each = @(_st) ::Tales.killAll(),
        before = [unstoppable(seen, true), @(_e) ::Tactical.TurnSequenceBar.onNextTurnButtonPressed(),
                  @(_e, t) t.state.seen.stacks <- t.state.seen.perk.m.Stacks]});
    yield t.battle({entities = ::Tales.thugs(3), player = p.fn, maxFrames = 6000});
    restore();
    t.eq(seen.active, [true], "Recover used once, by the active bro");
    t.eq(seen.stacks, 0, "Unstoppable stacks after Recover by hand");
});

// Reforged's Recover can't follow a used skill. The bro, bleeding with a bandage and AP for both,
// bandages himself by hand or leaves it to the end of turn, then ends his turn.
local function bandageThenEnd(_seen, _byHand) {
    return [function (_e) {
        local skills = _e.getSkills();
        if (!skills.hasSkill("perk.recover")) skills.add(::new("scripts/skills/perks/perk_recover"));
        ::Tales.equip(_e, "scripts/items/accessory/bandage_item");
        skills.add(::new("scripts/skills/effects/bleeding_effect"));
        _e.getBaseProperties().ActionPoints = 20;
        skills.update();
        _e.setActionPoints(20);
        _e.setFatigue(40);
        _seen.used <- [];
        foreach (id in ["actives.bandage_ally", "actives.recover"]) {
            local skill = skills.getSkillByID(id), use = skill.use, id = id;
            skill.use <- function (_tile, _forFree = false) {
                local ret = use(_tile, _forFree);
                if (ret) _seen.used.push(id);
                return ret;
            };
        }
        if (_byHand) skills.getSkillByID("actives.bandage_ally").use(_e.getTile());
    }, @(_e) ::Tactical.TurnSequenceBar.onNextTurnButtonPressed(), @(_e) null];  // the last waits for the next turn
}

test("KB3 control: no auto Recover after a skill used by hand", function (t) {
    ::Tales.toughen(null, true);
    local seen = {};
    local p = ::APT.pilot({press = false, each = @(_st) ::Tales.killAll(), before = bandageThenEnd(seen, true)});
    yield t.battle({entities = ::Tales.thugs(3), player = p.fn, maxFrames = 6000});
    t.eq(seen.used, ["actives.bandage_ally"], "skills used");
});

test("KB3 fixed: no auto Recover after an auto bandage", function (t) {
    ::Tales.toughen(null, true);
    local seen = {};
    local p = ::APT.pilot({press = false, each = @(_st) ::Tales.killAll(), before = bandageThenEnd(seen, false)});
    yield t.battle({entities = ::Tales.thugs(3), player = p.fn, maxFrames = 6000});
    t.eq(seen.used, ["actives.bandage_ally"], "skills used");
});

// A refused Recover still reaches MSU's onAnySkillExecuted, which Unstoppable takes for a used one
local function bandageStackedThenEnd(_seen) {
    local before = bandageThenEnd(_seen, true), bandage = before[0];
    before[0] = function (_e) {
        _e.getSkills().add(::new("scripts/skills/perks/perk_rf_unstoppable"));
        _seen.perk <- _e.getSkills().getSkillByID("perk.rf_unstoppable");
        _seen.perk.m.Stacks = 3;
        bandage(_e);
        _e.setActionPoints(2);
    };
    before.insert(2, @(_e) _seen.stacks <- _seen.perk.m.Stacks);
    return before;
}

test("auto Recover refused after a skill keeps Unstoppable stacks", function (t) {
    ::Tales.toughen(null, true);
    local seen = {}, before = bandageStackedThenEnd(seen);
    local p = ::APT.pilot({press = false, each = @(_st) ::Tales.killAll(), before = before});
    yield t.battle({entities = ::Tales.thugs(3), player = p.fn, maxFrames = 6000});
    t.eq(seen.used, ["actives.bandage_ally"], "skills used");
    t.eq(seen.stacks, 3, "Unstoppable stacks");
});

// Whether the net is thrown in a Reforged AI battle varies run to run, so the fix is checked on the
// agent (no ThrowNet behavior when "Throw Nets" is off), the throws over the battle are a probe.
local function netBattle(_t, _nets, _seen) {
    ::Tales.toughen(null, true);
    ::APT.probeReset();
    ::APT.setting("nets", _nets);
    local wendel = bro(Spear);
    _seen.name <- wendel.getName();
    ::Tales.equip(wendel, "scripts/items/tools/throwing_net");
    local errors = [], restore = ::Tales.catchErrors(errors);
    local p = ::APT.pilot({each = function (_st) {
        if (!("behavior" in _seen) && "_autopilot" in wendel.m)
            _seen.behavior <- wendel.getAIAgent().getBehavior(::Const.AI.Behavior.ID.ThrowNet) != null;
    }});
    local b = _t.battle({entities = ::Tales.thugs(3), player = p.fn, maxFrames = 30000});
    local done = b.done;
    b.done = function () { done.call(this); restore(); ::APT.resetSettings(); };
    return b;
}

test("KB12 fixed: 'Throw Nets' off: Reforged's net (AIBehaviorID) isn't thrown", function (t) {
    local seen = {};
    yield netBattle(t, false, seen);
    t.eq(seen.behavior, false, "no ThrowNet behavior");
    t.eq(::APT.autoUses(seen.name).filter(@(_, u) u.what == "actives.throw_net").len(), 0, "no net thrown");
    t.eq(t.result.survivors.enemies, 0, "company wins");
});

test("KB12 control: 'Throw Nets' on: the net can be thrown", function (t) {
    local seen = {};
    yield netBattle(t, true, seen);
    t.eq(seen.behavior, true, "a ThrowNet behavior");
    t.probe("nets thrown", ::APT.autoUses(seen.name).filter(@(_, u) u.what == "actives.throw_net").len());
    t.eq(t.result.survivors.enemies, 0, "company wins");
});

test("KB20 fixed: swordstaff bro (attacks of two ranges) attacks, not skips", function (t) {
    ::Tales.toughen(null, true);
    ::APT.probeReset();
    local bertel = bro(Axe), name = bertel.getName();
    ::Tales.equip(bertel, "scripts/items/weapons/rf_swordstaff");
    local errors = [], restore = ::Tales.catchErrors(errors);
    local p = ::APT.pilot();
    yield t.battle({entities = ::Tales.thugs(4), player = p.fn, maxFrames = 30000});
    restore();
    local uses = ::APT.autoUses(name).map(@(u) u.what);
    t.probe("swordstaff skills", ::Tales.uniq(uses, true));
    t.ok(uses.len() > 0, "the swordstaff bro attacks");
    t.eq(p.st.stuck, [], "no stuck turn");
    t.eq(t.result.survivors.enemies, 0, "company wins");
});

// Reforged slings a flask straight from the bag. The sling bro alone, rooted in round 1, one thug put 3 tiles off.
test("throw bombs: a sling bro slings an acid flask from the bag", function (t) {
    ::Tales.toughen(null, true);
    ::APT.probeReset();
    ::APT.setting("bombs", true);
    local wendel = bro(Spear), name = wendel.getName(), place = 18;
    foreach (b in t.roster()) if (b != wendel) b.setPlaceInFormation(place++);
    wendel.getItems().unequip(wendel.getItems().getItemAtSlot(::Const.ItemSlot.Offhand));
    ::Tales.equip(wendel, "scripts/items/weapons/staff_sling");
    wendel.getSkills().add(::new("scripts/skills/traits/oath_of_fortification_trait"));
    wendel.getSkills().add(::new("scripts/skills/special/oath_of_fortification_warning"));
    ::APT.clearBag(wendel);
    ::APT.bag(wendel, "scripts/items/tools/acid_flask_item");
    local errors = [], restore = ::Tales.catchErrors(errors);
    local p = ::APT.pilot({before = [function (_e) {
        local thug = ::Tales.hostiles()[0], home = _e.getTile();
        // Stays there in armor worth the acid: the AI picks a stone or the flask at random
        thug.getSkills().add(::new("scripts/skills/effects/rooted_effect"));
        ::Tales.equip(thug, "scripts/items/armor/coat_of_plates");
        foreach (a in ::std.Tile.iterAdjacent(home))
            foreach (b in ::std.Tile.iterAdjacent(a))
                foreach (tile in ::std.Tile.iterAdjacent(b))
                    if (tile.IsEmpty && tile.getDistanceTo(home) == 3) {
                        ::Tactical.getNavigator().teleport(thug, tile, null, null, false);
                        return;
                    }
    }, @(_e) ::Tales.hostiles()[0].getTile().getDistanceTo(_e.getTile()) == 3],
        each = function (_st, t) { if (::Time.getRound() > 8) ::Tales.killAll(); }});
    yield t.battle({entities = ::Tales.thugs(1), player = p.fn, maxFrames = 30000});
    restore();
    ::APT.resetSettings();
    t.eq(::Tales.withoutRfAI(errors), [], "no errors");
    t.probe("skills used", ::APT.autoUses(name).map(@(u) u.what));
    t.eq(::APT.autoUses(name).filter(@(_, u) u.what == "actives.sling_acid_flask").len(), 1, "slung");
    t.eq(p.st.stuck, [], "no stuck turn");
});

test("KB35 fixed: tooltips of Autopilot's turn bar buttons under Reforged", function (t) {
    local events = ::TooltipScreen.getTooltipEvents(), out = {};
    foreach (id, _ in ::Autopilot.Tooltips)
        out[id] <- events.general_queryUIElementTooltipData(null, id, null).map(@(x) x.type);
    local want = {};
    foreach (id, _ in ::Autopilot.Tooltips) want[id] <- ["title", "description"];
    t.eq(out, want, "title and description for each button");
});

// A ranged bro keeps the ranged agent with a melee weapon drawn from the bag; once no foe is adjacent he goes back to
// the bow and shoots.
test("archer draws a sword: back to the bow once no foe is adjacent", function (t) {
    ::Tales.tolerateRfAI();
    yield ::APT.archerDrawsSword(t);
    local picks = ::APT.autoBehaviors("Torkel"), uses = ::APT.autoUses("Torkel").map(@(u) u.what);
    t.probe("turns", t.state.turns);
    t.probe("picks", picks.map(@(b) [b.round, b.what, b.scores]));
    t.probe("uses", uses);
    t.eq(t.state.turns.map(@(x) x[2]), t.state.turns.map(@(_) "military_ranged_agent"), "the ranged agent all along");
    local switched = picks.filter(@(_, b) b.what == "ai_switchto_ranged").len() > 0;
    local shot = uses.filter(@(_, u) u == "actives.quick_shot" || u == "actives.aimed_shot").len() > 0;
    t.eq([uses.filter(@(_, u) u == "actives.slash").len() > 0, switched, shot], [true, true, true],
         "slashed, the bow back, shot");
    t.eq(t.state.p.st.stuck, [], "no stuck turn");
});

test("a thrower out of javelins draws a full bundle with foes a step away", function (t) {
    ::Tales.tolerateRfAI();
    ::Tales.toughen(null, true);
    ::APT.probeReset();
    local place = 18;
    foreach (bro in t.roster()) if (bro.getName() != "Torkel") bro.setPlaceInFormation(place++);
    local torkel = ::Tales.byName("Torkel");
    ::Tales.equip(torkel, "scripts/items/weapons/javelin").setAmmo(0);
    ::APT.clearBag(torkel);
    ::APT.bag(torkel, "scripts/items/weapons/javelin");
    local p = ::APT.pilot({
        before = function (_e, t) {
            local home = ::Tales.byName("Torkel").getTile(), tiles = [];
            ::Tactical.queryTilesInRange(home, 3, 3, false, [], @(_t, _tag) _tag.push(_t), tiles);
            local free = tiles.filter(@(_, tile) tile.IsEmpty && tile.Level == home.Level);
            ::Tactical.getNavigator().teleport(::Tales.hostiles()[0], free[0], null, null, false);
        }
        each = function (_st, t) {
            if (::Time.getRound() > 1) ::Tales.killAll();
        }});
    yield t.battle({entities = ::Tales.thugs(1), player = p.fn, maxFrames = 30000});
    local picks = ::APT.autoBehaviors("Torkel");
    t.probe("picks", picks.map(@(b) [b.round, b.what, b.scores]));
    t.eq(picks[0].what, "ai_switchto_ranged", "his first AI action");
    t.eq(p.st.stuck, [], "no stuck turn");
});

// Reforged 0.10.0 cycles its hit chances by V
test("V cancels AI, with nothing to cancel it is Reforged's", function (t) {
    ::Tales.toughen(null, true);
    local seen = t.state.seen <- {};
    local p = ::APT.pilot({
        before = function (_e, t) {
            ::Tactical.State.onKeyInput(::APT.key(::APT.Keys.V));
            t.state.seen.hitchance <- ::getModSetting("mod_reforged", "HitchanceDisplay_Mode").getValue();
        }
        each = function (_st, t) {
            // Reforged leaves the key alone while the popup's entry is in the stack
            if (::Tactical.State.m.MenuStack.hasBacksteps()) return;
            local bar = ::Tactical.TurnSequenceBar;
            if (!("onAI" in t.state.seen)) {
                t.state.seen.onAI <- bar.m.IsOnAI;
                ::Tactical.State.onKeyInput(::APT.key(::APT.Keys.V));
                t.state.seen.cancelled <- bar.m.CancelPending || !bar.m.IsOnAI;
            }
            ::Tales.killAll();
        }});
    yield t.battle({entities = ::Tales.thugs(3), player = p.fn, maxFrames = 30000});
    t.eq(seen, {hitchance = "Overlay + Tooltip", onAI = true, cancelled = true});
});
