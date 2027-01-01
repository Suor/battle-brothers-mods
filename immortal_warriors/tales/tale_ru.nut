// mode: menu
// mods: mod_immortal_warriors@dev mod_msu stdlib@dev
// langs: ru

test("ru: a jar's tooltip tells what its immortal brings along", function (t) {
    t.eq(::Rosetta.translate("Brings along: Воин арены, Дрожащий покров"),
        "Принесёт с собой: Воин арены, Дрожащий покров");
});

test("ru: a jar tells the name and the title of its soul, each translated", function (t) {
    ::Rosetta.add({mod = {id = "mod_immortal_warriors", version = "0"}, author = "", lang = "ru"}, [
        {en = "Gilbert", ru = "Гилберт"}
        {en = "Black Bone", ru = "Чёрная кость"}
    ]);
    local jar = ::new("scripts/items/special/immortal_soul_jar");
    jar.m.immortal_Index = 0;
    ::ImmortalWarriors._ImmortalInfo <- {}; // a campaign makes it
    local info = ::ImmortalWarriors.getImmortalInfo(0);
    info.Name = "Gilbert"; info.Title = "Black Bone";
    info.Kills = 3; info.Level = 4; info.Deaths = 1;
    local told = @(_name) "В этом кувшине заключена душа воина по имени " + ::std.Text.ally(_name)
        + ", что прошёл бессчётные битвы и сразил несметных врагов за минувшие века. На ваших "
        + "глазах он сокрушил " + ::std.Text.enemy(3) + " врагов и погиб на "
        + ::std.Text.positive(4) + " уровне. Это была его первая смерть в новые времена.";
    t.eq(::Rosetta.translate(jar.getDescription()), told("Гилберт Чёрная кость"), "both");

    info.Title = "";
    t.eq(::Rosetta.translate(jar.getDescription()), told("Гилберт"), "no title");
});
