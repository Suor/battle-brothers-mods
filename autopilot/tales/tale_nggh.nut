// mode: campaign seed=bbtest-battle fresh=1
// mods: mod_nggh_magic_concept[mnshdw]==3.0.0-beta.90 mod_legends==19.4.23
// mods: mod_autopilot_new@dev mod_ap_probe stdlib@dev
// include: lib/helpers.nut

// NgGH's beasts in the company: classes of their own atop player, some with agents of their own.

local function beast(_kind) {
    ::Tales.toughen(null, true);
    ::APT.probeReset();
    local bro = ::World.getPlayerRoster().create(
        "scripts/entity/tactical/player_beast/nggh_mod_" + _kind + "_player");
    bro.setStartValuesEx();
    bro.setName("Dorr");
    bro.setTitle("");
    bro.setPlaceInFormation(4);
    ::Tales.toughen([bro]);
    return bro;
}

test("spider eggs are played by hand: their turn isn't shown as a foe's", function (t) {
    beast("spider_eggs");
    t.state.isEnemy <- [];
    local p = ::APT.pilot({press = false, each = function (_st, t) {
        if (::Time.getRound() > 1) return ::Tales.killAll();
        local bar = ::Tactical.TurnSequenceBar, e = bar.getActiveEntity();
        if (t.state.isEnemy.len() == 0 && ::APT.playerTurnReady() && e.getName() == "Dorr")
            t.state.isEnemy.push(bar.convertEntityToUIData(e).isEnemy);
    }});
    yield t.battle({entities = ::Tales.thugs(2), player = p.fn, maxFrames = 30000});
    t.eq(t.state.isEnemy, [false], "shown as a foe");
});

test("spider eggs on AI hatch spiders, those act by themselves too", function (t) {
    beast("spider_eggs");
    t.state.byHand <- {};
    local p = ::APT.pilot({each = function (_st, t) {
        local e = ::Tactical.TurnSequenceBar.getActiveEntity();
        if (e != null && ::APT.humanTurn(e)) t.state.byHand[e.getName()] <- true;
        if (::Time.getRound() > 4) ::Tales.killAll();
    }});
    yield t.battle({entities = ::Tales.thugs(3), player = p.fn, maxFrames = 30000});
    t.probe("picks", ::APT.autoBehaviors("Dorr").map(@(b) [b.round, b.what, b.scores]));
    t.ok(::APT.autoUses("Dorr").filter(@(_, u) u.what == "actives.spawn_spider").len() > 0,
         "hatches");
    t.eq(t.state.byHand, {}, "left to the player");
    t.eq(p.st.stuck, [], "no stuck turn");
});

test("spider eggs on AI with no eggs left lay one, then hatch it", function (t) {
    beast("spider_eggs");
    local p = ::APT.pilot({
        before = @(_e, t) ::Tales.byName("Dorr").getSkills().getSkillByID("special.egg_special")
            .usedEggs(3),
        each = function (_st, t) { if (::Time.getRound() > 3) ::Tales.killAll(); }});
    yield t.battle({entities = ::Tales.thugs(3), player = p.fn, maxFrames = 30000});
    local uses = ::APT.autoUses("Dorr").map(@(u) u.what);
    t.probe("uses", ::APT.autoUses("Dorr").map(@(u) [u.round, u.what]));
    t.eq(uses.slice(0, ::Math.min(2, uses.len())), ["actives.add_egg", "actives.spawn_spider"],
         "skills used");
    t.eq(p.st.stuck, [], "no stuck turn");
});

test("a tired unhold with Recover recovers on ending his turn", function (t) {
    beast("unhold").getSkills().add(::new("scripts/skills/perks/perk_recover"));
    local p = ::APT.pilot({
        press = false,
        before = @(_e, t) ::Tales.byName("Dorr").setFatigue(90),
        each = function (_st, t) { if (::Time.getRound() > 1) ::Tales.killAll(); }});
    yield t.battle({entities = ::Tales.thugs(2), player = p.fn, maxFrames = 30000});
    local uses = ::APProbe.uses.filter(@(_, u) u.ok && u.round == 1 && u.who == "Dorr");
    t.eq(uses.map(@(u) u.what), ["actives.recover"], "skills used on ending his turn");
});

test("an alp on AI fades away when hit, if the player has that on", function (t) {
    beast("alp").getFlags().set("auto_teleport", true);
    local p = ::APT.pilot({each = function (_st, t) {
        local dorr = ::Tales.byName("Dorr"), e = ::Tactical.TurnSequenceBar.getActiveEntity();
        if (!("from" in t.state)) {
            // Only off his own turn
            if (e == null || e.getID() == dorr.getID() || !("_autopilot" in dorr.m)) return;
            t.state.from <- dorr.getTile().ID;
            dorr.getSkills().getSkillByID("racial.alp").onDamageReceived(e, 1, 0);
            t.state.frame <- _st.frame;
        } else if (_st.frame > t.state.frame + 120) {
            if (!("to" in t.state)) t.state.to <- dorr.getTile().ID;
            ::Tales.killAll();
        }
        return false;
    }});
    yield t.battle({entities = ::Tales.thugs(3), player = p.fn, maxFrames = 30000});
    t.eq(t.state.from == t.state.to, false, "still on the same tile");
});
