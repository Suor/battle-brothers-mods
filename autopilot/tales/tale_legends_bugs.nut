// mode: campaign seed=bbtest-battle fresh=1
// matrix: legends19, legends20
// mods: mod_autopilot_new@dev mod_ap_probe stdlib@dev
//       legends19: mod_legends==19.4.23
//       legends20: mod_legends==20.0.0
// include: lib/helpers.nut lib/legends_helpers.nut

// BUGS.md KB9 with the real Legends 19.4.23 and 20.0.0: its ai_engage_melee asks known allies isTurnDone(),
// and Autopilot wraps known allies in ActorRef, whose stand-in for a gone ally (ActorFake) lacks it.

test("KB9 Legends: an unarmed bro on AI ends his turns, no error", function (t) {
    ::Tales.toughen(null, true);
    ::APT.probeReset();
    local bro = t.roster()[0];
    local main = bro.getItems().getItemAtSlot(::Const.ItemSlot.Mainhand);
    if (main != null) bro.getItems().unequip(main);
    local errors = [], restore = ::Tales.catchErrors(errors);
    local p = ::APT.pilot();
    yield t.battle({entities = ::Tales.thugs(3), player = p.fn, maxFrames = 30000});
    restore();
    t.probe("unarmed bro's skills used", ::Tales.uniq(::APT.autoUses(bro.getName()).map(@(u) u.what), true));
    t.eq(errors, [], "no errors");
    t.eq(p.st.stuck, [], "no stuck turn");
});

// A known ally gone from memory mid-battle (its weak ref nulled, as the original's refcounting does
// on death; this engine collects only at battle end, runner README) is what ActorRef guards against.
test("KB9 Legends: engage melee with a gone known ally evaluates without an error", function (t) {
    ::Tales.toughen(null, true);
    local bros = t.roster();
    local pikeman = t.state.pikeman <- bros[bros.len() - 1];
    ::Tales.equip(pikeman, "scripts/items/weapons/pike");
    local seen = t.state.seen <- {};
    local p = ::APT.pilot({each = function (_st, t) {
        // Not `{ ... } return;` on one line: 3.0 wants a statement after an if-block on a line of its own.
        if ("error" in t.state.seen) {
            if (!("k" in t.state.seen)) { t.state.seen.k <- 1; ::Tales.killAll(); }
            return;
        }
        if (!("_autopilot" in t.state.pikeman.m)) return;
        local agent = t.state.pikeman.getAIAgent();
        local b = agent.getBehavior(::Const.AI.Behavior.ID.EngageMelee);
        local warnings = [], logWarning = ::logWarning;
        ::logWarning = function (_m) { warnings.push(_m); };
        t.state.seen.error <- ::Tales.tryCall(function () {
            agent.m.KnownAllies = [::ActorRef(null)];
            foreach (u in ::APT.company()) if (u != t.state.pikeman) agent.m.KnownAllies.push(::ActorRef(u));
            local g = b.onEvaluate(t.state.pikeman);
            if (typeof g == "generator") while (g.getstatus() != "dead") resume g;
        });
        ::logWarning = logWarning;
        t.state.seen.warnings <- warnings.filter(@(_, w) w.find("ActorRef") != null);
        t.state.seen.idealRange <- t.state.pikeman.getIdealRange();
    }});
    yield t.battle({entities = ::Tales.thugs(3), player = p.fn, maxFrames = 8000});
    t.probe("ideal range", seen.idealRange);
    t.probe("ActorRef warnings", seen.warnings);
    t.eq(seen.error, null, "no error");
});

