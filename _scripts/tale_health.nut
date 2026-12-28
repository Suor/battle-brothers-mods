// mode: campaign
// mods: installed
// saves: ~/.cache/bbm-health/campaign.sav

// `bb.py health` runs it with my mods and my last campaign

test("my last campaign loads", function (t) {
    yield t.load("campaign");
    t.eq(t.roster().len() > 0, true);
});
