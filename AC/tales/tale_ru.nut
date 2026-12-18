// mode: menu
// mods: mod_AC@dev mod_msu stdlib@dev
// langs: ru

test("ru: Unleash names the companion in Russian", function (t) {
    t.eq(::Rosetta.translate("Unleash Bear"), "Выпустить: Мишка");
});

test("ru: a recipe's title follows the companion's name", function (t) {
    t.eq([::Rosetta.translate("Bear the Wolf"), ::Rosetta.translate("Bear the Dreadwolf")], ["Мишка Волк", "Мишка Ужасный Волк"]);
});

test("ru: a corpse's tooltip agrees with the companion's name", function (t) {
    local tr = @(n) ::Rosetta.translate(n + " был убит здесь.");
    t.eq(["Bruno" "Bullet" "Echo" "Twilight" "Bear the Wolf"].map(tr), [
        "Бруно был убит здесь." "Пуля была убита здесь." "Эхо было убито здесь."
        "Сумерки были убиты здесь." "Мишка Волк был убит здесь."]);
});
