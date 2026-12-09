// mode: campaign seed=bbtest-battle fresh=1
// mods: mod_stupid_game@dev mod_pandoras_hobby mod_hooks mod_msu stdlib@dev

test("a cook steward's daily cooking counts as crafted food", function (t) {
    local flags = ::World.Statistics.getFlags();
    local before = flags.getAsInt("PH_ItemsCrafted_Food");
    ::new("scripts/retinue/pandora_followers/steward_11_follower").cookFood("ph_gruel_item", [], null, 10);
    t.eq(flags.getAsInt("PH_ItemsCrafted_Food") - before, 1, "crafted food");
});
