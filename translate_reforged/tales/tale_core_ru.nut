// mode: campaign seed=bbtest-battle fresh=1
// mods: mod_translate_reforged@dev mod_hackflows_translations@dev mod_rosetta@dev stdlib@dev
//       mod_reforged[default]==0.10.0
// langs: ru
// needs: worldgen

local texts = @(_tooltip) _tooltip.filter(@(_, e) "text" in e).map(@(e) e.text);
local function having(_tooltip, _part) {
    return texts(_tooltip).filter(@(_, s) s.find(_part) != null);
}
local function skill(_script) {
    local s = ::new("scripts/skills/" + _script);
    ::World.getPlayerRoster().getAll()[0].getSkills().add(s);
    return s;
}
local red = @(_s) ::MSU.Text.colorNegative(_s);

test("the game's row of the smoke bomb gives way to Reforged's", function (t) {
    local tip = skill("actives/throw_smoke_bomb_skill").getTooltip();
    t.eq(having(tip, "Увеличивает защиту").len(), 0);
    t.eq(having(tip, "Increases").len(), 0);
});

test("the game's row of a cleaver's bleeding gives way to Reforged's", function (t) {
    local tip = skill("actives/cleave").getTooltip();
    t.eq(having(tip, "урона здоровью за ход").len(), 0);
    t.eq(having(tip, "bleeding damage").len(), 0);
});

test("an ambition tells its renown once", function (t) {
    local tip = ::new("scripts/ambitions/ambitions/have_y_renown_ambition").getButtonTooltip();
    t.eq(tip.filter(@(_, e) e.id == 6).len(), 1);
    t.eq(having(tip, "Ваша известность").len(), 0);
});

test("titles of Reforged's names are Russian", function (t) {
    foreach (key in ["KnightNames", "RF_KnightAnointedNames"]) {
        t.eq(::Const.Strings[key].filter(@(_, n) n.find("Sir") != null), []);
    }
    t.eq(::Const.Strings.SouthernNamesLast.find("Ibn Хасан"), null);
    t.eq(::Const.Strings.RF_KnightAnointedNames.filter(@(_, n) n.find("Лорд ") != 0), []);
    t.eq(::Const.Strings.BanditLeaderNames.find("Разбойный барон"), null);
});
