// mode: menu
// mods: mod_AC@dev mod_msu stdlib@dev
// langs: ru

test("ru: Unleash names the companion in Russian", function (t) {
    t.eq(::Rosetta.translate("Unleash Bear"), "Выпустить: Мишка");
});

test("ru: a recipe's title follows the companion's name", function (t) {
    t.eq([::Rosetta.translate("Bear the Wolf"), ::Rosetta.translate("Bear the Dreadwolf")], ["Мишка Волк", "Мишка Ужасный Волк"]);
});
