// mode: campaign seed=bbtest-battle fresh=1
// mods: mod_hackflows_perks@dev mod_hooks mod_msu stdlib@dev
// langs: ru

local function latinLetters(_s) {
    local n = 0, tag = false;
    foreach (c in _s) {
        if (c == '[') tag = true;
        else if (c == ']') tag = false;
        else if (!tag && (c >= 'a' && c <= 'z' || c >= 'A' && c <= 'Z')) n++;
    }
    return n;
}

test("vanilla ru: Potential descriptions are translated", function (t) {
    local ids = ["perk.hackflows.potential_0" "perk.hackflows.potential_0_fail" "perk.hackflows.potential_1"
                 "perk.hackflows.potential_1_fail" "perk.hackflows.potential_2" "perk.hackflows.potential_2_fail"
                 "perk.hackflows.potential_3"];
    t.eq(ids.map(@(id) latinLetters(::Const.Perks.findById(id).Tooltip)), ids.map(@(_) 0), "latin letters out of tags");
});
