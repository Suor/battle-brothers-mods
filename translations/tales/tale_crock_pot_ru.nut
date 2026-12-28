// mode: campaign seed=bbtest-battle fresh=1
// mods: mod_crock_pot@sha:bfa3c1e2dbfa mod_hackflows_translations@dev mod_rosetta@dev stdlib@dev
// langs: ru
// needs: worldgen
// Crock Pot by its 0.10.6 zip: a `[russian]` build would win over `==0.10.6` in Russian.

// Crock Pot's enemies in a location's tooltip, as the русификатор lists them: "Несколько " + plural
// for a group, " " + name for one.
local function composition(_troops) {
    local loc = ::World.EntityManager.getLocations()[0];
    local saved = loc.m.Troops;
    loc.m.Troops = _troops;
    local ret = ::Rosetta.translateTooltip(loc.getTroopComposition()).map(@(e) e.text);
    loc.m.Troops = saved;
    return ret;
}
local troops = @(_type, _n) array(_n, {ID = ::Const.EntityType[_type], Variant = 0, Script = "x"});

test("a lone enemy is translated", function (t) {
    t.eq(composition(troops("CP_FreeLancer", 1)), ["Вольный копейщик"]);
});

test("a group of enemies is translated", function (t) {
    t.eq(composition(troops("CP_Ironguard", 3)), ["Несколько железных стражей"]);
    t.eq(composition(troops("CP_FreeLancer", 7)), ["Много вольных копейщиков"]);
    t.eq(composition(troops("CP_FreeLancer", 14)), ["Орда вольных копейщиков"]);
    local thugs = "Несколько " + ::Const.Strings.EntityNamePlural[::Const.EntityType.BanditThug];
    t.eq(composition(troops("BanditThug", 3)), [thugs], "a vanilla group as is");
});

test("a vizier with no title is named by the village, only there", function (t) {
    local f = ::World.FactionManager.getFactions().filter(
        @(_, f) f != null && f.ClassName == "cp_southern_settlement_faction")[0];
    f.onUpdateRoster();
    local vizier = f.getRoster().getAll()[0];
    vizier.setTitle("of " + f.getName()); // as in a campaign started before
    f.onUpdateRoster();
    t.eq([vizier.getTitle() ::Rosetta._("of Heroes")], ["из " + f.getName() "of Heroes"]);
});
