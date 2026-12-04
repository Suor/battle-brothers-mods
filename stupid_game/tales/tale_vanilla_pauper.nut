// mode: campaign seed=bbtest-battle fresh=1
// mods: mod_stupid_game@dev mod_hackflows_perks@dev mod_msu stdlib@dev

test("cheap backgrounds get Hackflow's Potential in vanilla", function (t) {
    local got = {};
    foreach (bg in ["ratcatcher_background", "farmhand_background", "beggar_background", "hedge_knight_background"]) {
        local bro = ::Tales.hire(bg);
        local data = ::UIDataHelper.convertEntityToUIData(bro, null);
        got[bg] <- [bro.getBackground().m.DailyCost <= 10, "customPerkTree" in data];
    }
    t.eq(got, {ratcatcher_background = [true, true], farmhand_background = [false, false], beggar_background = [true, true],
        hedge_knight_background = [false, false]}, "[cheap, has Potential]");
});
