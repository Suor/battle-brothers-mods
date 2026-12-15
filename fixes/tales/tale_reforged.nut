// mode: campaign seed=bbtest-battle fresh=1
// matrix: reforged_old, reforged
// mods: mod_fixes@dev stdlib@dev
//       reforged_old: mod_reforged==0.8.18
//       reforged: mod_reforged==0.9.3

// Before Reforged 0.9.3 Nimble and Poise don't tell the armor's weight, we add it; since then they do it themselves.
foreach (id in ["perk_nimble", "perk_rf_poise"]) {
    local perkId = id;
    test(perkId + ": the armor's total fatigue told once", function (t) {
        local bro = t.roster()[0];
        local perk = ::new("scripts/skills/perks/" + perkId);
        bro.getSkills().add(perk);
        local ours = perk.getTooltip().filter(@(_, e) e.id == 108).len();
        local theirs = perk.getTooltip().filter(@(_, e) "text" in e && e.text.find("(Current: ") != null).len();
        t.eq([ours, theirs], ::MSU.SemVer.compareVersionWithOperator(::Reforged.Version, ">=", "0.9.3") ? [0, 1] : [1, 0]);
    });
}
