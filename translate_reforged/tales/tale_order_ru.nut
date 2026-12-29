// mode: campaign seed=bbtest-battle fresh=1
// mods: mod_translate_reforged@dev mod_hackflows_translations@dev mod_rosetta@dev stdlib@dev
//       mod_reforged[default]==0.10.0 mod_hooks
//       mod_compact_combat_log@../../../3rdparty/mod_compact_combat_log
//       blazing_deserts_plus@../../../3rdparty/blazing_deserts_plus
// langs: ru

// Compact Combat Log comes after Reforged, and our translation of Reforged before it

test("all the translations are loaded, that of Reforged wins", function (t) {
    t.eq(["Resolve", "General", "Honor"].map(@(s) ::Rosetta._(s)), ["решимость", "Общие", "Долг"]);
    t.eq(::Rosetta._("Arena Masters"), "Мастера боёв");
});

test("a reward of others isn't taken for an item", function (t) {
    local money = "[color=#1e861e]280[/color]";
    t.eq(::Rosetta._("You gain " + money + " Crowns"), "Вы получаете " + money + " крон");
});

test("weapon masteries share a phrase, it names no weapon", function (t) {
    local much = "[color=#1e861e]25%[/color]";
    t.eq(::Rosetta._("Skills build up " + much + " less [Fatigue|Concept.Fatigue]."),
        "Умения тратят на " + much + " меньше [выносливости|Concept.Fatigue].");
});
