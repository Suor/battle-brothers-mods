// mode: menu
// mods: mod_immortal_warriors@dev mod_msu stdlib@dev
// langs: ru

test("ru: a jar's tooltip tells what its immortal brings along", function (t) {
    t.eq(::Rosetta.translate("Brings along: Воин арены, Дрожащий покров"),
        "Принесёт с собой: Воин арены, Дрожащий покров");
});
