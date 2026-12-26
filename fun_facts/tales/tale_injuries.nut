// mode: campaign seed=bbtest-battle fresh=1
// mods: mod_fun_facts@dev stdlib@dev
// include: lib/helpers.nut

// Injuries a bro gets not from a hit: struck down, in an event, before he is hired.

local function injuries(_bro) { return ::FFT.stats(_bro).Injuries.map(@(r) r.Injury); }

// A battle where the first bro is struck down and survives
local function struckDown(t, _strike) {
    ::FFT.reset();
    ::Tales.toughen(null, true);
    t.state.bro <- t.roster()[0];
    t.state.other <- t.roster()[1];
    ::FFT.setSurvival(t.state.bro, true);
    return t.battle({entities = ::Tales.thugs(1), player = ::Tales.scripted([
        @(t) _strike(t.state.bro, ::Tales.hostiles()[0]),
        @(t) ::Tales.killAll(t.state.other)
    ])});
}
local function permanent(_bro) {
    return _bro.getSkills().query(::Const.SkillType.PermanentInjury).len();
}

test("a permanent injury of a bro struck down by a hit is not suffered", function (t) {
    yield struckDown(t, @(_bro, _foe) ::FFT.hit(_bro, _foe, 5000));
    t.eq([permanent(t.state.bro), injuries(t.state.bro)], [1, []], "[got, suffered]");
});

test("a permanent injury of a bro killed not by a hit is not suffered", function (t) {
    yield struckDown(t, @(_bro, _foe) _bro.kill(_foe));
    t.eq([permanent(t.state.bro), injuries(t.state.bro)], [1, []], "[got, suffered]");
});

test("injuries got in an event are suffered, a sickness or a repeated one is not", function (t) {
    ::FFT.reset();
    local bro = t.roster()[0];
    foreach (name in ["injury/cut_arm", "injury/cut_arm", "injury/sickness",
                      "injury_permanent/missing_finger"])
        bro.getSkills().add(::new("scripts/skills/" + name + "_injury"));
    t.eq(injuries(bro), ["cut_arm", "missing_finger"], "suffered");
    t.eq(::FFT.rosterHints(bro), ["Suffered " + ::FFT.red(2) + " injuries"], "tooltip");
});

test("injuries are not suffered again on a load", function (t) {
    ::FFT.reset();
    local bro = t.roster()[0], name = bro.getName();
    bro.getSkills().add(::new("scripts/skills/injury/cut_arm_injury"));
    bro.getSkills().add(::new("scripts/skills/injury_permanent/missing_finger_injury"));
    t.save("ff_injuries");
    yield t.load("ff_injuries");
    bro = t.roster().filter(@(_, b) b.getName() == name)[0];
    t.eq(injuries(bro), ["cut_arm", "missing_finger"], "suffered");
});

test("injuries a recruit comes with are suffered", function (t) {
    ::FFT.reset();
    local bro = ::World.getTemporaryRoster().create("scripts/entity/tactical/player");
    bro.setStartValuesEx(["beggar_background"]);
    bro.getSkills().add(::new("scripts/skills/injury_permanent/missing_finger_injury"));
    t.eq(injuries(bro), ["missing_finger"], "suffered");
    ::World.getTemporaryRoster().clear();
});