test("KB21 Legends: a bro with Legends' unarmed mastery gets no pick-up-weapon behavior on AI", function (t) {
    ::Tales.toughen(null, true);
    local bro = t.state.bro <- t.roster()[0];
    local main = bro.getItems().getItemAtSlot(::Const.ItemSlot.Mainhand);
    if (main != null) bro.getItems().unequip(main);
    local perk = ::new("scripts/skills/perks/perk_legend_mastery_unarmed");
    bro.getSkills().add(perk);
    local seen = t.state.seen <- {};
    local p = ::APT.pilot({each = function (_st, t) {
        if ("pickup" in t.state.seen || !("_autopilot" in t.state.bro.m)) return;
        t.state.seen.pickup <- t.state.bro.getAIAgent().getBehavior(::Const.AI.Behavior.ID.PickupWeapon) != null;
        ::Tales.killAll();
    }});
    yield t.battle({entities = ::Tales.thugs(3), player = p.fn, maxFrames = 8000});
    t.probe("perk id", perk.getID());
    t.eq(seen.pickup, false, "no PickupWeapon behavior");
});

test("KB36 Legends: a skill hotkey during an autopilot turn does nothing", function (t) {
    ::Tales.toughen(null, true);
    local seen = t.state.seen <- {};
    local p = ::APT.pilot({each = function (_st, t) {
        if ("state" in t.state.seen) return;
        local e = ::Tactical.TurnSequenceBar.getActiveEntity();
        if (e == null || !("_autopilot" in e.m) || !::Tactical.State.isInputLocked()) return;
        local before = [::Tactical.State.m.CurrentActionState, e.getActionPoints()];
        t.state.seen.error <- ::Tales.tryCall(function () { t.state.seen.handled <- ::Tactical.State.onKeyInput(::APT.key(::APT.Keys.Num1)); });
        t.state.seen.state <- [before, [::Tactical.State.m.CurrentActionState, e.getActionPoints()]];
    }});
    yield t.battle({entities = ::Tales.thugs(3), player = p.fn, maxFrames = 30000});
    t.eq(seen.error, null, "no error");
    t.eq(seen.state[1], seen.state[0], "no skill selected, no AP spent");
    t.eq(p.st.stuck, [], "no stuck turn");
});

test("KB16 fixed Legends: a bag item shows one quick-switch button, not two", function (t) {
    ::Tales.toughen(null, true);
    local seen = t.state.seen <- {};
    local p = ::APT.pilot({press = false, each = function (_st, t) { if (!("k" in t.state.seen)) { t.state.seen.k <- 1; ::Tales.killAll(); } },
        before = function (_e, t) {
            if (!::std.Util.isKindOf(_e, "player")) return "pass";
            ::APT.clearBag(_e);
            local dagger = ::APT.bag(_e, "scripts/items/weapons/dagger");
            local ui = ::Tactical.TurnSequenceBar.convertEntitySkillsToUIData(_e);
            t.state.seen.buttons <- ui.filter(@(_, b) b.id == dagger.getInstanceID()).len();
        }});
    yield t.battle({entities = ::Tales.thugs(3), player = p.fn, maxFrames = 8000});
    t.eq(seen.buttons, 1, "one button for the dagger");
});

test("Legends: Legends' quick-switch input swaps a bro's bag item by number key and by click", function (t) {
    ::Tales.toughen(null, true);
    local seen = t.state.seen <- {};
    local p = ::APT.pilot({press = false, each = function (_st, t) { if (!("k" in t.state.seen)) { t.state.seen.k <- 1; ::Tales.killAll(); } },
        before = function (_e, t) {
            if (!::std.Util.isKindOf(_e, "player")) return "pass";
            ::APT.clearBag(_e);
            local dagger = ::APT.bag(_e, "scripts/items/weapons/dagger");
            local n = _e.getSkills().queryActives().len();
            t.state.seen.key <- ::APT.quickSwap(_e, dagger, @() ::Tactical.State.setActionStateBySkillIndex(n));
            local old = _e.getItems().getAllItemsAtSlot(::Const.ItemSlot.Bag)[0];
            t.state.seen.click <- ::APT.quickSwap(_e, old, @() ::Tactical.State.turnsequencebar_onEntitySkillClicked(old.getInstanceID()));
        }});
    yield t.battle({entities = ::Tales.thugs(3), player = p.fn, maxFrames = 8000});
    t.probe("swaps", seen);
    t.eq(seen.key, {error = null, inHand = true, oldInBag = true, spent = seen.key.cost, cost = seen.key.cost}, "key: dagger in hand, AP paid");
    t.eq(seen.click, {error = null, inHand = true, oldInBag = true, spent = seen.click.cost, cost = seen.click.cost}, "click: back, AP paid");
});

