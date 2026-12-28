// mode: campaign seed=bbtest-battle
// mods: mod_standout_enemies@dev mod_rosetta@dev stdlib@dev
// langs: ru

test("ru: a curse's tooltip is in Russian, its name too", function (t) {
    local effect = ::new("scripts/skills/cursed_effect");
    local texts = @() ::Rosetta.translateTooltip(effect.getTooltip()).map(@(e) e.text);
    local got = texts();
    t.eq(got[0], "Проклят");
    t.eq(got[1], "Этот персонаж проклят. Его способность атаковать и защищаться снижена. "
        + "Эффект выветрится в течение [color=" + ::Const.UI.Color.NegativeValue
        + "]3[/color] ходов.");
    effect.m.Count = 2;
    t.eq(texts()[0], "Проклят (x2)");
});