// A6: Legends 20's Full Draw for a player-controlled bro ends his turn inside onUse and re-enters his AI's
// ai_attack_bow.onExecute, which then throws "the index 'getDelay' does not exist". Legends 19 has no Full Draw.
if (::Tales.factor("legends20")) test("A6 Legends: an archer on AI draws Full Draw without an error", function (t) {
    ::Tales.toughen(null, true);
    ::APT.probeReset();
    local archer = ::Tales.byName("Wendel");
    ::Tales.equip(archer, "scripts/items/weapons/hunting_bow");
    ::Tales.equip(archer, "scripts/items/ammo/quiver_of_arrows");
    // Full Draw is his only shot
    foreach (id in ["actives.quick_shot", "actives.aimed_shot", "actives.legend_mark_target"])
        archer.getSkills().getSkillByID(id).isUsable <- @() false;
    ::Tales.equip(::Tales.byName("Torkel"), "scripts/items/weapons/lute");
    foreach (name in ["Wendel", "Torkel"]) {
        local items = ::Tales.byName(name).getItems();
        foreach (item in items.getAllItemsAtSlot(::Const.ItemSlot.Bag)) items.removeFromBag(item);
    }
    // Bertel wounded and the minstrel unarmed keep the archer shooting the lone thug as he comes: he picks Full Draw
    local bertel = ::Tales.byName("Bertel");
    foreach (slot in [::Const.ItemSlot.Head, ::Const.ItemSlot.Body]) {
        local item = bertel.getItems().getItemAtSlot(slot);
        if (item != null) bertel.getItems().unequip(item);
    }
    bertel.setHitpoints((bertel.getHitpointsMax() * 0.2).tointeger());
    // Behind the line, out of the bow's minimum range of 3 from the thug as he comes
    archer.setPlaceInFormation(22);
    local p = ::APT.pilot();
    yield t.battle({entities = ::Tales.thugs(1), player = p.fn, maxFrames = 30000});
    local draw = archer.getSkills().getSkillByID("actives.legend_full_draw");
    local first = ::APT.autoUses("Wendel")[0];
    t.eq([first.what, first.ok], ["actives.legend_full_draw", true], "draws first");
    t.eq([draw.m.Prepared, p.st.stuck], [false, []], "the drawn shot resolves on his next turn, no stuck turn");
});

// Legends 20's Recover ends the turn itself through updateCurrentEntity(),
// which reenters actor.onTurnEnd
test("Legends: a tired bro on AI recovers on ending his turn, the battle goes on", function (t) {
    ::Tales.toughen(null, true);
    ::APT.probeReset();
    ::Tales.byName("Bertel").getSkills().add(::new("scripts/skills/perks/perk_recover"));
    local p = ::APT.pilot({each = function (_st) {
        if (::Time.getRound() == 1) ::Tales.byName("Bertel").setFatigue(40);
    }});
    yield t.battle({entities = ::Tales.thugs(3), player = p.fn, maxFrames = 30000});
    local recovers = ::APT.autoUses("Bertel").filter(@(_, u) u.what == "actives.recover");
    t.eq([recovers.len() > 0, p.st.stuck, t.result.survivors.enemies], [true, [], 0],
        "recovered, not stuck, won");
});

// KB38: Legends 20's Recover ends a player-controlled bro's turn through updateCurrentEntity(),
// right inside the AI's use of it, which reruns the same action
if (::Tales.factor("legends20"))
test("KB38 Legends: a bro on AI picks Recover, his turn ends", function (t) {
    yield ::APT.recoverBattle(t, @(_max, _thrust) _max);
    local first = ::APT.autoBehaviors("Wendel")[0];
    local uses = ::APT.autoUses("Wendel").filter(@(_, u) u.round == 1).map(@(u) u.what);
    t.eq([first.round, first.what, uses], [1, "ai_recover", ["actives.recover"]],
        "Recover once in round 1");
});
